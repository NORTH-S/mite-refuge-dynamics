# Shelter, enrichment and seasonal forcing in a mite colony

Code and data for DESE71019 Modelling and Simulation, 2026/27. The model considers a rearing colony of *Tetranychus urticae* and *Phytoseiulus persimilis*. The whole-leaf prey growth rate supplies a time conversion. Feeding, mortality and forcing scenarios are illustrative.

## Run the notebook

Open **RefugeStudy.nb** in Mathematica 15.0.1 or compatible, start a fresh kernel and choose Evaluation → Evaluate Notebook. All Wolfram routines are embedded. Section 9 includes an optional seasonal sweep and section 10 contains the access control.

## Reproduce the figures and data

Run the following commands from this directory.

1. `wolframscript -file run-study.wls` generates trajectories, the matched mortality ensemble, the density envelopes and the precision check. The prey columns record cutoffs of 0, 2, 5 and 10. The predator column starts at zero.
2. `wolframscript -file near-boundary.wls` compares the late windows near Hopf onset.
3. `wolframscript -file run-extensions.wls` runs 200 seeded joint perturbations per policy, the adaptive seasonal exponent validation and the annual invasion calculation.
4. `node seasonal.mjs report` generates the fixed-step RK4 return samples and diagnostics under annual and shorter forcing. Each run starts at the same state and rising phase. Exponents are per prey growth time.
5. `python figures.py`, `python season-figures.py` and `python system-figure.py` render the report plots using NumPy and Matplotlib. `wolframscript -file export-control.wls` renders the interactive control using the Wolfram front end.
6. After editing model definitions, use `wolframscript -file make-notebook.wls` followed by `wolframscript -file verify-notebook.wls`.

The Blackboard report is maintained separately from the code repository.

Run `node design-sweeps.mjs` and then `python design-plots.py` for the forced phase trajectories, bidirectional sweep, extended settling check and annual predator-floor map.

