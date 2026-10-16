# {{PROJECT}} — Roadmap & Sprint Plan

> The source-of-truth **status board** for "where are we" and "what's next". Sprints are scoped by deliverable,
> not fixed time — debug at sprint end, test at milestone end.

## Status

<!-- Append-style: newest line at the top, never rewrite prior lines. Keep this block ≤ 20 lines — move older
     lines to the sprint's own section at each sprint exit. -->
- YYYY-MM-DD — Sprint 1 — <name> — **current**.

## Milestones

| Milestone | Sprints | Test gate (single success metric) |
|---|---|---|
| M1 — <name> | S1–S<n> | <metric> |

## Sprint 1 — <name> *(current)*

**Goal:** <one sentence>

**Definition of Ready**
- [ ] <decision / input the sprint needs before it opens>

**Tasks**
- [ ] 1. <task> — <owner>

**Definition of Done**
- [ ] All tasks merged to `{{BASE}}`, CI green.
- [ ] Decisions appended to `CONTEXT.md`.
- [ ] Exit ceremony + compaction + hygiene checklist run (`coordination/sprint-process.md`).

## How we use this file

- **One sprint at a time, in order.** Tick the boxes as you go.
- **End each sprint with a debug / review; end each milestone with a test** against its success metric.
- **Update the Status block** when a sprint starts or finishes — append-style (see `COLLABORATION.md`).
- **Sprint transitions take the lock** — `COLLABORATION.md §6` (`session.sh lock take …`).
- **Estimates are predictions, not commitments.** The milestone test gates are the real go/no-go.
