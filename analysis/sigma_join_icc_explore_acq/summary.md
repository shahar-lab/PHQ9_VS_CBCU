# Analysis: sigma_join_icc_explore_acq

**Formula:** `phq_item ~ B_phq9 + (1 + B_phq9 | prolific_id)`, fitted 4 times (cumulative and gaussian, time1 and time2)
**Data:** `analysis/sigma_joint_icc/artifacts/participant_parameters.csv` and `item_lookup.csv` (posterior medians per participant-session, with PHQ-9 joined)
**Created:** 2026-12-03

## 1. Question

Acquiescence (ACQ) bias in the PHQ-9. Do people rate PHQ-9 items higher than their CBCU symptom
burden predicts? Analysis 1 regresses each item-level PHQ-9 answer on the threshold-anchored
CBCU burden of the same question, with participant-varying intercept and slope.

**Exceptions to the lab rules (researcher's decisions, 2026-12-03):**
- Four fits in one job-folder, not one per folder.
- The job reads `analysis/sigma_joint_icc/artifacts/` directly. That folder is read only and never
  written. When it is refit, rerun this job.

**Workspace checks (2026-12-03):**
- `u_1..u_15` and `tau` are on the same scale: logit utilities of the choice rule, already
  multiplied by sigma. So `u - tau` needs no rescaling. The 16 utilities sum to zero. They are
  **not** mean 0 / SD 1, as the task text assumed.
- There are two sessions (time1, time2) and 185 participants. The model has sigma; it has no beta and no rho.

## 2. Variables

- **Burden of CBCU item k:** `B[i,k] = (u_k - tau) / sigma`. This is before sigma (researcher's
  choice), so choice consistency is removed. `B = 0` means the item is as bothersome as "None".
- **Predictor `B_phq9`:** for PHQ-9 question j, the `max` of B over its CBCU items, not the mean:
  2a/2b → 2, 3a/3b → 3, 5a/5b → 5, 6a/6b → 6, 8a/8b → 8, 9a/9b → 9. Questions 1, 4 and 7 have a single item.
- **Outcome:** the PHQ-9 answer to question j, 0–3. It is an ordered factor in the cumulative fits.
- **Grouping:** `prolific_id`, with a varying intercept and a varying slope on `B_phq9`, correlated.
- **Dual-endorsement flag:** per participant-session, the number of opposing pairs (sleep 3a/3b,
  appetite 5a/5b, psychomotor 8a/8b) where both items have `B > 0` (`burden_threshold`).
  Reported as counts only. It is not in the model.
- Participant-sessions without PHQ-9 are dropped.

## 3. Approved settings

- **Family:** `cumulative("logit")` is the primary model. `gaussian()` is the sensitivity check on the 0–3 answer.
- **Priors:** brms defaults (researcher's decision). That is a flat prior on `b`,
  student_t(3, 0, 2.5) on the intercepts/cutpoints and SDs, and lkj(1) on the correlation. The
  exact priors used are written to `output/02_priors_used.csv`.
- **Sampling:** 4 chains, 4000 iterations, 2000 warmup, 4 cores, cmdstanr. No seed.
- **Reporting:** posterior median, 90% HDI (`ggdist::median_hdci`), pd, and Bayes R².
  - Bayes R² for the gaussian fits comes from `bayes_R2()`.
  - Bayes R² for the cumulative fits is latent-scale, `var(eta) / (var(eta) + pi^2/3)`. This is an
    agent assumption, because `bayes_R2` is not defined for ordinal families.
- **ACQ index:** the participant's random intercept (posterior median), in
  `artifacts/04_participant_acq_index.csv`. This is an agent assumption, because the spec did not
  define the index.
- **Figures:** diagnostics only (rank, trace, pairs). No session-stability analysis yet.

## 4. Outputs

- `output/01_dual_endorsement_counts.csv`: participant-sessions by number of dual-endorsed pairs (0–3), per session.
- `output/02_priors_used.csv`: `prior_summary()` of each fit.
- `output/03_convergence.csv`, `output/03_diagnostics_<fit>.pdf`: median, ESS bulk/tail, R-hat
  (with the R-hat < 1.01 check), and divergences, for the population parameters of each fit. The
  PDFs also hold rank, trace and pairs plots. Read these first.
- `output/04_posterior_summary.csv`: median, 90% HDI and pd for `b_`, `sd_`, `cor_`, `sigma`, plus Bayes R², per fit.

- 2026-12-03 — Session stability added (researcher's request). It uses the ordinal fits only, for
  the participant intercept (ACQ index) and the participant slope. Both are posterior-median
  deviations from separate time1 and time2 fits.
  - `05_compute_acq_stability.R` → `output/05_acq_stability.csv`: time1 vs time2 Pearson r and
    Spearman rho, each with a bootstrap 90% interval (2000 resamples of participants, no seed).
  - `06_plot_acq_stability.R` → `output/06_acq_stability.{pdf,png}`: a two-panel test–retest
    scatter. A is the intercept and B is the slope. The axes share one scale, with a dashed
    identity line, an OLS line and Pearson r. 10 × 5.5 in.

## 5. Findings

[Left empty until the researcher has run the pipeline and read the diagnostics.]
