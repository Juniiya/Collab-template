#!/usr/bin/env bash
# Create (or update) the collaboration label set on the GitHub repo. Idempotent.
# Usage: scripts/collab/labels.sh [owner/repo]   (defaults to the current repo)
set -euo pipefail
R=${1:+--repo $1}
mk() { gh label create "$1" --color "$2" --description "$3" --force $R >/dev/null && echo "label: $1"; }
# backlog axis (coordination/CLAUDE-collab.md §Follow-ups)
mk followup  "c5def5" "Non-blocking backlog item found during sprint work."
mk flake     "fbca04" "Test or CI flake — intermittent failure mode."
mk testing   "bfd4f2" "Test infrastructure, harness, or test code."
mk tooling   "d4c5f9" "Build / repo / dev tooling."
mk ci        "0e8a16" "Continuous integration (workflows)."
mk lint      "c2e0c6" "Linting / formatting."
mk build     "5319e7" "Build system, bundler, package install."
mk design    "f9d0c4" "Visual language / design system."
mk planning  "1d76db" "Sprint planning / backlog triage."
# surfaced at session start (coordination/starter-prompt.md Step 4.6)
mk blocker   "b60205" "Blocks current work — surface to the humans before task work."
mk urgent    "d93f0b" "Time-sensitive — surface at session start."
mk handoff  "0052cc" "Work handed to the next session — close it when you pick it up."
# PR gate + optional review bot (COLLABORATION.md §3, coordination/optional/pr-review-bot.md)
mk needs-human      "e99695" "Needs a human decision or review; the bot skips it."
mk ci-failing       "b60205" "CI is red on this PR."
mk skip-auto-review "ededed" "Review bot: leave this PR alone."
