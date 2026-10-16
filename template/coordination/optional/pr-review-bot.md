# Optional — the cron-scheduled PR review bot

> **Off by default.** Lean v2 reviews with `/code-review` before a flush and needs a human approval only for
> human-only files (`COLLABORATION.md §3`). Set this bot up only when PRs regularly sit waiting for review — two
> or more collaborators active and opening PRs. Each run costs a claude.ai routine execution (every 30 min = 48
> a day per user), so delete it again when it has nothing to do.

What the scheduled review-bot Claude does when it wakes up. The bot is a remote Claude routine that runs
against `{{REPO}}` on a cron schedule (default: every 30 min). Its job: keep the open-PR queue from piling up
between human work sessions.

## Why this exists

The default flush path is a fast-forward of `{{BASE}}` (`session.sh flush`). Human-only files and `flush --pr`
changes go through a PR instead ([`COLLABORATION.md §3`](../../COLLABORATION.md)). PRs need someone to review and process them — otherwise the queue
grows and either work stalls or gets merged sloppily.

The bot is that someone for the routine cases. It does NOT replace human review for the high-risk classes
([§Human-only files](#human-only-files)); it keeps the routine queue moving.

## Cadence + per-user isolation

Default cadence: **every 30 minutes**. Tune it with `/schedule` on your own claude.ai account.

The bot runs **per Claude user**, not globally — scheduled routines live on each individual claude.ai account
(one collaborator's routines are invisible to the other). Each collaborator spawns their own on their first
session.

- **One bot per user is the rule.** Check `/schedule list` before creating one.
- **Two bots at once** (one per user) is acceptable but wasteful. The race handling in
  [§Failure modes](#failure-modes-the-bot-must-tolerate) prevents double merges and corrupted state — the
  loser of any race aborts cleanly. Duplicate review comments are possible but harmless.
- **Three+ bots from one user is a bug.**

Routine IDs are private per account and not committed here.

## Setup — creating the routine

When a session finds no bot for this user, it creates one with this configuration:

- **Name:** `{{PROJECT}} PR review bot`
- **Cadence:** every 30 minutes (`*/30 * * * *` or equivalent)
- **Prompt** (paste verbatim):

  ```
  Wake up against https://github.com/{{REPO}}. Read
  coordination/optional/pr-review-bot.md on {{BASE}} and follow its per-PR
  decision tree for every open PR (drafts excluded).

  On first run only, create labels needs-human, ci-failing,
  skip-auto-review if absent (gh label create).

  Reply with a one-paragraph summary: PRs processed / auto-merged /
  flagged for human / waiting on CI.
  ```

If claude.ai routines aren't available where you are (a chat bridge, offline), set it up later from a claude.ai session.

## Per-PR decision tree

For each open PR (drafts excluded):

1. **Fetch state:**
   `gh pr view <num> --json number,title,labels,isDraft,author,files,headRefOid,mergeable,reviewDecision`.
2. **Skip if `isDraft: true`.**
3. **Skip if labelled `needs-human` or `skip-auto-review`** — the human is driving.
4. **Wait for CI:** `gh pr checks <num> --json name,state,conclusion`.
   - Pending → leave it, revisit next cycle.
   - Red → comment with the failing checks and their last error lines (`gh run view --log`), apply
     `ci-failing`. Do NOT merge.
   - Green → continue.
5. **Check the diff:** `gh pr diff <num>`. Apply `/code-review` heuristics at medium effort: correctness bugs,
   security issues, obvious test gaps, conformance to the project's engineering rules{{ENGINEERING_REF}}.
   Classify each finding: **blocker** / **suggestion** / **nit**.
6. **Decide:** **auto-mergeable** if no blocker AND no file in the [Human-only list](#human-only-files);
   otherwise **comment-only**.
7. **Act:**
   - **Auto-merge:** approving review with the finding summary (suggestions + nits in the review body, not
     inline — less noise), then `gh pr merge <num> --rebase --delete-branch`.
   - **Comment-only:** non-approving review with the findings + the `needs-human` label so the next cycle skips
     it.

## Human-only files

The bot may **comment** on PRs touching these but **never auto-merges** them. They steer the project's
workflow, engineering bar or committed architecture — a human eyeball is mandatory:

- Every path matching the `HUMAN_ONLY` globs in `coordination/collab.conf` (the same list `session.sh flush`
  enforces), and this file.

For those PRs the bot posts its findings and applies `needs-human`. Merge stays manual.

## Failure modes the bot must tolerate

- **gh rate-limited:** back off; retry next cycle.
- **PR closed during processing:** detect via `gh pr view`; abort cleanly.
- **Merge conflict on rebase-merge:** comment "rebase locally to resolve" + `needs-human`.
- **New commits pushed during processing:** compare `headRefOid` before merging; abort if it changed.
- **Labels missing:** create `needs-human` / `ci-failing` / `skip-auto-review` on first run
  (`scripts/collab/labels.sh` creates them up front).

## How to find what the bot did

- Pending-human PRs: `gh pr list --state open --label needs-human`.
- CI-failing PRs: `gh pr list --state open --label ci-failing`.
- Merged with a review: `gh pr list --state merged --json number,reviews`.

The trail lives in PR comments, reviews and labels — no separate log file.

## When to update this file

- A new file class needs human-only protection → add it to [Human-only files](#human-only-files).
- The cadence is wrong (too noisy / too slow) → change the routine and record the new value in §Cadence.
- A new label convention → document it here.

Changes to this file are themselves human-only — open a PR.

## Disabling / pausing the bot

- **Pause for one PR:** apply `skip-auto-review`.
- **Pause globally:** delete the scheduled routine.
- **Resume:** recreate it with the same name, prompt and cadence.
