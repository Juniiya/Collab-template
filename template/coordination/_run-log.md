# Autonomous-run log — <name> YYYY-MM-DD

> Stage-gate notification surface for an autonomous Claude run while <name> is away. **Append-only**; each
> entry is a short tag the others can scan on pull to see where the run stands without reading the git log.
> Copy to `coordination/run-log-<name>-<date>.md` when a run starts. Format:
>
> ```
> ## [YYYY-MM-DD HH:MM] <TAG> — <one-line summary>
>
> <optional 2–3 lines: what landed (commit hashes), checks, what's next>
> ```
>
> Tags: `RUN-START` · `GATE <X>` (a phase landed green) · `PHASE <X> START` · `<GATE>-AMEND` (a fix to an
> earlier gate) · `BLOCKED` · `RUN-END`.
>
> Run scope (per <name> YYYY-MM-DD): <ordered list of what the run will do>.
> All decisions queued for <name>'s ack on return.

---

## [YYYY-MM-DD HH:MM] RUN-START — kicked off autonomous run

Scope frozen above. Session intent set first (`session.sh note "autonomous run: …"`) so everyone sees it.
Append entries in the same commit as the gate's work (no separate log-only commits).
