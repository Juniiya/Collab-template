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
```

## 4. Clone the repo

Clone to a local (not network / cloud-synced) folder. Session worktrees are created **next to** this folder
(`../{{PROJECT_SLUG}}-<slug>`), so pick a parent directory with room for siblings.

```bash
gh repo clone {{REPO}}
cd {{PROJECT_SLUG}}
```

## 5. Start Claude in the project

Open Claude Code in the clone. In the first message, paste the block from
[`coordination/starter-prompt.md`](coordination/starter-prompt.md) (or just ask for your task — `CLAUDE.md`
points Claude at the starter prompt).

## 6. The working rhythm (every session)

- **Start:** Claude creates a worktree + session marker and syncs with `origin/main`.
- **Work:** brainstorm / design / build with Claude as normal.
- **Claude auto-syncs:** after any decision or change it updates the repo files and flushes to `main`.
- **End:** Claude flushes, deletes the session marker and prunes the worktree.

Whatever anyone decides, on any PC, lands in the repo and the others get it on their next sync.
