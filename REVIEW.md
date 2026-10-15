# Critical review — how efficient is the Oathtide collaboration model?

Measured on `Juniiya/Oathtide` (full history, 673 commits, 2026-05-22 → 2026-07-01) and the live local checkout,
2026-10-15. v1 of this template (`7e6cca2`) was the faithful extraction with the bugs below fixed. **Lean v2 —
every change in the last table — is now built into the template** (Oathtide itself is unchanged).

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

## Lean v2 — applied (2026-10-15)

| # | Change | Kills | Where it lives now | Measured in the test |
|---|---|---|---|---|
| V1 | **`session.sh start · note · save · status · flush · end · cleanup · lock`** — every mechanical step, including the safe prune, the FF retry loop and leftover cleanup. | E3, B1, B2, E5 | `scripts/collab/session.sh` | Starter prompt 10.0 KB → 1.3 KB, now optional. Leftovers after two sessions: 0 worktrees, 0 branches, 0 session refs. |
| V2 | **The branch is the marker.** Live sessions = remote `<person>/<slug>` branches; intent = `refs/sessions/<person>/<slug>` (an empty-tree commit whose message is the intent — verified on GitHub). No marker files, no person files. | E1, E5 | `COLLABORATION.md §2` | Two full sessions: **0 coordination commits on `main`** (v1: ≥ 6). |
| V3 | **Human-only gate instead of PR ceremony.** Everything fast-forwards except `HUMAN_ONLY` globs → PR labelled `needs-human` for another collaborator; solo owner OK → `--human-ok "<name>"` + `Approved-by:` trailer. "Unsure" → `/code-review` or `flush --pr`. Cron bot moved to `optional/`, off by default. | E2 | `COLLABORATION.md §3`, `collab.conf` | Gate fails closed (main unchanged) when no PR can be opened. |
| V4 | **One home per rule.** `COLLABORATION.md` = the rulebook (branch-protocol folded in); `CLAUDE-collab.md` = only Claude's loop; the starter prompt points, never restates. | E6 | — | 4 restatements of the git rule → 1. |
| V5 | **Context budget + compaction.** ROADMAP status ≤ 20 lines, CONTEXT ≤ ~15 KB, compacted by the lock holder at sprint exit; the decisions-log table stays complete. `check.sh` warns past budget. `status` prints the roadmap status, so sessions needn't read all of ROADMAP. | E4 | `COLLABORATION.md §4`, `sprint-process.md`, `check.sh` | Fresh install: ≈ 7 KB always-read (v1 Oathtide: ≈ 155 KB). |
| V6 | **SessionStart hook** → `session.sh status --hook` (live sessions, lock, flagged issues/PRs, roadmap status; never fails, ~400 chars). | E3 | `.claude/settings.json` | Ran exactly as configured; exit 0. |
| V7 | **Handoffs → `handoff` issues** (`end --handoff "…"`), shown by `status` until picked up. | E5 | `COLLABORATION.md §5` | — |
| V8 | **DoR-lite** for normal sprints; full template only at milestone kickoffs. | E7 | `coordination/_dor-lite.md` | 4 short tables. |

Kept from v1 on purpose: worktree per session, commit → sync → push, never force `main`, the sprint lock (now
`session.sh lock`), ADR template, triage table, FEATURES / INFRASTRUCTURE backlogs, run log, spike journals,
milestone test gates.
