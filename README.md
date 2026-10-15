# Collab-template

The collaboration rules from **Oathtide**, extracted so every shared project works the same way: several people,
each with their own Claude Code (often several sessions each), on one repo, without stepping on each other.

What you get in a repo:

- **Worktree per Claude session** + a per-session marker, flushed to `main` within minutes (trunk-based).
- **Commit → pull --rebase → push**, never force `main`; append-only shared logs; soft area ownership.
- A **sprint-active lock** for sprint transitions, DoR proposals with leans + acks, inter-sprint hygiene.
- An optional **cron PR-review bot** (per claude.ai user) with a human-only file list.
- A **triage table**: GitHub Issues (`followup`) · `FEATURES.md` · `INFRASTRUCTURE.md` · `ROADMAP.md` · ADRs.
- Templates: ADR, DoR proposal, session marker, person file, autonomous-run log, spike journal.
- `.claude/settings.json` with git allow-rules and force-push deny-rules; a label script.

## Install into a repo

```bash
git clone https://github.com/Juniiya/Collab-template.git
Collab-template/install.sh --target path/to/repo --people "Juniiya,Jorn"
#   optional: --project "Name" --slug Name --repo owner/name --adr-dir docs/adr
#             --migrations-dir db/migrations/ --always-read "ENGINEERING.md" --on-demand "…" --toolchain "…"
#             --no-claude-md --dry-run
Collab-template/check.sh path/to/repo          # 0 FAIL = plug and play
```

The installer **never overwrites**: files that already exist are listed as skipped (merge by hand). It appends a
`## Collaboration` block that imports `coordination/CLAUDE-collab.md` to the repo's `CLAUDE.md` (or creates
one), creates one person file per collaborator, and records its settings in `coordination/collab.conf`.

Then: fill the `<…>` slots in `CONTEXT.md` / `ROADMAP.md` / `SETUP.md`, commit + push `main`, run
`scripts/collab/labels.sh`, have everyone ack `coordination/branch-protocol.md §8`, and start each session with
the block in `coordination/starter-prompt.md`.

## Layout

```
install.sh   check.sh   REVIEW.md
template/
  CLAUDE.md block → coordination/CLAUDE-collab.md      Claude's standing rules (imported)
  COLLABORATION.md                                     the git + marker rules (humans and Claudes)
  coordination/starter-prompt.md                       session start → work → flush → end
  coordination/branch-protocol.md                      cadence, handoffs, sprint-active lock, acks
  coordination/pr-review-protocol.md                   the cron review bot
  coordination/sprint-process.md                       cadence, hygiene checklist, milestone gate
  coordination/_dor-template.md _session-marker.md _person-file.md _run-log.md   spikes/  sessions/
  docs/adr/0000-template.md                            (installed to --adr-dir)
  FEATURES.md  INFRASTRUCTURE.md                       speculative backlogs
  CONTEXT.md  ROADMAP.md  SETUP.md                     stubs, only if the repo lacks them
  .claude/settings.json   scripts/collab/labels.sh
```

## Tested

`check.sh` passes on a fresh install. The full lifecycle was run with the documented commands, verbatim,
against a bare remote with two collaborators: worktree, marker push, a concurrent push from the other person,
the non-fast-forward retry, flush, session end and prune. Also tested: a re-install (writes nothing, no double
`CLAUDE.md` block), three people, an empty repo (check FAILs until `main` is pushed) and a repo with no
remote (the installer asks for `--repo`). Not tested: macOS's bash 3.2 and Git-for-Windows bash. Both should
work (the scripts avoid bash-4-only features), but they haven't been run there.

## Changes vs the Oathtide original

Seven bugs were fixed while extracting. They're listed in [`REVIEW.md`](REVIEW.md#bugs-fixed-in-this-template):
the worktree `pull --rebase` no-op, the failing `branch -d` prune, labels that never existed, a hard-coded model
name, machine paths, no force-push guard, and fresh repos being unable to start a session. `REVIEW.md` also has
a measured critique and a proposed lean v2 that hasn't been applied yet.
