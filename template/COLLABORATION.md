# {{PROJECT}} — Collaboration rules

{{PEOPLE_AND}} build {{PROJECT}}, often at the same time, each with their own Claude Code (sometimes several
sessions each). **This file is the rulebook** for every human and every Claude. Claude's operating loop is in
[`coordination/CLAUDE-collab.md`](coordination/CLAUDE-collab.md); the mechanics are one script,
[`scripts/collab/session.sh`](scripts/collab/session.sh). Nothing below is restated elsewhere.

## 1. The golden rule

**Commit → sync with `origin/{{BASE}}` → push. Never force-push `{{BASE}}`. Never touch other people's branches.**
{{RELEASE_RULE}}
Commit first: a rebase only replays committed work, so nothing is lost. A rejected push means the remote moved —
sync again, don't force. `session.sh flush` does exactly this, retrying until it lands. Outside a session (a
plain clone) it's `git add -A && git commit && git pull --rebase && git push`.

## 2. Sessions — one worktree each, and the branch is the marker

| Command | Does |
|---|---|
| `session.sh status` | Live sessions (who, intent, unmerged commits, files touched, stale), sprint lock, flagged issues/PRs, the roadmap status, leftovers on this machine. Printed automatically at Claude session start (hook). |
| `session.sh start <slug> "<intent>"` | Worktree `../{{PROJECT_SLUG}}-<slug>` on branch `<you>/<slug>` from `origin/{{BASE}}`; pushes the branch and the intent so everyone sees it. |
| `session.sh note "<intent>"` | Update what you're doing — no commit. |
| `session.sh save` | Push your session branch (backup / visibility) without touching `{{BASE}}`. |
| `session.sh flush` | Rebase on `origin/{{BASE}}` and fast-forward `{{BASE}}` (§3). |
| `session.sh end [--handoff "…"]` | Refuses if anything is unflushed; removes the worktree, both branches and the intent. |
| `session.sh cleanup [--remote]` | Removes merged leftovers on this machine (`--remote`: your stale merged remote branches). |

- **Never work in the main checkout** while sessions may be live — every session gets its own worktree.
- **Who's working on what is derived, not written:** the live session branches (`<person>/<slug>`) plus their
  intent notes (`refs/sessions/<person>/<slug>`, published by `start` / `note`). No marker files, no commits on
  `{{BASE}}` to say you've started or stopped.
- The branch is a **session buffer, not a feature branch**: minutes to hours, rarely more than a day.
- Before you touch a file another live session lists under *touching*, talk to them (or pick other work).

## 3. Getting work onto `{{BASE}}`

- **Default: `session.sh flush`** after every coherent unit (task done, checks green, docs touched), before
  stepping away for more than ~30 minutes, and at session end. `{{BASE}}` stays green — half-finished work stays on
  your session branch (`session.sh save`).
- **Unsure whether a change is safe?** Run `/code-review` on it first (a real review, in seconds), or
  `session.sh flush --pr` to ask a human.
- **Human-only files** (the `HUMAN_ONLY` globs in `coordination/collab.conf` — governance docs, settings,
  scripts, ADRs, migrations{{HUMAN_ONLY_SUMMARY}}): `flush` refuses to fast-forward them and opens a PR labelled
  `needs-human` instead. It merges when **another collaborator approves it**. When you're the only one around,
  the project owner may OK it explicitly in chat → `flush --human-ok "<name>"` records `Approved-by: <name>` in
  the commit.
- An unattended review bot is optional: [`coordination/optional/pr-review-bot.md`](coordination/optional/pr-review-bot.md).
  Set it up only when PRs regularly wait for review.

## 4. Shared docs — append, and keep them small

- **`CONTEXT.md`** is the single source of truth for *what is decided*: an index plus an append-only decisions
  log table. **`ROADMAP.md`** is the single source of truth for *where we are*: its `## Status` block.
- **Append, don't rewrite:** new rows at the end of the decisions log, new lines at the top of the status block,
  a single checkbox flip. Same-line rewrites are the main source of conflicts.
- **Context budget** (everyone reads these every session): `ROADMAP.md` status ≤ 20 lines, `CONTEXT.md` ≤ ~15 KB.
  At each sprint exit the lock holder **compacts** them — older status lines move into that sprint's section,
  long narrative moves to design docs or an archive. `check.sh` warns when the budget is exceeded.
- **Soft area ownership:** split by module or doc where you can; pick distinct items from the active sprint.
- **Sync rule:** every decision or design change is written into the right doc and flushed right away, so
  every machine gets it on its next sync.

## 5. Handoffs

Work that continues later (yours or someone else's) → `session.sh end --handoff "<what's done, what's next,
gotchas>"`. That files a GitHub issue labelled `handoff`, which `status` shows to everyone until the person who
picks it up closes it. No person files, no long narrative markers.

## 6. The sprint lock

Task work needs no lock. **Sprint transitions do** (kickoff / exit / a retro that rewrites shared planning): two
people can't both "flip ROADMAP status + check DoD + open the next sprint" safely.

- `session.sh lock take "<sprint>" "<action>"` / `session.sh lock release` / `session.sh lock show`. The lock
  is the file `coordination/sprint-active.lock` on `{{BASE}}` — held when present.
- Hold it for the ceremony only (minutes); **max 24 h** — if it stalls, release with a note.
- **If someone else holds it:** don't touch `ROADMAP.md §Status`, `CONTEXT.md`'s decisions log or that sprint's
  plan; work elsewhere.
- **Stale** (>24 h, holder silent): message them first; no answer → delete the file in a commit titled
  `coord: release stale sprint-active lock (held by <X> since <date>)`.
- The ceremony itself: [`coordination/sprint-process.md`](coordination/sprint-process.md).

## 7. Where to file new work

| The item is… | File it as… |
|---|---|
| Bug / flake / tooling gap found during sprint work | GitHub Issue: `gh issue create --label followup,<area> --title … --body …` (areas: `flake` `testing` `tooling` `ci` `lint` `build` `design` `planning`). Close it with `Closes #N` in the fixing commit. |
| A new user-facing surface that doesn't exist yet | An entry in [`FEATURES.md`](FEATURES.md) (template at the bottom; starts `stub`/`draft`). |
| New deployment topology / infra / observability | An entry in [`INFRASTRUCTURE.md`](INFRASTRUCTURE.md). |
| A task inside the active sprint's scope | A sub-bullet on that sprint in [`ROADMAP.md`](ROADMAP.md) (no new top-level task without a DoR ack). |
| A load-bearing architectural decision | {{ADR_HOWTO}} |
| Work you're handing to the next session | `session.sh end --handoff "…"` (§5). |

Items that span two homes are filed in both and cross-linked.

## 8. Conflicts and mistakes

- Resolve a conflict when both intents are clear; when they aren't, **surface it to the humans** rather than guess.
- **Own the cleanup** of your own mistakes (unflushed work someone rebased past, a stale lock, a leftover branch)
  and say so in chat, not just in a commit.
- Don't relitigate this file in commit messages — amend it via a PR (it's human-only) and re-ack below.

## 9. Acknowledgements

Every collaborator acks these rules by appending one line, in a commit. Append-only.

{{ACK_LINES}}
