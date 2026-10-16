# Claude — operating loop for {{PROJECT}}

> Imported from the project `CLAUDE.md`. The rules themselves live in [`COLLABORATION.md`](../COLLABORATION.md)
> (read it once per machine; it's short). This file is only the loop. `S` below = `scripts/collab/session.sh`.

**Start**
1. The SessionStart hook prints `S status` (live sessions, lock, flagged issues/PRs, roadmap status). If you don't
   see it, run `S status`. Tell the human about any `blocker` / `urgent` / `needs-human` / `handoff` item before
   task work.
2. Unless the task is already stated, ask in one sentence what this session is for. Then
   `S start <kebab-slug> "<intent>"` and work **only** in the printed `$WT`, with absolute paths
   (`$WT/scripts/collab/session.sh …` for later commands). Never edit in the main checkout.
3. Read `CONTEXT.md`{{ALWAYS_READ_EXTRA_COMMA}}. On demand only: {{ON_DEMAND_DOCS}}. These files are the project's
   memory; save key facts to your own memory if useful.

**Work**
- Commit small. `S flush` after every coherent, green unit (and before a long pause). `S note "<intent>"` when
  your scope shifts. Half-done work: `S save`, never onto `{{BASE}}`.
- Unsure a change is safe → run `/code-review` first, or `S flush --pr`.
- `flush` exits 3 when it opened a PR (human-only files, or `--pr`): **announce it in your reply** — URL, one-line
  summary, the review depth you'd like. Use `--human-ok "<name>"` **only** after that human explicitly OK'd this
  change in this conversation.
- Every decision or design change → write it into the right doc (`CONTEXT.md` log, design doc, ADR) → flush.
- Follow-ups → `gh issue create --label followup,<area> …` (filing table: `COLLABORATION.md §7`).
- Rebase conflict with unclear intent → stop and ask; never guess.

**End**
- Final `S flush`, then `S end` — ask the human first only if they might want to keep the worktree (`--keep`).
  If work continues later: `S end --handoff "<done / next / gotchas>"`.

**Standing permissions and conventions**
- **Push authorisation:** the repo owners have durably authorised pushing to this repo (session branches and
  fast-forwards of `{{BASE}}` via `S flush`) — don't re-ask each time. Never force-push `{{BASE}}`. *(Delete this
  bullet if your team wants Claude to ask before every push.)*
- Commit messages end with the `Co-Authored-By:` trailer your Claude Code session specifies.
- Locked decisions in `CONTEXT.md` are not relitigated without the humans.
