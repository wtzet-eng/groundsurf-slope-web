# GroundSurf Slope Stability — Selborne cutting

Visual tutorial for S0.5.6. Ten minutes, silent, full application viewport. Yellow circles indicate interactions. This video is an educational example based on a published real field experiment, not a reconstruction of its measured pore-pressure history or a site-specific stability assessment.

## Chapters

- 00:00 — Infinite slope: method and input parameters
- 01:32 — Pore-pressure response and sensitivity
- 02:24 — Open the Selborne teaching section
- 03:08 — Fellenius, Bishop and Morgenstern–Price; dry and wet scenarios; trial geometry and slice resolution
- 05:06 — Search candidate failure surfaces
- 06:09 — Optimise a non-circular surface
- 06:46 — Sensitivity, distributions and Latin hypercube sampling
- 08:14 — Alternative geological interpretations
- 09:45 — Review and export

## Source and model inputs

Bromhead, E. N., Cooper, M. R. and Petley, D. J., 1992. Instrumentation Systems for Selborne Cutting Stability Experiment. Transportation Research Record 1343, pp. 79–86. https://onlinepubs.trb.org/Onlinepubs/trr/1992/1343/1343-012.pdf

Cooper, M. R., Bromhead, E. N., Petley, D. J. and Grant, D. I., 1998. The Selborne cutting stability experiment. Géotechnique 48(1). https://wrap.warwick.ac.uk/id/eprint/15598/

Published facts: 9 m cutting, 1 vertical : 2 horizontal, approximately 1.5 m of soliflucted clay over 6 m of weathered Gault Clay, unweathered Gault Clay below; controlled pore-pressure recharge induced failure. The reported effective peak strength ranges are used as the basis for the following chosen values.

| Material | c′ (kPa) | φ′ (°) | γ (kN/m³) |
|---|---:|---:|---:|
| Soliflucted clay | 5 | 20 | 19 |
| Upper weathered Gault | 10 | 23 | 19 |
| Lower weathered Gault | 15 | 23.5 | 19 |
| Unweathered Gault | 22.5 | 24.5 | 19 |

Unit weights are assumed. The teaching section uses a local 40 m horizontal frame, 7 m toe elevation and 16 m crest elevation. Horizontal contacts are idealised, with an assumed equal split of the weathered clay thickness. The water-line scenario is assumed 1.5 m below terrain, not the measured underdrained/recharged hydraulic field. The infinite slope assumes a 1.5 m vertical slip depth and varied prescribed pressure. Neither model represents progressive failure, stress history, measured slip geometry or time-dependent recharge. No model result establishes safety.

## Results shown

- Infinite slope: factor 1.17 at 0 kPa; 0.69 at 15 kPa.
- Initial Morgenstern–Price circular trial: 2.263 at zero pressure; 1.677 with assumed water line.
- Finite search: 417 trials, 136 calculated, 16 flagged and 265 excluded. Lowest calculated 1.630; finer-resolution check excluded due to tensile contact forces, so this is not a qualified minimum.
- Free-surface local optimisation: calculated factor 1.642 to 1.620; no global minimum claimed.
- 80 Latin hypercube draws: 65 calculated, 15 excluded. Conditional fraction below one 0/65; unresolved all-draw bounds 0–18.75%. These are conditional model results, not actual probability of slope failure.
- Geological ensemble: 12 draws each; medians of provisional minima approximately 1.644, 1.617 and 1.626. No fully resolved pool minimum. Two alternatives shift the lower weathered layer centre down by 0.3 m and scale its thickness by 1.15 or 0.85. Hypothetical, unweighted models.

## Reproduce

Open GroundSurf Slope Stability S0.5.6. Use **Open** to load Selborne-teaching-section.json, confirm **Open section**, and then choose **Limit equilibrium**. The video intentionally uses the original application interface and displays its numerical warnings. For an actual retrospective validation of Selborne, obtain the observed geometry, spatial and time-dependent pore pressures, material and strain-softening information, then compare against observations using independently qualified methods.
