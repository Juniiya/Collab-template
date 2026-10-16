# {{PROJECT}} — Project Context

> The project bible: what is decided and where we are. **Single source of truth for "what is decided".** Read
> at the start of every session (see `coordination/CLAUDE-collab.md`). Keep it an index — push detail into
> design docs and ADRs, and compact old narrative at each sprint exit.

## 1. What {{PROJECT}} is

<2–4 sentences.>

## 2. Project status & team

- **Team:** {{PEOPLE_AND}}, each with their own Claude Code, collaborating through this repo
  (rules: [`COLLABORATION.md`](COLLABORATION.md)).
- **Status:** <one line — current milestone / sprint; detail lives in `ROADMAP.md`>.

## 3. Locked decisions

<Bullets. Locked = not relitigated without the humans.>

## 4. Decisions log (append-only)

| Date | Decision | By | Ref |
|---|---|---|---|
| YYYY-MM-DD | Adopted the collaboration template (worktree-per-session, markers, flush-to-{{BASE}}) | {{PEOPLE_OR}} | `COLLABORATION.md` |

## 5. What's still open

- <open question — owner>

## 6. What's next

See [`ROADMAP.md`](ROADMAP.md) §Status.

## 7. How this project is built (workflow)

- Built with Claude Code by several collaborators on separate PCs; this repo is the single shared source of
  truth. Every decision or design change is written into the repo and pushed immediately.
- Session rules: [`coordination/starter-prompt.md`](coordination/starter-prompt.md). Fresh machine:
  [`SETUP.md`](SETUP.md).
