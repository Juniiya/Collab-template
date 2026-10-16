# Collab-template — lean v2

Plug-and-play collaboration rules for a repo where several people work at once, each with their own Claude Code
(often several sessions each). Distilled from **Oathtide**, then made leaner ([`REVIEW.md`](REVIEW.md) has the
measurements behind every change).

**How it works in one breath:** every Claude session gets its own git worktree and branch (`<you>/<slug>`), the
branch *is* the "who's working on what" marker, work is fast-forwarded onto `main` within minutes, governance
files need a second human, and one script does all the mechanics. A SessionStart hook shows each new session
who else is live.

## Quick start

### Let Claude do it

- **This repo installed as a skill** (`git clone https://github.com/Juniiya/Collab-template.git
  ~/.claude/skills/collab-template`): open Claude Code in the target repo and say
  **"set up the collab template in this repo"**. For a teammate's new PC: **"join this collab repo"**.
- **No skill installed:** paste this into Claude Code in the target repo:
  > Set up https://github.com/Juniiya/Collab-template in this repo: `gh repo clone Juniiya/Collab-template`
  > somewhere outside this repo, read its `SKILL.md` and follow it.

Claude follows [`SKILL.md`](SKILL.md): it detects what it can, asks for the rest, shows a dry run, installs,
fills the stubs, runs the checker, and **asks before** pushing, creating GitHub labels or changing your global git
config.

### By hand

1. **Get the template:** `git clone https://github.com/Juniiya/Collab-template.git` (outside your project).
2. **Preview:** `Collab-template/install.sh --target path/to/repo --people "Juniiya,Jorn" --dry-run`.
   Optional: `--repo owner/name --base main --adr-dir docs/adr --adr-log docs/DECISION_LOG.md
   --migrations-dir db/migrations/ --always-read "ENGINEERING.md" --on-demand "…" --toolchain "…" --stale-hours 24
   --project "Name" --slug Name --no-claude-md`.
   - **`--base BRANCH`** (default `main`): the branch sessions start from and flush to. Use it when the team
     integrates on another branch, e.g. `develop` with `main` as the production release. Any base other than
     `main` makes `main` release-only: the rules say so, and `.claude/settings.json` denies Claude's pushes to it.
   - **`--adr-log FILE`**: the repo already keeps decisions in one file (e.g. `docs/DECISION_LOG.md`). The docs
     point there instead of an ADR folder, no `0000-template.md` is installed, and the file is human-only.
3. **Install:** the same command without `--dry-run`.
4. **Fill the `<…>` slots** in the new `CONTEXT.md`, `ROADMAP.md` and `SETUP.md`. They're only created if the
   repo didn't have them.
5. **Check:** `Collab-template/check.sh path/to/repo` should report 0 FAIL. WARNs are advice.
6. **Commit + push the base branch (`main` unless `--base`):** `git add -A && git commit -m "collab: adopt Collab-template" && git push`.
7. **Labels:** `scripts/collab/labels.sh` (from the repo root, needs `gh`).
8. **Every collaborator, once per machine:** `git config --global collab.name <yourname>` (one of `--people`,
   lowercase), then append an ack line in `COLLABORATION.md §9`.
9. **Work:** open Claude Code **at the repo root** (project hooks only load there) and ask for your task. The
   SessionStart hook shows who else is live, and Claude runs `session.sh start` itself.

The installer **never overwrites**: existing files are listed as skipped. It appends a `## Collaboration` block
with `@coordination/CLAUDE-collab.md` to the repo's `CLAUDE.md` (or creates one), and writes its settings,
including the human-only globs, to `coordination/collab.conf`.

## Daily use — `scripts/collab/session.sh`

| | |
|---|---|
| `status` | live sessions (who, intent, unmerged commits, files touched, STALE), sprint lock, flagged issues/PRs, roadmap status, leftovers |
| `start <slug> "<intent>"` | worktree `../<Repo>-<slug>`, branch `<you>/<slug>` from `origin/main`, intent published |
| `note "<intent>"` · `save` | update the intent · push the session branch without touching `main` |
| `flush [--pr] [--human-ok "<who>"]` | rebase on `origin/main`, fast-forward `main` (retries); human-only files → PR |
| `end [--keep] [--handoff "…"]` | refuses if unflushed; removes worktree, branches, intent; handoff → `handoff` issue |
| `cleanup [--remote]` | removes merged leftovers on this machine (`--remote`: your stale merged remote branches) |
| `lock show \| take "<sprint>" "<action>" \| release` | the sprint-transition lock |

## What's in the box

```
SKILL.md  install.sh  check.sh  REVIEW.md     (SKILL.md = how Claude sets it up for you)
template/
  COLLABORATION.md                    THE rulebook (git rule, sessions, flushing, docs budget, handoffs, lock, filing, acks)
  coordination/CLAUDE-collab.md       Claude's operating loop (imported by CLAUDE.md)
  coordination/starter-prompt.md      optional one-screen paste for sessions where the hook/import may not load
  coordination/sprint-process.md      ceremonies, compaction, hygiene, milestone gates
  coordination/_dor-lite.md           sprint DoR (normal sprints) · _dor-template.md (milestone kickoffs)
  coordination/_run-log.md · spikes/  autonomous-run log · spike journals
  coordination/optional/pr-review-bot.md   cron review bot — off by default
  docs/adr/0000-template.md           ADR template (installed to --adr-dir)
  FEATURES.md · INFRASTRUCTURE.md     speculative backlogs
  CONTEXT.md · ROADMAP.md · SETUP.md  stubs (only when the repo lacks them)
  .claude/settings.json               SessionStart hook + git allow rules + force-push deny rules
  scripts/collab/session.sh · labels.sh
```

## Tested

The tests ran against a bare git remote with two collaborators, using only `session.sh`:

- **Installer and checker:** `check.sh` gives 0 FAIL both before and after the install is pushed. A re-install writes nothing. An empty repo FAILs until `main` is pushed, and a repo with no remote asks for `--repo`.
- **Session lifecycle:** two parallel sessions both start. `status` shows each one's intent and the files it's touching. One flush lands while main moves underneath it.
- **Guards:** the human-only gate opens a PR and leaves main unchanged; `--human-ok` lands with an `Approved-by:` trailer; a dirty tree refuses to flush.
- **Lock and cleanup:** a second person can't take a held lock, and only the holder can release it. `end` refuses while anything is unflushed. `cleanup` removes Oathtide-style leftover worktrees and branches.
- **Hook:** it runs exactly as `settings.json` defines it, exits 0 and stays far below the 10k-character context cap.
- **Result:** two full sessions left **0 coordination commits on main** and nothing behind (no worktrees, branches or session refs).
- **`--base develop` + `--adr-log`:** `flush` lands on `develop` and `main` never moves; a decision-log change takes the PR path; `status` ignores non-session branches such as `codex/…` or `feature/…`; `check.sh` 0 FAIL. A default install renders the same docs as before the option existed.
- **GitHub:** custom `refs/sessions/*` refs verified on real GitHub. The `gh` filters were run read-only against real issues and PRs.

Not tested: actually creating PRs, issues or labels on GitHub (those paths fail closed and leave main unchanged); macOS bash 3.2 and Git-for-Windows bash (the scripts avoid bash-4-only features, but haven't been run there).

## History

- **v2 (lean)** — `session.sh` + hook, the branch as marker, solo-friendly human-only gate, one rulebook, context
  budget, handoff issues, DoR-lite, the review bot made optional. See [`REVIEW.md`](REVIEW.md).
- **v1** (`7e6cca2`) — the faithful extraction of Oathtide's rules with seven bugs fixed.
