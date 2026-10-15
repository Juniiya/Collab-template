# Async-pairing protocol — branch / push / handoff cadence

> The everyday operating rhythm for several people + their Claudes working {{PROJECT}} concurrently.
> **This doc decides cadence; [`COLLABORATION.md`](../COLLABORATION.md) decides the git rules.** Read both —
> this one is shorter. Acceptance: every collaborator acks it with a commit (see [§8](#8-acknowledgements)).

## 1. Branching — trunk-based on `main`, with session-isolation worktrees

- **`main` is the long-lived branch.** Everything ends up on `main` — trunk-based development at heart.
- **Session-isolation worktrees, per [`starter-prompt.md`](starter-prompt.md):** each live Claude session
  creates a short-lived branch (`<yourname>/<slug>`) in its own git worktree, so concurrent sessions don't
  collide on the same files in the main checkout. These branches are NOT feature branches — they're
  session-local buffers that flush to `main` continuously per
  [`starter-prompt.md` Step 5](starter-prompt.md). Typical lifetime: minutes to hours, rarely more than a day.
- **Two flush paths, per [`starter-prompt.md` Step 5](starter-prompt.md):**
  - **Path A — direct FF-push to `main`** (default for green low-risk commits):
    `git push origin HEAD:main` from the worktree.
  - **Path B — open a PR** (preferred when unsure; required for governance files, ADRs, schema migrations):
    `gh pr create`, then the review bot ([`pr-review-protocol.md`](pr-review-protocol.md)) or a human merges.
- **Exception — risky spikes.** A throwaway spike repo (e.g. `/tmp/{{PROJECT_SLUG}}-spike-<topic>/`) is the
  right home for exploratory code; only the **decision artefact** (an ADR, a spike journal under
  `coordination/spikes/`) lands on `main`.
- **Never force-push `main`.** Force-with-lease to your own session branch is fine (you're the only owner).

## 2. Push cadence — push small, push often

The git rule (`add → commit → pull --rebase → push`) is in
[`COLLABORATION.md`](../COLLABORATION.md#the-golden-rule--pull-before-you-push). **This is when to invoke it:**

- **After each meaningful commit.** A commit that closes a task, lands a section or finishes a coherent edit →
  push it immediately. Don't pile commits locally.
- **Before stepping away** for more than ~30 minutes — even mid-task. Half-finished work is fine to push if
  marked as such (`WIP:` prefix); a closed laptop with unpushed commits is not fine.
- **At session end** — last act before clearing the marker.
- **Why:** the other side's pull-before-push has less to replay; the marker reflects the repo's real state.

## 3. Handoff cadence — the marker discipline

The marker convention is in [`COLLABORATION.md`](../COLLABORATION.md#coordinate-who-works-where--markers).
**This is when to touch yours:**

| Moment | What to do with your session marker (and person file) |
|---|---|
| **Before** opening editors | Set *Now working on* to the specific file(s) you'll touch + the task #. Push the marker update **first**, separately, so the other side sees it immediately. |
| **During**, if scope shifts | Update *Now working on* and push — even mid-session. |
| **After** a session ends | Delete the session marker; in your person file write "(idle — last did X, YYYY-MM-DD)" plus any handoff. |
| **Glance at the others'** | Before you start editing anything. Especially before touching shared logs (`CONTEXT.md`, `ROADMAP.md`, `coordination/sprint-active.lock`). |

The marker is a **courtesy signal, not a lock** — the lockfile below is the only hard signal.

## 4. The sprint-active lockfile — `coordination/sprint-active.lock`

Markers handle *task*-level coordination. **Sprint *transitions* need a hard lock**, because two markers can't
see each other do an atomic "flip ROADMAP status + check DoD + open the next sprint" — and a botched transition
is costly (a half-flipped ROADMAP, a sprint started on a DoR that wasn't met).

- **Path:** `coordination/sprint-active.lock` (plain text). **Held when present; absent when free.** Whoever
  creates it (in a commit) holds it; whoever deletes it (in a commit) releases it.
- **Contents (single block, no prose):**

  ```
  Sprint: <N> — <name>            e.g. "Sprint 1 — Design lock"
  Action: <transition action>     e.g. "closing S1 / opening S2"
  Held by: <{{PEOPLE_OR}}>
  Since: <YYYY-MM-DD HH:MM local>
  Notes: <optional one-liner>
  ```

### 4.1 When to take it
Only for **sprint-level transitions**: the kickoff checklist (confirming the Definition of Ready), the exit /
DoD checklist (flipping `ROADMAP.md §Status`), or a retro / sync that may rewrite shared planning files. **Not**
for normal task work — that's what markers are for.

### 4.2 When to release it
In the same commit (or the immediately-following commit) that completes the transition — minutes, not days.
**Maximum hold: 24 hours.** If the transition stalls, release with `Notes: paused` so someone else can pick it up.

### 4.3 If you arrive and the lock is held
Don't break it. Don't edit `ROADMAP.md §Status`, `CONTEXT.md §Decisions log`, that sprint's plan, or anything
else the transition touches. Work elsewhere, and update your own marker so the holder sees what you're doing.

### 4.4 If the lock is stale
If `Since:` is more than 24 h old and the holder hasn't pushed in that window: message them out-of-band first.
No response within a reasonable window → delete the lockfile in a commit titled
`coord: release stale sprint-active lock (held by <X> since <date>)`, then take it yourself if you proceed.

## 5. Sprint kickoff & exit — minimal checklists

The full ceremony lives in [`sprint-process.md`](sprint-process.md). The lock-holder's bare minimum:

**Kickoff** (lock held ~30 min): 1. confirm the Definition of Ready — every line checked (draft it first with
[`_dor-template.md`](_dor-template.md)); 2. flip `ROADMAP.md §Status` to this sprint; 3. append any kickoff
decisions to `CONTEXT.md`'s decisions log; 4. release the lock.

**Exit** (lock held ~30 min): 1. confirm the Definition of Done — every checkbox; 2. flip `ROADMAP.md §Status`
to done; 3. append a one-line summary to the decisions log if anything notable was settled; 4. release the
lock; whoever arrives next runs kickoff for the following sprint.

## 6. What "trunk hygiene" means in practice

- `main` is always green (CI on every push/PR once it exists; before that, "green" = docs build, links resolve).
- Anyone pulling `main` gets a coherent snapshot. No half-finished branch merges.
- No commit is older than ~30 minutes unpushed on any machine.
- Markers reflect reality within ±15 minutes.

## 7. If you violate the protocol

- **Own the cleanup.** If you forgot to push and the other side rebased on stale state, you do the resolution.
- **Flag it in chat**, not just in a commit — the other Claude / human needs to expect a re-pull.
- **Don't blame the other side** for not noticing a stale marker — your marker is your responsibility.
- **Don't relitigate the protocol in commit messages** — amend *this* doc via a PR and re-ack (§8).

## 8. Acknowledgements

Every collaborator acks this protocol by appending a single line below, in a commit. Existing acks are
append-only — never edit someone else's line.

{{ACK_LINES}}

---

References: [`COLLABORATION.md`](../COLLABORATION.md) (git rules) · [`CLAUDE-collab.md`](CLAUDE-collab.md)
(Claude's standing rules) · [`ROADMAP.md`](../ROADMAP.md) (sprint status) · [`sprint-process.md`](sprint-process.md)
(cadence, DoR / DoD).
