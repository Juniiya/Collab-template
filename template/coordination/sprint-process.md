# Sprint process — cadence, ceremonies, hygiene

> How sprints run for {{PROJECT}}. The lock rules are in [`COLLABORATION.md §6`](../COLLABORATION.md#6-the-sprint-lock);
> each sprint's Definition of Ready / Done and the status board live in `ROADMAP.md`.

## Per sprint

1. **Kickoff prep (async).** Copy [`_dor-lite.md`](_dor-lite.md) to `coordination/s<N>-dor.md`, fill the DoR
   checklist and the open questions with your lean, flush it. Others ack or amend by appending a line. Use the
   full [`_dor-template.md`](_dor-template.md) only at **milestone** kickoffs or when a sprint has more than ~4 real
   debates.
2. **Kickoff ceremony** (minutes): `session.sh lock take "S<N> — <name>" "opening S<N>"` → record the resolutions
   in the DoR file → flip `ROADMAP.md §Status` → append decisions to `CONTEXT.md` → `session.sh lock release`.
3. **Async work.** Sessions per `COLLABORATION.md §2`; flush often.
4. **Mid-sprint sync** — only when a track is blocked, behind or needs a decision.
5. **Review / debug** (sync, 30–60 min): everyone pulls, runs and walks the others through the sprint's work.
6. **Exit ceremony** (lock held): confirm every DoD box → flip `ROADMAP.md §Status` → append a one-line summary
   to the decisions log → **compact** (below) → release the lock. Whoever arrives next runs the next kickoff.
7. **Retro only when a trigger fires** (~20 min): a missed gate, a repeated conflict, a protocol violation, a
   sprint at 2× its estimate.

## Compaction (the lock holder, at every exit)

- `ROADMAP.md §Status`: keep ≤ 20 lines — move older lines into the finished sprint's own section.
- `CONTEXT.md`: keep it an index (≤ ~15 KB) — move narrative into design docs or `archive/`, leave a link.
- The decisions-log table stays complete (it's the record) — compaction never deletes a decision.

## Inter-sprint hygiene checklist

- [ ] Everything flushed to `{{BASE}}`; CI green.
- [ ] Decisions appended to `CONTEXT.md`; `ROADMAP.md §Status` flipped; compaction done.
- [ ] `session.sh status` shows no stale sessions of yours; `session.sh cleanup --remote` run on each machine.
- [ ] Open `handoff` issues either picked up or carried into the next DoR.
- [ ] Every collaborator's machine runs the sprint's work (fresh pull + install).
- [ ] Superseded design docs moved to `archive/` (not deleted).
- [ ] Deferred items written into the next sprint's DoR — never "we'll get to it".

## Milestones

- A milestone is done when its **test gate** clears, not when its sprints do: real people, a real session, one
  named success metric, verdict **yes**. Writeup committed as `playtests/<milestone>-<date>.md`; `ROADMAP.md`
  marks it done; a major decisions-log entry for anything the test changed. Verdict no → a fix sprint
  (`S<N>.5`) before the next milestone.
- **Milestone retrospective:** always, no trigger needed.
- A test date with outside participants is a **commitment**: time-zone every date, calendar-invite everyone,
  remind 24 h and 1 h before, treat no-shows as data.

## Across the project

One sprint at a time, in order. Sprints are scoped by deliverable, not calendar — durations are predictions;
raise it when they diverge sharply. A paused sprint gets a status line ("paused YYYY-MM-DD, resuming when X").
