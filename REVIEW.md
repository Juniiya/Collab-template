# Critical review — how efficient is the Oathtide collaboration model?

Measured on `Juniiya/Oathtide` (full history, 673 commits, 2026-05-22 → 2026-07-01) and the live local checkout,
2026-10-15. The template in this repo is the **faithful** extraction (with the bugs below fixed); this file is
the case for a leaner v2. Nothing here is applied yet.

## What works — keep it

- **Worktree per session + flush to `main` within minutes.** Two people and several Claudes never stepped on
  each other's checkout. Trunk stays coherent.
- **Commit → pull --rebase → push**, never force `main`. No lost work in 673 commits.
- **The sprint-active lock** for transitions: 18 lock commits in May, while both of you were active. Cheap, and
  it prevents a half-flipped ROADMAP.
- **The triage table** (issue vs FEATURES vs INFRASTRUCTURE vs ROADMAP vs ADR) and the ADR template — both cut
  "where does this go?" time.
- **DoR proposals with leans + an acks block** — they stopped "the other Claude assumed I agreed".

## Bugs (fixed in this template)

| # | Bug | Evidence | Fix in template |
|---|---|---|---|
| B1 | Step 4's `git pull --rebase` in the worktree is a **no-op against `main`**: after Step 2's `push -u`, the branch's upstream is its own remote branch. | Plug-and-play test: the other collaborator's commit was still missing after the pull. | `git fetch origin && git rebase origin/main` everywhere in the worktree flow. |
| B2 | The prune's `git branch -d` **fails**: the main checkout's `main` is never updated (nobody works there), so `-d` says "not fully merged". | Test reproduced it. Real checkout: **21 leftover `juniiya/*` branches, 3 leftover worktrees, 22 leftover session branches on GitHub**, main checkout 193 commits behind. | `git merge-base --is-ancestor <branch> origin/main && git branch -D <branch>` after `fetch --prune`. |
| B3 | Step 4.6 surfaces issues labelled `blocker` / `urgent` / `needs-human` — **none of these labels existed**, so the check could never fire. The bot's own labels were never created either. | `gh label list` | `scripts/collab/labels.sh` creates the full set; `check.sh` warns when missing. |
| B4 | A model name was hard-coded in the commit trailer (`Claude Opus 4.7 (1M context)`) — stale the day the model changes. | `CLAUDE.md`, `starter-prompt.md` | "Use the trailer your session specifies." |
| B5 | Machine-specific worktree paths (`C:/Users/njstu/…`) baked into the marker template. | `starter-prompt.md` | `<absolute worktree path>`. |
| B6 | `.claude/settings.json` allowed `git push *` with no deny rule — the "never force-push `main`" rule had no guard. | `.claude/settings.json` | Deny rules for `--force` / `-f` / `+refspec` (`--force-with-lease` stays allowed). |
| B7 | Fresh repos can't start a session: `worktree add … origin/main` needs a pushed `main`. | Test on an empty repo. | `check.sh` FAILs with the fix ("commit + push the install first"). |

## Inefficiencies — ranked by cost

**E1 — Coordination commits are almost half the history, and grew when you were solo.**
294 / 673 commits (44%) touch only `coordination/`. May (both active): 28%. **June (solo): 59%.** Every session
pays ≥3 marker commits (open, "Last merged" updates, close) plus person-file edits, and each one goes through a
fetch/rebase/push cycle. The protocol has no solo mode, so its cost peaked exactly when it bought nothing.

**E2 — The PR path was ceremony without review.** 81 PRs, **0 reviews**, all self-merged, median 6 minutes open.
The cron bot never ran (its labels were never created, and the chat-bridge Claude can't create routines). Path B
cost a push + PR + announcement + marker update per change and added no second pair of eyes.

**E3 — Mechanics done by the LLM from prose, every session.** Worktree, marker, flush loop, prune: ~10 KB of
starter prompt that Claude re-reads and re-executes by hand each time. That's where B1/B2 hid, and why cleanup
was skipped (E5). These are deterministic steps — a script does them in a second, the same way every time.

**E4 — ~155 KB (~39k tokens) read at every session start** (`CLAUDE.md` + starter prompt + `CONTEXT.md` 44 KB +
`ROADMAP.md` 51 KB + `ENGINEERING.md` 39 KB). "Append-only" with no compaction let the ROADMAP status block grow to
**112 lines** that every session reads to find one current line.

**E5 — State that has to be maintained rots.** Three session markers from May/June still sit on `main`; person
files grew into 30 KB narratives (`jorn.md`) that duplicate CONTEXT and the markers. A "who's working" signal that
lies is worse than none.

**E6 — The same rule restated in 4 files** (pull-before-push in `CLAUDE.md`, `COLLABORATION.md`, the starter prompt,
`branch-protocol.md`). They had already drifted (e.g. `CLAUDE.md` says plain `git pull`, the starter prompt says
`pull --rebase`, the worktree needs neither).

**E7 — Heavy sprint paperwork for a two-person team.** DoR proposals ran 11–18 KB each. The acks block and the
§4 resolutions table are the valuable part; the long debate prose mostly restates the spec.

## Proposed lean v2 — not applied, your call

| # | Change | Kills | Expected effect |
|---|---|---|---|
| V1 | **`scripts/collab/session.sh start <slug> · flush · end · status`** — does Steps 1/2/5 and the safe prune; `end` also deletes stale local/remote session branches and worktrees. | E3, B1, B2, E5 | Starter prompt ~10 KB → ~1.5 KB; zero leftovers; same commands for everyone. |
| V2 | **The branch *is* the marker.** Live sessions = remote `*/*` branches (`status` shows name, age, last commit subject); "now working on" = the branch's latest commit subject or a draft PR title. No marker files on `main`. | E1, E5 | ~40% fewer commits; nothing to clean up. |
| V3 | **Solo mode.** One active collaborator → Path A for everything except human-only files; those wait in a PR for the other human's ack (or the owner's `ack`). Drop the cron bot unless someone actually runs it. Optional: run `/code-review` locally before merging a PR and paste the verdict into the PR body. | E2 | No PR ceremony without a reviewer; a real review where it matters. |
| V4 | **One home per rule**: humans read `COLLABORATION.md`, Claude reads `CLAUDE-collab.md`; the starter prompt points, never restates. | E6 | No drift. |
| V5 | **Context budget**: ROADMAP status ≤ 20 lines and `CONTEXT.md` as an index, compacted by the lock-holder at every sprint exit (history moves to the sprint's own section / an archive). "Append-only" applies to the decisions-log table only. | E4 | Session-start reading roughly halved. |
| V6 | **A SessionStart hook** that prints `session.sh status` + open `blocker`/`urgent`/`needs-human` issues + lock state. | E3 | The "glance at the others" step costs no reasoning. |
| V7 | **Person files → handoff notes in the PR / branch.** Keep a person file only for multi-day absences. | E5 | One fewer place to keep in sync. |
| V8 | **DoR-lite** for normal sprints: §1 checklist + one-line debates + §3 acks + §4 resolutions; the full template only at milestone kickoffs. | E7 | Kickoff prep in minutes. |

Sequencing: V1 + V2 + V6 together (they change the start/end mechanics), then V3/V4, then V5/V7/V8. If Oathtide
should run on v2 as well, that's a migration PR there (human-only files, so it needs both of you).
