# Starter prompt — optional first message for a Claude session

> You don't *have* to paste this: `CLAUDE.md` imports [`CLAUDE-collab.md`](CLAUDE-collab.md) and the
> SessionStart hook prints the live status, so a plain task request works. Paste it when a session starts
> somewhere the hook/import may not load (another tool, a subdirectory, a chat bridge) — it's the same loop in
> one screen.

```text
You are joining {{PROJECT}}, built by {{PEOPLE_AND}}, each with their own
Claude. Other sessions may be live right now. S = scripts/collab/session.sh.

1. Run `S status` (the hook may already have printed it). Tell me about any
   blocker / urgent / needs-human / handoff items first.
2. Unless the task is stated below, ask me in one sentence what this session
   is for. Then `S start <kebab-slug> "<intent>"` and work ONLY in the
   printed $WT, using absolute paths. Never edit the main checkout.
3. Read CONTEXT.md{{ALWAYS_READ_EXTRA_COMMA}}; everything else on demand.
4. Commit small; `$WT/scripts/collab/session.sh flush` after each green unit;
   `note` when scope shifts. If flush opens a PR, announce it to me.
5. Done: flush, then `S end` (`--handoff "…"` if work continues).
Rules: COLLABORATION.md. Your loop: coordination/CLAUDE-collab.md.

What this session is for: <replace this line>
```
