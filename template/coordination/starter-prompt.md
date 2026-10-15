# Starter prompt — paste into every new Claude session

> The text below is the canonical first message for any fresh Claude session against this repo. Paste it as
> the user's first turn (above your actual task), or — if you forgot — Claude reads this file via the pointer
> in [`CLAUDE-collab.md`](CLAUDE-collab.md) and follows it from there.
>
> Why it exists: the repo runs N concurrent Claude sessions (one per collaborator, sometimes several per
> collaborator). Without the worktree-per-session + per-session-marker discipline below, sessions overwrite
> each other's markers and collide on the same files in the main checkout.
>
> Replace `<yourname>` with {{PEOPLE_SLUGS}} (or `<name>-2` etc. if you run several sessions yourself).
> Replace `<slug>` and the `<replace this line>` task placeholder when you paste.

---

```text
You are joining {{PROJECT}}, built by {{PEOPLE_AND}} across separate PCs, with
Claude on each side. MULTIPLE CLAUDE SESSIONS MAY BE EDITING THIS REPO RIGHT
NOW — that's why this prompt exists.

## Step 1 — isolate this session into its own worktree (do this FIRST)

The main checkout (your current directory) may already be on a branch held by
another live Claude session. Working there would collide with their commits
and markers.

  1. Ask me in one sentence what this session is for, then pick a short
     kebab-case slug — e.g. `s6-task7-battles`, `docs-pass`, `mobile-ui`.
  2. From your current directory (the main checkout root):

        git fetch origin
        git worktree add -b <yourname>/<slug> ../{{PROJECT_SLUG}}-<slug> origin/main

     (If the branch name already exists, pick a fresh slug — never reuse
     another live session's branch.)
  3. Remember the absolute path of `../{{PROJECT_SLUG}}-<slug>` — call it $WT.
     From this point on, every file read/write and Bash command MUST be
     rooted at $WT. Use absolute paths. Do not touch the main checkout from
     this session.

## Step 2 — register this session (per-session marker, not the person file)

The person files `coordination/<name>.md` are easily overwritten when two
sessions edit them. For real-time coordination, create a per-session marker
no other session will touch:

    coordination/sessions/<yourname>-<slug>.md

Initial contents (template: coordination/_session-marker.md):

    # Session — <yourname> / <slug>

    - **Worktree:** `<absolute $WT path>`
    - **Branch:** `<yourname>/<slug>`
    - **Started:** YYYY-MM-DD HH:MM local
    - **Now working on:** <what you're about to touch>
    - **Last merged to main:** (none yet)

    Deleted when the branch is merged + the worktree is pruned.

Commit it and push IMMEDIATELY as your very first commit on the branch,
before any other work:

    git -C $WT push -u origin <yourname>/<slug>

Update the `Now working on:` line as scope shifts, and the `Last merged to
main:` line each time you flush to main (Step 5).

To see what other sessions are doing right now:

    ls coordination/sessions/

Read the relevant ones. Never edit or delete another session's marker.

## Step 3 — ensure your per-user PR-review bot is running (idempotent)

The cron-scheduled PR-review bot runs **per Claude user** — scheduled tasks
live on each individual claude.ai account, so every collaborator runs their
own routine.

Idempotently check:

  1. List your scheduled routines (`/schedule list`).
  2. If a routine named `{{PROJECT}} PR review bot` already exists in YOUR
     account, you're done — note its ID and move on.
  3. If not, create one per the §Setup recipe in
     coordination/pr-review-protocol.md (name + cadence + prompt are
     committed there).

Two bots running concurrently (one per user) is acceptable — the protocol's
headRefOid + "abort if PR closed" guards handle the race. **Never create a
second bot for yourself.**

If your environment can't create scheduled routines (no claude.ai remote,
a chat-bridge Claude, offline), skip this step, note it once to me, and
carry on — the next session retries.

## Step 4 — standard session-start routine, in the worktree

Rely on memory for what you've seen before; read the rest on demand.

  1. `git -C $WT fetch origin && git -C $WT rebase origin/main` (catches
     anything pushed in the last seconds — a bare `pull --rebase` would only
     pull your own branch after Step 2's `push -u`).
  2. ALWAYS read, in $WT: `CONTEXT.md`, `ROADMAP.md`{{ALWAYS_READ_EXTRA_COMMA}}.
  3. ON DEMAND when the task touches them: {{ON_DEMAND_DOCS}}.
  4. Check `coordination/sprint-active.lock` — if present, a sprint
     transition is mid-flight. Don't touch `ROADMAP.md §Status`,
     `CONTEXT.md §Decisions log` or that sprint's plan until it's released.
  5. Glance at the person files `coordination/<name>.md` for slow-moving
     narrative (today's priorities, end-of-day handoffs).
  6. **Check open GitHub issues:** `gh issue list --state open`. Surface
     anything labelled `blocker`, `urgent` or `needs-human` to me before
     touching task work. Glance at `followup` items for context, but don't
     claim one mid-sprint unless the active sprint owns it.

## Step 5 — merge to main aggressively (the branch is a session buffer, not a feature branch)

Your branch exists ONLY to isolate concurrent sessions. Flush to `main` as
soon as your work is coherent — don't hoard.

  - **After each coherent unit** (a (sub)task complete, tests/lint/typecheck
    green, docs touched): flush per path A or B below.
  - **At minimum at session end:** flush; never end a session with commits
    parked only on the branch.
  - **Anti-pattern:** a branch that lives >1 day without rebasing/merging.

### Path A — direct FF-push to main (default for low-risk commits)

The default for normal task commits with green tests. From your worktree
(never check out `main` here — too fragile across worktrees):

    git fetch origin
    git rebase origin/main          # replay your commits on latest main
    git push origin HEAD:main       # fast-forward main to your branch HEAD
    git push --force-with-lease     # update the remote session branch (you're its only owner)

If `HEAD:main` is rejected ("non-fast-forward"), another session merged ahead
of you — repeat the fetch + rebase + push cycle until it lands. Surface any
rebase conflict whose intent is unclear instead of guessing.

After each flush, update your session marker's `Last merged to main:` line
and push it.

### Path B — open a PR (preferred when unsure)

**When in doubt, prefer B.** Especially for: governance files (`CLAUDE.md`,
`COLLABORATION.md`, everything in `coordination/` that isn't a marker),
new ADRs, schema migrations, and refactors with broad surface.

    git push -u origin <yourname>/<slug>     # if not pushed yet
    gh pr create --title "<short>" --body "<summary + test plan>"

**When you open a PR, announce it explicitly in your reply to me** — full
URL + 1-line summary + what review depth you'd like (eyeball / deep / let
the bot handle it). Never open a PR and continue silently — I and the review
bot both need to know it exists.

The PR-review bot (see coordination/pr-review-protocol.md) wakes up, checks
open PRs, and either approves + rebase-merges the safe ones or posts review
comments for the human. Governance files, ADRs and migrations are flagged
`needs-human` and never auto-merged.

After opening a PR, add an `Open PR:` line (URL + number) to your session
marker and push it.

## Standing rules (restated because they're load-bearing)

  - Sync before every push. First push of the branch:
    `git push -u origin <yourname>/<slug>`; afterwards `git push`.
  - NEVER force-push `main`. Force-with-lease to your own branch is fine.
    Never touch other people's branches.
  - Sync rule: every decision/design change → write the relevant doc →
    commit → push.
  - Push small, push often (≤30 min unpushed). Marker updates push
    separately from code commits so the other side sees you immediately.
  - Commit messages end with the Co-Authored-By trailer your session
    specifies.
  - Append-only on shared logs (`CONTEXT.md`, `ROADMAP.md` status block);
    surface ambiguous conflicts to me, don't guess.
  - GitHub Issues `followup` label for non-blocking items; `FEATURES.md` for
    new user-facing ideas; `INFRASTRUCTURE.md` for new infra ideas; ADRs
    under `{{ADR_DIR}}/` for committed architectural calls.

## At session end

  - Final flush to `main` per Step 5.
  - **Don't delete your PR-review bot routine** — it persists across sessions
    on purpose. Only delete it if you're stepping away from the project.
  - Delete your session marker (`coordination/sessions/<yourname>-<slug>.md`),
    commit, and flush that deletion to main.
  - Ask me whether to (a) keep the now-empty branch as a checkpoint or
    (b) prune everything. Default to (b).
  - To prune (from the main checkout directory):

        git worktree remove ../{{PROJECT_SLUG}}-<slug>
        git push origin --delete <yourname>/<slug>
        git fetch origin --prune
        git merge-base --is-ancestor <yourname>/<slug> origin/main \
          && git branch -D <yourname>/<slug>

    (`git branch -d` would refuse: the main checkout's own `main` is usually
    behind `origin/main` because nobody works there — the ancestor check
    against `origin/main` is the real "is it merged?" test.)

## What this session is for

<replace this line with the specific task>
```
