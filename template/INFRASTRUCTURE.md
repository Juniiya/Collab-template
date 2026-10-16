# {{PROJECT}} — Infrastructure requests

> **The speculative infrastructure backlog.** Ideas for deployment topology, container architecture, service
> boundaries and operational stacks the project *might* build — but isn't yet planning. The infra twin of
> [`FEATURES.md`](FEATURES.md): speculation matures here, then graduates to a locked commitment (an ADR {{ADR_PREP}}
> {{ADR_LOC}}, optionally summarised in the architecture doc) when a sprint pencils it in.

## How this file works

- **What goes here:** net-new deployment / container / service-topology / observability surface the project
  doesn't have yet.
- **What doesn't:** bugs and tooling gaps → GitHub Issues (`followup`); user-facing features → `FEATURES.md`;
  committed architecture → an ADR.
- **Graduation:** cross-link from a `ROADMAP.md` sprint slot AND open an ADR (every load-bearing infra decision
  needs its dated rationale), then flip the entry to `accepted`.
- Same ordering, stub rule, planning hints and status legend as [`FEATURES.md`](FEATURES.md#status-legend).
- **Not loaded by default** in session context.

## Stack tiers

Every entry names the **stack tier(s)** it touches. Define your project's tiers here (e.g. `app`, `accounts`,
`admin`, `marketing`, `dev`). Use `proposed: <Name>` for a genuinely new tier and `cross-cutting: <Concern>` for
entries that span tiers.

| # | Tier | One-liner |
|---|---|---|
| 1 | <tier> | <what runs there> |

---

<!-- New entries go here, newest first. -->

---

## Template

````markdown
## <infra entry name>

> One-line elevator pitch.

**Status:** `draft`
**Filed:** YYYY-MM-DD by <name>
**Stack tiers:** <from the §Stack tiers table>
**Milestone hint:** M1 / M2 / … / `?` — not a commitment. Stubs may omit.
**Effort:** XS / S / M / L / XL. Stubs may omit.
**Success metric:** one sentence in operator terms — answerable yes/no after cutover. Stubs may omit.

### Why

2–4 sentences: the gap, and why it fits the project's operational posture.

### Architectural description

3–6 sentences — the 5-minute walkthrough an operator would give.

### Operational scenarios

```gherkin
Feature: <short infra scenario name>

Scenario: <happy path — the canonical operational case>
  Given <infra state>
  When <action / event>
  Then <observable outcome>

Scenario: <failure / migration flow>
  Given <state>
  When <action>
  Then <outcome>
```

### Open questions

- [ ] … Tag `(blocking)` if the entry can't graduate without it.

### Out of scope (deliberately)

- …

### Dependencies

- Third-party services, other entries here or in `FEATURES.md` via `[[name]]`, sprint refs.

### Notes

Free-form.
````
