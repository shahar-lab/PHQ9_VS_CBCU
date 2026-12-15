# Analysis Notebook: sigma_two_sessions_icc

**Model:** `models/bradley_terry_sigma_two_sessions_icc/bradley_terry_sigma_two_sessions_icc.stan` (names and equations: `model_parameters_summary.md` in the same folder), fit to `data/processed/cbcu.csv`, both sessions.
**Old fit it should reproduce:** `analysis/sigma_joint_icc/` (read only).
**Date Created:** 2026-12-13

## 1. Why

The old joint ICC model multiplies the utilities by sigma before the softmax, so every downstream
job has to divide by sigma again. This model writes the utilities **without sigma** (`u_std`) and
applies sigma only inside the softmax, as an inverse temperature (researcher's decision, 2026-12-13).
Likelihood and priors are otherwise exactly those of `bradley_terry_sigma_joint_icc`, so the posterior is
the same; step 04 checks that it is.

**`u_std_subject_per_session[i, j, ]` = the old fit's `u_subject_per_session[i, j, ] / sigma_subject_per_session[i, j]`.**

## 2. Model

i = participant, j = session (time1 = 1, time2 = 2; `session_effect_coding[j]` = -1/2, +1/2), k = utility (1-15 symptoms, 16 = None).

```
sigma_subject_per_session[i, j]    = exp( sigma_location_logscale
                                          + sigma_session_effect_logscale * session_effect_coding[j]
                                          + sigma_scale_logscale * sqrt(sigma_icc_consistency)     * sigma_subject_z[i]
                                          + sigma_scale_logscale * sqrt(1 - sigma_icc_consistency) * sigma_error_z[i, j] )
u_std_subject_per_session_z        =   sqrt(u_icc_consistency_per_utility)     * u_subject_z[i, ]
                                     + sqrt(1 - u_icc_consistency_per_utility) * u_error_z[i, j, ]
u_std_subject_per_session[i, j, k] =   u_location[k] + u_session_effect[k] * session_effect_coding[j]
                                     + u_scale * sum_to_zero_rescale
                                       * (u_std_subject_per_session_z[k] - mean(u_std_subject_per_session_z))
P(choice[t])                       = softmax( sigma_subject_per_session[i, j] * u_std_subject_per_session[i, j, offer_A[t]],
                                              sigma_subject_per_session[i, j] * u_std_subject_per_session[i, j, offer_B[t]],
                                              sigma_subject_per_session[i, j] * u_std_subject_per_session[i, j, none_index] )
u_subject_per_session[i, j, k]     = sigma_subject_per_session[i, j] * u_std_subject_per_session[i, j, k]   (generated quantities)
```

`u_scale` = 1 (fixed), `sum_to_zero_rescale` = sqrt(16/15). Generated quantities: the agreement ICCs
(unchanged); the session-midpoint `sigma_subject[i]`, `u_std_sym_subject[i, 1:15]`, `u_std_tau_subject[i]`;
and `u_subject_per_session`, for comparison with the old fit.

## 3. Priors

**Unchanged from the joint model** (`bradley_terry_sigma_joint_icc`).

| Parameter | Prior |
|---|---|
| `sigma_location_logscale` | Normal(1.6, 0.75) |
| `sigma_scale_logscale` | Half-Normal(0, 1) |
| `sigma_session_effect_logscale` | Normal(0, 0.5) |
| `sigma_icc_consistency`, `u_sym_icc_consistency`, `u_tau_icc_consistency` | Beta(1, 1) |
| `u_location` (16, sum-to-zero) | Normal(0, 1) per utility |
| `u_session_effect` (16, sum-to-zero) | Normal(0, 0.5) per utility |
| individual z-scores | Normal(0, 1) |

## 4. Sampling and data

* **Sampling:** cmdstanr, 4 chains, 2000 warmup, 2000 sampling, `init = 0.5`, no seed (all as in
  `sigma_joint_icc/code/02_fit_model.R`). Fit object not saved. Individual draws thinned evenly to 1000.
* **Data:** both sessions, the 185 participants of `analysis/sigma_joint_icc/artifacts/subject_lookup.csv`
  (read only; same order and subject numbers), 105 trials per session, 38,850 trials. Choice: left = A,
  right = B, skip = None. No exclusions beyond `data/processed/`.

## 5. Steps

| Step | Script | Writes |
|---|---|---|
| 01 | `01_prep_data.R` | `artifacts/stan_data.rds`, `subject_lookup.csv`, `item_lookup.csv` (copies of the old fit's) |
| 02 | `02_fit_model.R` | `artifacts/draws_population.rds` (41 population quantities), `summary_individual.rds`, `draws_individual.rds` (`sigma_subject_per_session`, `u_std_subject_per_session`, `sigma_subject`, `u_std_sym_subject`, `u_std_tau_subject`; 1000 draws), `diagnostics.rds` |
| 03 | `03_diagnose_fit.R` | `output/03_convergence.csv`, `output/03_diagnostic.pdf` (as sigma_joint_icc step 03, plus min tail ESS over the individual quantities) |
| 04 | `04_compare_old_fit.R` | `output/04_compare_old_fit.csv` (41 population quantities: median, 90% interval, MCSE, new vs old, difference in MCSE units), `output/04_compare_old_fit_individual.csv` (per session: r and max difference between this fit's u_std medians and the old fit's u / sigma, divided per draw), `output/04_verdict.txt` |
| 05 | `05_write_parameters.R` | `artifacts/participant_parameters.csv`: 370 rows (participant x session), `sigma`, `u_std_1`..`u_std_15`, `tau_std`, PHQ-9 joined as sigma_joint_icc step 07 |
| 06 | `06_plot_icc_posteriors.R` | `output/06_icc_posteriors.{pdf,png}`: as sigma_joint_icc 04 (ICC consistency vs agreement, x 0-1, 90% CI) |
| 07 | `07_plot_sigma_population.R` | `output/07_sigma_population.{pdf,png}`: as sigma_joint_icc 05 (location, scale, session effect of log sigma) |
| 08 | `08_plot_u_population.R` | `output/08_u_location.{pdf,png}`, `output/08_u_session_effect.{pdf,png}`: as sigma_joint_icc 06 |
| 09 | `09_plot_raw_vs_u.R` | `output/09_raw_vs_u.{pdf,png}`: as sigma_joint_icc 09, but y = median u_std (before sigma). ASSUMED[y before sigma] |
| 10 | `10_plot_population_and_individual_u.R` | `output/10_population_and_individual_u.{pdf,png}`: as sigma_joint_icc 10, dots = median u_std (exact, not median u / median sigma) |

2026-12-15: added steps 06-11, the model figures of `sigma_joint_icc` (its 04, 05, 06, 08, 09, 10) for this fit
(researcher's request). Plot types and x axes unchanged; item order by median u_location. The clinical
reports (joint 11-14) and the ICC-vs-PHQ-9 difference (joint 15) were not requested.
2026-12-15: removed the individual-utilities figure (joint 08 equivalent): the population-and-individual
figure shows the same dots (researcher's request). Steps 10-11 renumbered to 09-10.
2026-12-15: added `output/model_parameters_explained.pdf` (researcher's request): every free parameter, how
it is estimated (equations as in the .stan), its prior, the fixed constants, how the ICC is identified, and the
derived quantities. Written by hand from the .stan, not by a step in `main.R`, so it has no number.

## 6. Results of the run

(filled in after the run)

## 7. Open questions

* **Pass criterion for step 04.** No criterion was set for "the reparametrisation reproduces the old
  fit" (e.g. every |difference| below some number of MCSE units, r above some value). This is a
  reserved value (a threshold, like a recovery criterion), so step 04 reports the numbers only; the
  reading in section 6 is the agent's, not a verdict against a criterion.

## 8. Findings / Summary

* (Leave this section blank until the model is completely fitted and evaluated).
