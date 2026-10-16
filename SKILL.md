---
name: collab-template
description: Set up (or join) the Collab-template collaboration rules in a git repo — worktree-per-session, the branch as the "who's working" marker, fast-forward to main (or a --base branch such as develop), human-only gate, SessionStart status hook, scripts/collab/session.sh. Use when the user says "set up the collab template", "make this repo collaborative", "add Collab-template", "onboard <person> to this repo", "join this collab repo" or points at github.com/Juniiya/Collab-template. Not for starting a normal work session in a repo that already has it — that's coordination/CLAUDE-collab.md.
---

# Collab-template — set it up for the user

Two jobs: **install** the template into a repo, or **join** a repo that already has it on a new machine. Either way
you run the template's own scripts; you never hand-copy files.

`TPL` = the folder holding this `SKILL.md`, `install.sh` and `check.sh`. If you're reading this from GitHub,
first run `gh repo clone Juniiya/Collab-template <dir>`, choosing `<dir>` outside the target repo (e.g. a scratch or tools
folder). If a clone exists already, `git -C <dir> pull --ff-only` it. `TARGET` = the repo to set up. That's the
current directory unless the user named another; confirm it with `git -C TARGET rev-parse --show-toplevel`.

## Which job?

- `TARGET/coordination/collab.conf` exists → **Join**.
- Otherwise → **Install**.

## Install

1. **Preflight (read-only):**
   - `git -C TARGET status --short`. Uncommitted changes → ask whether to commit them first. The install should
     be its own commit.
   - Find the **base branch**: the one the team integrates on (default `main`). If the repo's docs say work goes
     to another branch first (e.g. `develop`, with `main` = production), use `--base <that>`; then `main` becomes
     release-only (rules + deny rules). Install on a branch cut from the base. `git remote get-url origin` must
     work, or you need `--repo`.
   - `ls TARGET/coordination/sessions/*.md` → old v1 marker files. Mention them and offer to delete them in the
     install commit.
   - Note which of these already exist: `COLLABORATION.md`, `CONTEXT.md`, `ROADMAP.md`, `SETUP.md`, `FEATURES.md`,
     `INFRASTRUCTURE.md`, `.claude/settings.json`, `CLAUDE.md`.
2. **Derive the options** before asking anything:
   - `--repo`: parsed from origin automatically. Only pass it if there's no GitHub origin.
   - `--adr-dir`: look for an existing ADR folder (`docs/adr`, `docs/adrs`, `adr`, `adrs`, `domain-design/adrs`,
     `doc/architecture/decisions`). Default `docs/adr`. If the repo keeps decisions in one file instead
     (`docs/DECISION_LOG.md`, `DECISIONS.md`), use `--adr-log <file>`.
   - `--migrations-dir`: look for `migrations/`, `db/migrations/`, `prisma/migrations/`, `*/src/db/migrations/`,
     `supabase/migrations/`. Default `migrations/`.
   - `--always-read`: engineering-rules docs every session must read before coding (`ENGINEERING.md`,
     `CONTRIBUTING.md`, `ARCHITECTURE.md`), only the ones that exist. Propose them; don't guess.
   - `--on-demand`: the other docs that exist (design system, architecture, specs).
   - `--toolchain`: from `package.json` engines / `.nvmrc` / `pyproject.toml` / `go.mod`, as one line.
   - Check memory for who usually collaborates with the user on this project.
3. **Ask once** (`AskUserQuestion`, one round): **who collaborates** (names, comma-separated). Ask this always,
   unless memory says it for this exact project. Confirm the derived options in the same round, with your
   proposal as the recommended choice.
4. **Dry run:** `TPL/install.sh --target TARGET --people "…" [options] --dry-run`. Show the user the *Written*
   and *Skipped* lists in a few lines. A skipped file the template would normally provide (e.g. an existing
   `COLLABORATION.md` or `.claude/settings.json`) means the repo keeps its own version. Say what that costs: an
   existing settings.json gets **no SessionStart hook and no force-push deny rules** unless you merge them in.
   Offer to merge the `hooks` + `deny` blocks into it, with the user's OK, since it's a config file.
5. **Install:** the same command without `--dry-run`.
6. **Fill the stubs** the installer created, but only the ones it created: the `<…>` slots in `CONTEXT.md`,
   `ROADMAP.md` and `SETUP.md`. Use what the repo already says (README, package files, existing docs). Ask only for
   what you can't find, such as the current sprint or milestone names. Leave `<…>` rather than invent facts.
   Same for the one-paragraph project description if the installer created `CLAUDE.md`.
7. **Check:** `TPL/check.sh TARGET`. Fix every FAIL (re-run until 0 FAIL). Read the WARNs to the user in one line
   each. Some are expected: missing labels (step 8), and `collab.name` not set yet (step 8).
8. **Ask before anything outward or global.** One confirmation listing all three:
   - commit + push the base branch (`git add -A && git commit -m "collab: adopt Collab-template" && git push`, plus
     the attribution trailer your session specifies), or, if the repo's docs say changes reach the base through
     PRs, push a branch and open a PR into the base,
   - create the GitHub labels (`scripts/collab/labels.sh` in TARGET),
   - set this machine's name (`git config --global collab.name <name>`).
   Do only the parts the user OKs.
9. **Report:** what was installed and what was skipped (and why), check result, the ack each collaborator should append
   in `COLLABORATION.md §9`, and the two things every other collaborator does on their PC: clone + `git config
   --global collab.name <name>`, or tell their Claude "join this collab repo". End with how to work from now on:
   open Claude Code at the repo root and ask for the task. The hook shows who's live, and Claude runs
   `session.sh start` itself.

## Join (the repo already has it; a new PC or a new collaborator)

1. The repo must be cloned. If it isn't, ask where to clone it, then `gh repo clone <owner/name> <dir>`.
2. Read `coordination/collab.conf` → `PEOPLE`. Ask which one the user is if git's `user.name` doesn't make it
   obvious.
3. Ask before setting `git config --global collab.name <name>`.
4. Run `scripts/collab/session.sh status` (who's live, the lock, handoffs) and `TPL/check.sh <repo>` if TPL is
   available. Report anything flagged.
5. If they haven't acked yet, offer to add their ack line to `COLLABORATION.md §9`. It's human-only, so it goes in
   a session and `flush` opens a PR. That's expected.
6. Tell them: open Claude Code at the repo root from now on.

## Don'ts

- Don't overwrite or rewrite existing project docs. The installer skips them, and so do you, unless the user asks
  you to merge.
- Don't run the install from inside a session worktree, or while other sessions are live (`session.sh status`
  after installing shows them). At install time the repo has no sessions yet.
- Don't push, create labels or change global git config without the user's OK (step 8).
- Don't edit the template itself (TPL) while setting up a project. Improvements to the template go to its own
  repo, separately and with the user's OK.
