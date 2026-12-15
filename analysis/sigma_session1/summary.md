# Analysis Notebook: sigma_session1

**Model:** `models/bradley_terry_sigma_single_session/bradley_terry_sigma_single_session.stan` (names and equations: `model_parameters_summary.md` in the same folder), fit to `data/processed/cbcu.csv`, session `time1` only.
**Twin:** `analysis/sigma_session2/` (same code; `session_name <- "time2"` in `main.R`).
**Date Created:** 2026-12-13

## 1. Why

Estimate each participant's sigma and 16 utilities from one session alone. The old joint fit
(`analysis/sigma_joint_icc`) links a participant's two sessions through the ICC terms, which inflates
any session-1 vs session-2 matching; here nothing links the sessions. The utilities are written
**without sigma** (`u_std`), and sigma enters only inside the softmax, as an inverse temperature
(researcher's decision, 2026-12-13), so downstream jobs never divide by sigma.

**`u_std_subject[i, ]` = the joint fit's `u_subject_per_session[i, j, ] / sigma_subject_per_session[i, j]`**
for this session, so the two fits' utility profiles are directly comparable. It is the same quantity
(the utility before sigma, in this session), not the same estimate: the joint fit pulls a participant's
two sessions towards each other and this fit does not, so the values will differ.

## 2. Model

i = participant, k = utility (1-15 symptoms, 16 = None). Same as the joint model without the second
session: no session index, no session effects, no ICCs, no error z-scores.

```
sigma_subject[i]     = exp(sigma_location_logscale + sigma_scale_logscale * sigma_subject_z[i])
u_std_subject[i, k]  = u_location[k] + u_scale * sum_to_zero_rescale * (u_subject_z[i, k] - mean(u_subject_z[i, ]))
P(choice[t])         = softmax( sigma_subject[i] * u_std_subject[i, offer_A[t]],
                                sigma_subject[i] * u_std_subject[i, offer_B[t]],
                                sigma_subject[i] * u_std_subject[i, none_index] )
u_subject[i, k]      = sigma_subject[i] * u_std_subject[i, k]          (generated quantities)
```

`u_scale` = 1 (fixed), `sum_to_zero_rescale` = sqrt(16/15).

## 3. Priors

**Unchanged from the joint model** (`bradley_terry_sigma_joint_icc`), for the parameters this model keeps.

| Parameter | Prior |
|---|---|
| `sigma_location_logscale` | Normal(1.6, 0.75) |
| `sigma_scale_logscale` | Half-Normal(0, 1) |
| `u_location` (16, sum-to-zero) | Normal(0, 1) per utility |
| `sigma_subject_z`, `u_subject_z` | Normal(0, 1) |

## 4. Sampling and data

* **Sampling:** cmdstanr, 4 chains, 2000 warmup, 2000 sampling, `init = 0.5`, no seed (all as in
  `sigma_joint_icc/code/02_fit_model.R`). Fit object not saved. Individual draws thinned evenly to 1000.
* **Data:** session `time1`, the 185 participants of `analysis/sigma_joint_icc/artifacts/subject_lookup.csv`
  (read only; same order and subject numbers; step 01 stops if they differ), 105 trials each, 19,425
  trials. Choice: left = A, right = B, skip = None. No exclusions beyond `data/processed/`.

## 5. Steps

| Step | Script | Writes |
|---|---|---|
| 01 | `01_prep_data.R` | `artifacts/stan_data.rds`, `subject_lookup.csv`, `item_lookup.csv` (copies of the joint fit's) |
| 02 | `02_fit_model.R` | `artifacts/draws_population.rds` (sigma scalars, u_location), `summary_individual.rds`, `draws_individual.rds` (`sigma_subject`, `u_std_subject`, `u_subject`; 1000 draws), `diagnostics.rds` |
| 03 | `03_diagnose_fit.R` | `output/03_convergence.csv`, `output/03_diagnostic.pdf` (as sigma_joint_icc step 03, plus min tail ESS over the individual quantities) |
| 04 | `04_write_parameters.R` | `artifacts/participant_parameters.csv`: 185 rows, `prolific_id`, `time`, `sigma`, `u_std_1`..`u_std_15`, `tau_std` (posterior medians) |
| 05 | `05_check_against_joint.R` | `output/05_population_vs_joint.csv` (medians: this fit, joint at the session midpoint, joint at this session), `output/05_distance_from_location.csv` (per participant: `n_none`, `all_none`, `sigma`, `u_std_sym_distance` = mean distance of the 15 u_std medians from u_location, `tau_std` next to `u_tau_location`). ASSUMED[step added]: makes the checks below reproducible |
| 06 | `06_plot_sigma_population.R` | `output/06_sigma_population.{pdf,png}`: posteriors of `sigma_location_logscale` (draws' range +20% each end) and `sigma_scale_logscale` (from 0), slab + median + 90% CI, as sigma_joint_icc 05 without the session-effect panel |

| 07 | `07_plot_population_and_individual_u.R` | `output/07_population_and_individual_u.{pdf,png}`: one row per utility, individual u_std medians as dots under the u_location posterior (slab, median, 90% CI), x symmetric about 0, rows by median u_location; as sigma_two_sessions_icc 10 for one session |

2026-12-15: added step 06 (researcher's request: sigma population posteriors only).
2026-12-15: added step 07, the utility figure (researcher's request; population + individual chosen over 16 posterior panels).
2026-12-15: step 07 redrawn (researcher's request): u_location as a half-eye and the individual dots above
the line only, no mirror. Adds `output/07_population_and_individual_u_both_sessions.{pdf,png}`: time1 left,
time2 right, read from both folders' artifacts (`session_artifacts_dirs` in `main.R`), rows by time1's median
u_location and one shared x axis (ASSUMED). Needs both fits; written identically by either folder.

## 6. Results of the run

(filled in after the run)

## 7. Open questions

* None.

## 8. Findings / Summary

* (Leave this section blank until the model is completely fitted and evaluated).
