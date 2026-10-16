# Spike journals

Exploratory code lives in a throwaway spike repo (e.g. `/tmp/<project>-spike-<topic>/`), never on `{{BASE}}`.
Only the **decision artefact** lands here: one journal per spike, `coordination/spikes/s<N>-<topic>.md`
(question → setup → measurements table → verdict → link to the ADR it fed). Copy the key numbers into the ADR's
"Empirical evidence" section so the ADR stays self-contained after the spike repo is gone.
