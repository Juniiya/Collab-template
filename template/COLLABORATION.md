# {{PROJECT}} — Collaboration rules

{{PEOPLE_AND}} build {{PROJECT}}, often at the same time, each with their own Claude Code (sometimes several
sessions each). These rules keep concurrent work from colliding. They bind **every human and every Claude**.

Companion docs: [`coordination/starter-prompt.md`](coordination/starter-prompt.md) (how a session starts and
ends) · [`coordination/branch-protocol.md`](coordination/branch-protocol.md) (cadence, the sprint lock) ·
[`coordination/pr-review-protocol.md`](coordination/pr-review-protocol.md) (the review bot) ·
[`coordination/CLAUDE-collab.md`](coordination/CLAUDE-collab.md) (Claude's standing rules).

## The golden rule — pull before you push

Always, in this exact order:

```bash
git add -A
git commit -m "..."
git pull --rebase     # replay your commit on top of whatever the other pushed
git push
```

- **Commit first.** A rebase only ever replays *committed* work — it never touches uncommitted edits and never
  silently drops a commit. Committing first is what makes the pull safe; you do **not** lose your local work.
- `git pull --rebase` integrates the other person's pushed work and replays yours on top, keeping history
  linear (no merge commits).
- If the same lines were changed by both, the rebase **pauses** with conflict markers. Resolve them,
  `git rebase --continue`, then push. Nothing is lost.
- A **rejected push** ("updates were rejected…") is the safety net working: the remote moved ahead. Pull, don't
  force.
- Inside a session worktree the same rule is spelled `git fetch origin && git rebase origin/main` — see
  [`starter-prompt.md` Step 5](coordination/starter-prompt.md). (After the branch's first `push -u`, a bare
  `git pull --rebase` only pulls your *own* branch, not `main`.)

Claude has this baked in as a standing rule — see [`coordination/CLAUDE-collab.md`](coordination/CLAUDE-collab.md).

## Coordinate who works where — markers

Two layers, by lifetime:

- **`coordination/sessions/<name>-<slug>.md`** — per Claude session, ephemeral. Created when a session opens its
  worktree (per [`coordination/starter-prompt.md`](coordination/starter-prompt.md)), deleted when the branch is
  merged and the worktree is pruned. This is the real-time "who is touching what right now" signal. Multiple
  concurrent sessions per person get distinct files via distinct slugs — `alice-task7.md` and
  `alice-docs-pass.md` coexist without colliding.
- **`coordination/<name>.md`** — per person, slow-moving narrative. Today's priorities, end-of-day handoff
  notes, longer-running context. Touched maybe daily, not per session. Not where real-time "what I'm doing now"
  lives — that is `sessions/`, so parallel sessions don't overwrite each other's status.

Rules for both layers:

- You only edit your own files (never another session's marker, never the other person's narrative file).
  Both layers auto-merge clean as a consequence.
- To see who's doing what right now: `ls coordination/sessions/`. Read the relevant ones; don't touch them.
- These are courtesy signals, not locks. The only hard signal is `coordination/sprint-active.lock` — see
  [`coordination/branch-protocol.md §4`](coordination/branch-protocol.md).

## Keep commits small and frequent

Smaller commits = smaller overlap = smaller, rarer conflicts. Push often so the other side sees your work sooner
(and so your pull-before-push has less to replay).

## Edit shared logs append-style

`CONTEXT.md`'s decisions log, the `ROADMAP.md` status block, any shared working-order checklist — **add at the
end or flip a single checkbox** rather than rewriting a whole block. Same-line rewrites are the main source of
conflicts.

## Soft area ownership

Where you can, split by area: a different module or doc each, or one working-order step at a time. The
`ROADMAP.md` active sprint is the shared "what's next" — pick distinct items.

## Never force-push `main`

Force-with-lease to your **own** session branch is fine (you're its only owner). Never force-push `main`, never
touch other people's branches, only ever push to this repo.

## When Claude hits a conflict it can't resolve confidently

Claude resolves conflicts when both intents are clear; when they aren't, it **surfaces the conflict to you
rather than guessing.**
