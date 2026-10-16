# SETUP — working with Claude on {{PROJECT}} from any PC

The step-by-step for a new machine, for any collaborator. Ends at a local clone where Claude follows
`coordination/starter-prompt.md`.

## 0. What you need

- A GitHub account with access to `{{REPO}}`.
- A Claude subscription (Claude Code CLI or the desktop app).
- The project toolchain: {{TOOLCHAIN}}.

## 1. Install the tools

- **Git** and the **GitHub CLI** (`gh`).
- **Claude Code:** see https://docs.claude.com/en/docs/claude-code — CLI (macOS / Linux / WSL) or the desktop
  app (Windows / macOS).
- The project toolchain above.

## 2. Authenticate GitHub

```bash
gh auth login          # GitHub.com → HTTPS → authenticate in the browser
gh auth setup-git      # lets plain git push/pull use the gh login
```

## 3. Set your git identity

```bash
git config --global user.name  "<Your Name>"
git config --global user.email "<you@example.com>"
git config --global collab.name <yourname>     # one of: {{PEOPLE_SLUGS}} — your session-branch prefix
```

## 4. Clone the repo

Clone to a local (not network / cloud-synced) folder. Session worktrees are created **next to** this folder
(`../{{PROJECT_SLUG}}-<slug>`), so pick a parent directory with room for siblings.

```bash
gh repo clone {{REPO}}
cd {{PROJECT_SLUG}}
```

## 5. Start Claude in the project

Open Claude Code **at the root of the clone** (project hooks only load from the folder Claude starts in). The
SessionStart hook prints who else is working; then just ask for your task — `CLAUDE.md` carries the loop. If the
status doesn't appear, paste the block from [`coordination/starter-prompt.md`](coordination/starter-prompt.md).

## 6. The working rhythm (every session)

- **Start:** the hook shows live sessions; Claude runs `scripts/collab/session.sh start <slug> "<intent>"`.
- **Work:** brainstorm / design / build with Claude as normal; Claude flushes to `{{BASE}}` after each green unit.
- **End:** `session.sh end` removes the worktree and branches — nothing is left behind.
- By hand, any time: `scripts/collab/session.sh status` (who's doing what), `… cleanup` (old leftovers).

Whatever anyone decides, on any PC, lands in the repo and the others get it on their next sync.
