# Sprint process — cadence, hygiene, milestone gates

> How sprints run for {{PROJECT}}. [`branch-protocol.md`](branch-protocol.md) holds the lock mechanics;
> `ROADMAP.md` holds each sprint's Definition of Ready / Done and the status board.

## Sprint cadence

**Per sprint:**
1. **Kickoff** (sync, 30–60 min). Agree the goal, the tracks, the ownership split and the decisions the sprint
   depends on. Draft the open questions first with [`_dor-template.md`](_dor-template.md) so kickoff is short.
2. **Async work mid-sprint.** Register every session (`coordination/sessions/`), glance at the others'.
   Pull-before-push always.
3. **Mid-sprint sync** (async or 15 min). Optional — only when a track is blocked, behind or needs a decision.
4. **Review / debug** (sync, 30–60 min). Everyone pulls, runs, and walks the others through the sprint's work.
5. **Decision log update.** Anything locked is appended to `CONTEXT.md`'s decisions log.
6. **`ROADMAP.md` Status flipped.** Append-style, never rewriting prior lines.
7. **Retrospective only when a trigger fires** (~20 min): a missed gate, a repeated conflict, a protocol
   violation, a sprint that ran 2× its estimate. A retro every sprint is ceremony bloat for a small team.

**Per milestone:**
- **Playtest / user test.** Real people, a real session, a single named success metric.
- **Writeup committed:** `playtests/<milestone>-<date>.md`.
- **Milestone retrospective** — always, no trigger needed. This is the learning moment.
- **Status flip** in `ROADMAP.md`, and a major decisions-log entry for anything the test changed.

**Across the project:**
- One sprint at a time, in order. No two sprints in parallel.
- Sprints can be **paused** — via a person-file note ("paused YYYY-MM-DD, resuming when X").
- Sprints are scoped by deliverable, **not** by calendar. Durations are predictions, not commitments; if they
  diverge sharply, raise it.
- A test date with outside participants is a **commitment**: time-zone every published date, calendar-invite
  everyone, remind 24 h and 1 h before, treat no-shows as data.

## Inter-sprint hygiene checklist

Runs between **every** sprint, no exceptions:

- [ ] All work from the sprint committed and pushed (pull-before-push per `COLLABORATION.md`).
- [ ] `CONTEXT.md` decisions log has every decision made, appended (not rewritten).
- [ ] `ROADMAP.md` Status flipped — sprint done, next current. Append-style.
- [ ] CI green on `main`.
- [ ] Superseded design docs archived (move to an `archive/` folder rather than deleting).
- [ ] No stale session markers left in `coordination/sessions/`; person files cleared of the finished sprint's
      "working on X".
- [ ] Every collaborator's machine runs the sprint's work (fresh pull + install, sees the result).
- [ ] If a retrospective trigger fired, the retro ran *before* the next kickoff.
- [ ] Deferred items explicitly carried into the next sprint's DoR — never "we'll get to it" without writing it
      down.

## Definition of "Milestone Done"

A milestone is **not** done because its sprints are done. It's done when its **test gate** clears: the named
success metric got a yes from real participants, the writeup is committed, and `ROADMAP.md` marks it done. If the
verdict is no, add a fix sprint (`S<N>.5`) before starting the next milestone.
