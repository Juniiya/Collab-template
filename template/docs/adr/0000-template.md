<!--
================================================================================
ADR TEMPLATE — How to use this file
================================================================================

This file is BOTH a meta-ADR (proposal to standardise the shape) AND
the canonical template. To start a new ADR:

  1. cp {{ADR_DIR}}/0000-template.md \
        {{ADR_DIR}}/NNNN-short-kebab-name.md
  2. Open the new file and:
     a. Delete this `<!-- ... -->` comment block at the top.
     b. Replace `NNNN` in the title with the next free 4-digit number
        (`ls {{ADR_DIR}}/ | tail -n 1` → next).
     c. Replace `<imperative title>` with a short noun phrase that
        names what the ADR decides (e.g. "Fixed-point math for the
        resolver", "Transactional outbox: schema + publisher").
     d. Fill in Status / Deciders / Supersedes / Superseded by.
     e. Work through the sections top-to-bottom. Omit `## Empirical
        evidence` and `## Test vectors` if not applicable; keep
        everything else.
     f. Tick the §Acknowledgements pattern (your name, brief stance).
        The other collaborators append theirs on read; that's the ack ceremony.
  3. `git add` + commit with `adr: NNNN <subject>` as the title.

When to write an ADR — three triggers:

  - **Architectural lock**: a choice that's expensive to reverse and
    affects how multiple sprints / packages are built (e.g. a
    numeric representation, an outbox pattern).
  - **Tool / wire-protocol pin**: a version matrix or wiring shape
    future maintainers need to find via grep (e.g. a framework +
    transport pairing).
  - **Reversed earlier decision**: when a previous decision is being
    overturned — link both with Supersedes / Superseded by.

When NOT to write an ADR — three anti-patterns:

  - **Naming / style preference**: belongs in ENGINEERING.md §2 or a
    style guide (ENGINEERING.md or similar), not an ADR. ADRs are for choices with downstream
    architectural cost.
  - **Sprint-task decision**: belongs in the sprint task's commit
    message + the sprint plan in ROADMAP.md. ADRs outlive sprints.
  - **Pure-policy rule with no architectural footprint**: belongs in
    the engineering / release docs. Reserve ADRs for choices that the
    *code* embodies.

If in doubt: open the decision as a commit-message rationale first.
If it surfaces twice in conversation or PR review, that's the signal
it deserves an ADR.

This template is THE template — don't fork it per-context. Add a
new top-level section here (via PR) if a recurring pattern justifies
it; don't grow per-ADR sections in isolation.

================================================================================
TEMPLATE STARTS BELOW THIS LINE — copy from here when starting a new ADR.
================================================================================
-->

# ADR-NNNN — <imperative title>

> **Status:** Proposed | Accepted — YYYY-MM-DD. *(For a draft awaiting ack,
> use "Proposed"; flip to "Accepted" when every collaborator has appended
> to §Acknowledgements.)*
> **Deciders:** <name(s) of the person/people who made the call>.
> **Supersedes:** — *(or `ADR-XXXX <name>` if this replaces an earlier decision)*
> **Superseded by:** — *(set later when this gets replaced)*

## Context

*Why this decision needs to be made now. The forces in play: locked
constraints from earlier ADRs / `CONTEXT.md`, the problem this ADR
solves, the cost of NOT deciding. 1-3 paragraphs.*

*Cite related docs by file path with a §ref where useful — anchors
should match the actual heading text so links don't rot.*

## Decision

*The single sentence (then unpack). What's being chosen, in
unambiguous terms.*

*Then: the shape of the choice. Tables for version matrices, code
blocks for canonical examples, named constants for thresholds. The
reader should be able to implement from this section alone.*

### Sub-decision: <if there's a load-bearing sub-pattern, give it a
named subsection like this — e.g. "polling publisher" vs
"LISTEN/NOTIFY">

## Consequences

### What we gain

- *Concrete benefits — what this decision unlocks. One bullet per
  benefit. Tie each to a property the project must hold (per the
  engineering principles).*

### What we accept

- *Trade-offs. The cost of this choice — verbosity, perf, mental
  overhead, what later sprint absorbs the cost. Honest, not
  defensive.*

### Banned patterns *(optional — keep this subsection only if the
ADR creates a "do not write this code" rule the boundary lint or
code review enforces)*

- *Anti-patterns this ADR rules out — `domain` may not import X, the
  resolver may not call Y, etc. Link to the lint rule or PR-review
  guidance that enforces.*

## Alternatives considered

### Rejected: <alternative 1>

*One paragraph or a small bullet list. Why it was considered, why
it was rejected. Be specific about the trade-off that lost it —
"slower at our scale" beats "didn't feel right."*

### Rejected: <alternative 2>

*Same shape.*

### Provisionally rejected: <alternative 3 — kept in the holster>

*For alternatives that aren't chosen now but might be the answer
later (e.g. a cheaper representation kept as the escape hatch if
the chosen one becomes the bottleneck). Name the trigger that would
re-open the conversation.*

## Empirical evidence

*Omit this section if no spike preceded the decision.*

*Link to the spike repo (`/tmp/{{PROJECT_SLUG}}-spike-<topic>/` — throwaway)
and the journal (`coordination/spikes/<topic>.md`). Reproduce the
key numbers / test vectors here so the ADR is self-contained when
the spike repo is gone.*

*Tables of measurements: `<workload> | <cold> | <warm> | <notes>`.*

## Test vectors / golden behaviour

*Omit this section if not applicable.*

*One or two concrete `(input, seed) → expected output` examples
that any future implementation can verify against. Commit the JSON
fixtures alongside this ADR or in the relevant test
dir; link them here by path. The point: a fresh implementation
months from now can prove conformance without re-deriving the
intent.*

## References

### Repo

- *Other docs this ADR ties to: `CONTEXT.md §X`, design / engineering
  docs, sister ADRs (`ADR-XXXX`). One bullet per real link.*

### External

- *Specs, library docs, blog posts, RFCs. Real URLs only — a
  reference no one can click is no reference.*

## Change history

| Date | Change |
|---|---|
| YYYY-MM-DD | Initial decision. Recorded by <name>. |
| YYYY-MM-DD | *(amendments; never edit prior rows — append only)* |

## Acknowledgements

*Append-only — see `coordination/branch-protocol.md §8` for the
pattern. Every collaborator adds their line; that flips Status from
Proposed to Accepted.*

- **<name> (YYYY-MM-DD):** *drafted | acked* — *one-line stance.
  If acking: any sections you specifically agreed/disagreed with.
  If drafting: flag the load-bearing items you want the other dev's
  eyes on.*

<!--
================================================================================
END OF TEMPLATE
================================================================================

Adopting this template is itself the project's first decision: the first two
collaborators append an ack line to their first ADR's §Acknowledgements.
-->
