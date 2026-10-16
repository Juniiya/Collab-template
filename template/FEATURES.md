# {{PROJECT}} — Feature requests

> **The speculative feature backlog.** Ideas for net-new user-facing features the project *might* build — but
> isn't yet planning. Lives between blank brainstorm and committed sprint work (`ROADMAP.md`).

## How this file works

- **What goes here:** net-new features the product doesn't have yet — channels, mechanics, systems, surfaces —
  that we want to discuss / refine / pre-design before they earn a sprint slot.
- **What doesn't go here:**
  - **Follow-ups / bugs / flakes / tooling** → [GitHub Issues with the `followup`
    label](https://github.com/{{REPO}}/issues?q=label%3Afollowup). Those are "fix this thing the code already
    has"; this file is "consider adding a thing the code doesn't have".
  - **Planned work** → a [`ROADMAP.md`](ROADMAP.md) sprint slot.
  - **Architectural commitments** → an ADR {{ADR_PREP}} {{ADR_LOC}}.
  - **Locked design decisions** → [`CONTEXT.md`](CONTEXT.md).
- **Graduation path:** when an entry becomes scheduled work, link it from a `ROADMAP.md` sprint (and an ADR if
  architectural), then flip it to **`accepted`** so it stays as historical rationale. Entries we rule out get
  **`rejected`** with a one-line reason — kept so future-us doesn't relitigate.
- **Ordering:** entries below the divider, newest at the top. The template lives at the bottom.
- **Stub entries:** an idea worth capturing but not yet worth fleshing out lands as `status: stub` — title +
  pitch + status + an optional 1–2 sentence note. Promote to `draft` and fill the template when the design
  crystallises or a sprint pencils it in.
- **Three planning hints on every `draft`-or-beyond entry** — `Milestone hint`, `Effort`, `Success metric` —
  so a sprint planner can skim the file and size entries at a glance. Stubs may omit them.
- **Not loaded by default** in session context. Read it when reasoning about a specific feature, filing a new
  entry, or planning a sprint that might pick one up.

## Status legend

| Status | Meaning |
|---|---|
| **`stub`** | Placeholder — title + pitch + 1–2 sentence context. Promote to `draft` when fleshed out. |
| **`draft`** | Drafted against the template — Why + user-facing description + Gherkin scenarios at minimum. Discussion welcome. |
| **`considering`** | Talked about; the shape is reasonable but not accepted yet. Open questions remain. |
| **`accepted`** | Signed off by the collaborators. Will appear in a future ROADMAP slot; entry stays as historical rationale. |
| **`rejected`** | Deliberately not building this. Reason in the entry body. |
| **`shipped`** | Built and merged. Cross-link to the sprint / commits; kept as historical context. |

---

<!-- New entries go here, newest first. -->

---

## Template

Copy the skeleton below ABOVE this `## Template` section. Drop sections you don't need; expand others as the
design crystallises. Status starts at `draft`.

````markdown
## <feature name>

> One-line elevator pitch.

**Status:** `draft`
**Filed:** YYYY-MM-DD by <name>
**Areas:** <modules / contexts this touches, or `(pure UI)`>
**Milestone hint:** M1 / M2 / … / `?` — best guess. **Not a commitment**; `ROADMAP.md` is the only
authoritative schedule. Stubs may omit.
**Effort:** XS (hours) / S (a pair-day) / M (a sprint task) / L (a sprint cluster) / XL (a full sprint or more).
Order of magnitude only. Stubs may omit.
**Success metric:** one sentence describing what "shipped well" looks like — concrete enough that a test debrief
can answer it yes or no. Stubs may omit.

### Why

2–4 sentences: the gap or opportunity, and why it fits the project's locked decisions.

### User-facing description

3–6 sentences. How a user would describe it in plain language — the 5-minute explanation, in the project's
own vocabulary.

### User stories

```gherkin
Feature: <short feature name>

Background:
  Given <shared setup, if any>

Scenario: <happy path — the canonical use>
  Given <state>
  When <action>
  Then <observable outcome>

Scenario: <alternate / edge / negative flow>
  Given <state>
  When <action>
  Then <outcome>
```

Aim for 3–7 scenarios, at least one negative / edge case.

### Open questions

- [ ] Concrete questions we still need answered. Tag `(blocking)` if the feature can't ship without it.

### Out of scope (deliberately)

- What this feature explicitly does NOT cover, with a one-line rationale.

### Dependencies

- **Infra / new primitives:** what doesn't exist yet that this needs.
- **Other entries:** link via `[[name]]` (here or in `INFRASTRUCTURE.md`) so future-us sees the cluster.

### Notes

Free-form: links to ADRs, design docs, chat threads.
````

---

## See also

- [`ROADMAP.md`](ROADMAP.md) — planned sprint work (accepted features graduate here).
- [`CONTEXT.md`](CONTEXT.md) — locked decisions (features must respect these).
- [`INFRASTRUCTURE.md`](INFRASTRUCTURE.md) — the operator-facing twin of this file.
- [GitHub Issues `followup`](https://github.com/{{REPO}}/issues?q=label%3Afollowup) — the fix-this-existing-thing
  backlog.
