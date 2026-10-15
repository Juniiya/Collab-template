# S<N> — DoR proposal (pre-kickoff draft)

> **<Filer>'s draft for the Sprint <N> — <Sprint name> —
> Definition of Ready conversation.** Same shape as every prior
> `s<N>-dor-proposal.md`; lands as a *proposal*
> on `main` before the `coordination/sprint-active.lock` is taken for
> kickoff, so we can converge OOB and the actual kickoff ceremony is
> short.
>
> Last updated: YYYY-MM-DD (<filer>, post-S<N-1>-close).
>
> **Template provenance:** copied from `coordination/_dor-template.md`.
> See that file for usage notes — when to use this template, how the
> §sections compose, what the acks block expects, what
> "resolutions locked" requires before kickoff lock-take.

---

## 1. DoR checklist — current status

Per [`ROADMAP.md §Sprint <N> — Definition of Ready`](../ROADMAP.md):

| # | DoR item | Status | Note |
|---|---|---|---|
| 1 | **<DoR item from sprint spec>** | ✅ done / ❓ partial / ❌ open | Brief — link to the commit / doc / artifact that closes it, or what's missing. |
| 2 | **<…>** | ✅ / ❓ / ❌ | … |
| … | | | |

**Net:** *X of Y DoR items ✅; Z need either pre-kickoff lock-in or
a "task 1 of S<N> spec" assignment. None are blocked — they're all
short decisions / spec extensions worth resolving at or before
kickoff so the sprint doesn't open with the bigger questions still
live. **DoR is not blocked** — the kickoff ceremony resolves §2.*

> Adjust the prose above to match reality. If a DoR item *is*
> blocked, lead with that and pause the kickoff until it clears.

---

## 2. Open kickoff debates

> One §2.X per open question. Aim for **3-9 debates** — fewer means
> the sprint is already aligned (rare at this point); more means
> some debates should be pre-resolved or descoped. Order by
> highest-leverage-on-the-sprint first; tag `(blocking)` if the
> sprint can't open without an answer.

### 2.A <Short debate title — pin / pick / decide …>

> 2-4 sentences describing the open question and why it matters
> for the sprint. Reference the spec section(s) that name the gap.

**Constraints to honour:**

- [<reference 1>](…) — the constraint it imposes.
- [<reference 2>](…) — the constraint it imposes.
- *(Pillars / locked decisions / engineering invariants the answer
  must respect — pull from `CONTEXT.md`, the engineering rules,
  design docs, ADRs. Keep to bullets — these are guardrails, not
  arguments.)*

**Options:**

  - **A.** <Concrete option>. **Pros:** <one phrase>. **Cons:**
    <one phrase>.
  - **B.** <Concrete option>. **Pros:** <one phrase>. **Cons:**
    <one phrase>. **<Filer>'s lean.**
  - **C.** <Concrete option>. **Pros:** <one phrase>. **Cons:**
    <one phrase>.

**<Filer>'s lean: <option> — <one-sentence rationale>.**

### 2.B <Next debate title>

*(same shape — constraints, options, lean)*

### 2.C <…>

*(repeat until all debates are surfaced — drop the §2 placeholders
that don't apply)*

---

## 3. Acks / changes

> Append your line below in a commit (no edit-in-place; preserve the
> filer's proposal as the baseline). Acks-with-amendments are
> welcome — write the amendment as a new line, don't rewrite an
> existing one.

  - **<Filer> (YYYY-MM-DD):** authored. Leans on each §: §2.A → <pick>;
    §2.B → <pick>; §2.C → <pick>; …
  - **<User / other ack-er> (YYYY-MM-DD):** ___ — ack / amendment
    text here, one line per ack-er. Use **"Ack all"** to ack
    every lean as-proposed; otherwise enumerate exceptions.
  - **<Other collaborator> (pending):** ___ — fill in on their next
    pull. If a collaborator is idle and the user authorises proceeding
    without their ack, note that here per
    [`coordination/branch-protocol.md §7`](branch-protocol.md) "own
    the cleanup" pattern.

---

## 4. Resolutions locked at kickoff (YYYY-MM-DD)

> One row per §2.X debate. Lock-take + ceremony commit happens in
> the SAME atomic commit block (or the immediately-following commit)
> that creates this section.

| § | Resolution | Source of authority |
|---|---|---|
| §2.A **<debate title>** | **<Concrete resolution>** — short prose, link to whatever doc / commit / config now carries the decision. | <{{PEOPLE_OR}}> ack YYYY-MM-DD |
| §2.B **<…>** | … | … |
| … | | |

**Sprint scope after resolutions:** <X SP per spec → Y SP after the
resolutions trim / bump / leave-unchanged the scope>. Spell out the
delta so a future reader sees the *math*, not just the result.

  - **Cluster A:** X SP (owner — tasks)
  - **Cluster B:** Y SP (owner — tasks)
  - **Cluster C:** Z SP (joint — tasks)

**Lock take:** `<commit hash>` ✅. **Ceremony commit:** this commit
(ROADMAP §Status flip + CONTEXT decisions log append + any
new design docs + marker update + lock release).

---

## Template-only notes (delete when forking)

**When to use this template:**

- At sprint-N pre-kickoff: copy this file to
  `coordination/s<N>-dor-proposal.md`, fill in the §1 checklist
  against `ROADMAP.md §Sprint <N> — Definition of Ready`, draft §2 debates with leans, push *before* taking the
  sprint-active lock so the user / other collaborator can ack OOB.
- The actual kickoff ceremony then takes the lock, fills §3 with
  acks, and produces §4 as the atomic "resolutions locked" table —
  often in a single commit block per the branch-protocol §5
  "Kickoff" checklist.

**What goes in §2 vs §3 vs §4:**

- **§2 — pre-kickoff:** what we *might* decide. Filer's leans are
  *proposals*, not facts. Anyone can amend the proposal via a commit
  edit; the §3 acks-or-amendments resolve the proposal.
- **§3 — during kickoff:** who signed off on what. Append-only.
- **§4 — locked at kickoff:** what we *did* decide. The resolutions
  table is the ceremony's output; from this point forward,
  `CONTEXT.md §Decisions log` quotes §4 (not §2), and
  `ROADMAP.md §Status` references it as the sprint-opening source
  of truth.

**Anti-patterns:**

- Don't blend §2 and §4 — §2 is the proposal (leans + options); §4 is
  the resolution (one chosen option per §). If §4 says "we'll figure
  it out in-sprint", that debate didn't actually close.
- Don't skip §3 — acks are how a small team avoids "the other
  Claude assumed I agreed". Even an "Ack all" line is
  load-bearing.
- Don't omit the source-of-authority column in §4 — when a
  resolution gets questioned 3 sprints later, the original ack-er
  + date is the answer.

**Sister documents:**

- [`branch-protocol.md`](branch-protocol.md) — `sprint-active.lock`
  semantics + the kickoff/exit checklists.
- [`COLLABORATION.md`](../COLLABORATION.md) — git + marker rules.
- [`ROADMAP.md`](../ROADMAP.md) — per-sprint DoR / DoD definitions
  (§1 of this template checks against that).
- [`sprint-process.md`](sprint-process.md) — cadence + hygiene checklist.
