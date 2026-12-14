# GroundSurf Slope Stability S0.5.6 — geological model ensembles

Research preview. Baseline S0.5.5. Existing numerical solvers and sampling algorithms are unchanged. The new study is accessible from Uncertainty → Geological model ensemble.

## Method

Compare the baseline geological section with two explicit alternatives of one internal layer (requires both upper and lower contacts). At each original station, let t and b denote the upper and lower contact elevations, h=(t+b)/2 and d=t−b. For a specified centre shift Δz and positive thickness multiplier k, compute t_new=h+Δz+k*d/2 and b_new=h+Δz−k*d/2. All other contact elevations, material parameters, terrain, excavation and reference water line remain unchanged. Consequently adjacent-layer thicknesses change as well. A layer that is already pinched out locally remains pinched out there. New contact crossings, out-of-bounds elevations and vanished layers fail the existing Geo.check validation, with no clipping or silent repairs. Geometry alternatives are hypothetical, unweighted, and never written back to the original model.

For each interpretation, reconstruct the same declared candidate family (compact/full, circular/geological/both) using S0.5.5 geometry eligibility screening on that model; this can lead to different eligible surfaces. Circular candidates retain the same terrain-based trial settings, geological paths track the changed layer, and an applicable custom path stays fixed. Reuse the same input distributions, sampling design, seed, and optional Gaussian-copula assumptions per interpretation; verify identical numerical draws across interpretations. Run the existing selected solver directly for each eligible trial. Store the complete per-model section, candidate pool, screened exclusions, outcome matrix, lowest calculated factors, selection counts and complete-pool status. The combined budget is 12,000 solver calls. Cancellation discards partial runs. There is no probability distribution over the geological alternatives. Results are not pooled.

Flagged or excluded mechanical trials remain unresolved. The lowest calculated candidate can be higher than the unknown minimum of its pool when competitors are unresolved. Threshold crossing bounds are conditional on each finite eligible pool and assumed inputs, not confidence intervals or site probabilities. Candidate families are not exhaustive or adaptively refined. Geometry-screened exclusions are stored separately and do not enter each eligible pool's threshold bounds.

## Illustrative paired experiment

Morgenstern–Price half-sine, 32 nominal divisions, 24 LHS draws per interpretation, seed 42, clay seam starting trial, compact circular and geological pool. Material/water distributions: clay cohesion triangular [0,6] kPa; clay friction truncated lognormal [12,24] degrees; reference water-line elevation shift truncated normal [−1,1] m. Baseline-centred distribution parameters as in S0.5.4. Every model has 36 eligible candidate geometries and five geometry-screened exclusions, 864 solver evaluations each, 2,592 in total.

| Model | Centre shift m | Thickness m | Remaining layer area m² | p05 | Median | p95 |
|---|---:|---:|---:|---:|---:|---:|
| Baseline | 0 | 0.6 | 24 | 0.668112 | 0.771466 | 0.866018 |
| Alternative 1 | +0.5 | 0.9 | 36 | 0.616917 | 0.719520 | 0.821264 |
| Alternative 2 | −0.5 | 0.3 | 12 | 0.728562 | 0.832348 | 0.919807 |

All 24 draws in each model select a clay-seam path as their lowest calculated trial, and each draw has at least one calculated F<1. No draw has every competitor resolved. The statistics above are for provisional lowest calculated factors, not complete-pool minima. Both elevation and thickness vary together, so the example does not identify their individual causal effects. No actual site inference.

The browser export and screenshot use a separate 8-draw IID example with the default parameter settings and circular starting trial (864 total solver evaluations). The baseline selected circular and clay-seam paths four times each; each alternative selected a clay-seam path eight times. All draws had unresolved competitors. These UI results are distinct from the 24-draw numerical example.

## Verification actually performed

- Exact replay of the S055 baseline ensemble using the same parameters and sampling design.
- Independent NumPy verification of each transformed contact midpoint, thickness, identical sample matrix, unchanged terrain/reference water, calculated-factor quantiles and complete/known-below counts.
- Original model JSON unchanged; excessive shift, zero and negative thickness rejected; combined calculation budget and cancellation tested.
- Chromium UI: study runs, plots and table render, JSON download includes all three model interpretations, stale export disabled on edits; no page errors.
- 160 existing solver comparisons: maximum factor difference zero. Previous 431-surface MP search retains minimum 0.7400704449427544 and 277 calculated / 65 flagged / 89 excluded. Shared water edit, dragging, resetting and theme regression passed.

## Limitations and next steps

No geological probabilities, independently varied multiple layers, local pinch-out generation, spatial random fields, geological evidence conditioning, Studio import, Hydro coupling, adaptive per-sample optimisation or reopening exported geological ensemble studies. Firefox and external scientific benchmarks remain outstanding. Not engineering-qualified. The diagrams show baseline water within each interpretation, not the sampled water lines. No publication or changes to the workstation. The new model is a deterministic layer transformation, not a geostatistical simulation.

## Reproduction

Offline HTML, no runtime dependencies. The development archive contains the unchanged S055 baseline, build script, geological ensemble module, Python/Playwright tests and outputs. From its root run `python slope-geology-dev/build.py`, `python slope-geology-dev/test.py`, `python slope-geology-dev/regression.py` and `python slope-geology-dev/search-regression.py`. Test dependencies: Python, NumPy, Playwright and Chromium at `/usr/bin/chromium`. The JSON examples contain the complete trial outcomes.
