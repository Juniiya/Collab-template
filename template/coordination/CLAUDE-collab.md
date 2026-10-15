# Claude — collaboration rules for {{PROJECT}}

> Imported from the project `CLAUDE.md` (`@coordination/CLAUDE-collab.md`). {{PEOPLE_AND}} build this repo
> concurrently, each with their own Claude. These rules are how every session behaves.

## When starting a new session — read the starter prompt first

If this session was not opened with [`coordination/starter-prompt.md`](starter-prompt.md) pasted into the first
user message, **read that file now and follow it before anything else.** It establishes the
worktree-per-session + `coordination/sessions/<name>-<slug>.md` per-session-marker discipline, the aggressive
merge-to-`main` cadence and the idempotent per-user PR-review-bot check
([`pr-review-protocol.md`](pr-review-protocol.md)) that keep multiple live Claude sessions from colliding on
the same files in the main checkout. The load-context routine below runs *inside* the worktree the starter
prompt sets up.

## At the start of every session — load context

1. **Sync first** — the other collaborator may have pushed (`git fetch origin && git rebase origin/main` in the
   worktree).
2. Read **`CONTEXT.md`** — the project state: what it is, locked decisions, the decisions log, what's open,
   what's next.
3. Check **`ROADMAP.md`** — the sprint plan and which sprint is active.
4. Read {{ALWAYS_READ_EXTRA}} — required before writing code.
5. On demand, when the task touches them: {{ON_DEMAND_DOCS}}.

These files ARE the project's memory. On a fresh machine with no prior Claude memory, reading them fully
restores context. You may also save the key facts into your own memory for faster recall later.

## Sync rule — keep this repo current (standing instruction)

Whenever a decision is made or a design change is discussed:

1. Update the relevant file(s): `CONTEXT.md` for decisions / state / "what's next"; the design or architecture
   doc for detail; an ADR under `{{ADR_DIR}}/` for load-bearing architectural calls.
2. Commit → sync (`git pull --rebase`, or fetch + rebase in a worktree) → push. Always pull-before-push — see
   [`COLLABORATION.md`](../COLLABORATION.md).

**Push authorisation:** the repo owners have **durably authorised pushing to this repo** — push without
re-asking each time. Never force-push `main`; only ever push to this repo. *(Delete this paragraph if your team
wants Claude to ask before every push.)*

## Collaboration — the essentials

The full rules are in [`COLLABORATION.md`](../COLLABORATION.md):

- **Pull before push, always.** Commit first, so the rebase only ever replays committed work and nothing is
  lost. A rejected push means the remote moved — pull, don't force.
- **Markers:** register every session in `coordination/sessions/`; keep your person file
  `coordination/<name>.md` for slow narrative. Only edit your own files.
- Keep commits small; edit shared logs (`CONTEXT.md`, `ROADMAP.md`) append-style; resolve conflicts when the
  intent is clear, otherwise ask.
- Commit messages end with the `Co-Authored-By:` trailer your Claude Code session specifies (don't hard-code a
  model name here — it goes stale).

## Conventions

- `CONTEXT.md` is the single source of truth for "what is decided" — keep its decisions log accurate.
- Locked decisions are not relitigated without the humans.
- `ROADMAP.md` is the single source of truth for "where are we".

## Follow-ups & non-blocking backlog (GitHub Issues)

Items that surface during sprint work and are worth doing later — but are **not** sprint tasks — go to
[GitHub Issues with the `followup` label](https://github.com/{{REPO}}/issues?q=label%3Afollowup), not to a
markdown file.

- **Filing:** `gh issue create --label followup,<area> --title "<short>" --body "<context>"` where `<area>` is
  one or more of `flake`, `testing`, `tooling`, `ci`, `lint`, `build`, `design`, `planning` (or a new label —
  `gh label create`). `scripts/collab/labels.sh` creates the standard set.
- **Auto-closing on merge:** include `Closes #N` (or `Fixes #N`) in the commit / PR body that resolves it.
- **Browsing:** `is:open label:followup` is the canonical "what's claimable right now" list.

Sprint planning, design decisions, architecture and narrative state stay in their markdown homes
(`ROADMAP.md`, `CONTEXT.md`, design docs, ADRs). Issues are the backlog axis only.

## Where to file new work — triage table

Pick the destination **before** writing it down anywhere. If an item belongs in two places, file in both and
cross-link.

| The item is… | File it as… | How |
|---|---|---|
| **Bug / flake / tooling gap found *during* sprint work** | GitHub Issue, `followup` label | `gh issue create --label followup,<area> …` (above). |
| **A new user-facing surface (UI, mechanics, channels) that doesn't exist yet** | New entry in [`FEATURES.md`](../FEATURES.md) | Copy the template at the bottom; status starts `draft` (or `stub`). |
| **A new deployment topology, container split, observability tier or other operator-facing infra** | New entry in [`INFRASTRUCTURE.md`](../INFRASTRUCTURE.md) | Same shape as FEATURES.md. |
| **In-sprint task that fits the current sprint's scope** | Sub-task on the active sprint in [`ROADMAP.md`](../ROADMAP.md) | Append a sub-bullet; no new top-level task without a Definition-of-Ready ack. |
| **A load-bearing architectural decision with a dated rationale** | New ADR under `{{ADR_DIR}}/` | Copy `{{ADR_DIR}}/0000-template.md`. |

## Feature and infrastructure backlogs

- [`FEATURES.md`](../FEATURES.md) — ideas for **new** user-facing features the project might build but isn't
  yet planning (Gherkin user stories, open questions, iterative discussion). **Not loaded by default**; read it
  when reasoning about a specific feature or planning a sprint. **Graduation:** when an entry becomes scheduled
  work, link it from a `ROADMAP.md` sprint slot (and an ADR if architectural), then flip it to `accepted`.
- [`INFRASTRUCTURE.md`](../INFRASTRUCTURE.md) — the infra twin: deployment topology, containers, service
  boundaries, operational stacks. Same template and graduation, plus an ADR for every load-bearing infra
  decision.
- Distinction: GitHub Issues = "fix/finish a thing the code already has"; FEATURES / INFRASTRUCTURE = "consider
  adding a thing the code doesn't have".

## Fresh machine?

See [`SETUP.md`](../SETUP.md) — the step-by-step for getting Claude running on a new PC, for any collaborator.
