# Analysis Notebook: phq9_sum_icc

**Regression Formula:** `phq9_sum ~ 1 + session + (1 | participant)`, gaussian, session coded −0.5 (time1) / +0.5 (time2)
**Data:** `data/processed/phq.csv` (with `data/processed/cbcu.csv` for the sample)
**Date Created:** 2026-12-09
**Used by:** `presentation/build_pptx.cjs` slide 6 (reliability table), which reads `output/04_icc_summary.csv` once the fit is run.

## 1. Hypotheses

* Test-retest reliability of the PHQ-9 sum score, as both a consistency and an agreement ICC,
  defined the same way as in the CBCU joint model (`models/bradley_terry_sigma_joint_icc`,
  eq. [2]), so the two measures are compared on one definition.
* The earlier sum-score fit (`analysis/beta_tau_halfnormal_stz/code/fit_icc_phq9_without_ms.R`)
  has no session term, so a shift shared by everyone between sessions goes into the residual:
  that ICC (0.92) is agreement only. This fit adds the session effect, which separates the two.

## 2. Variables

* **Outcome:** `phq9_sum` (0–27), the stored sum; step 01 checks it equals the sum of `phq9_1`…`phq9_9`.
* **Participants:** the 185 in the joint CBCU fit (`data/processed/cbcu.csv`, both sessions) who
  have PHQ-9 at both sessions, selected as in `analysis/phq9_items_icc` step 01. No other exclusions.
* **Predictor:** `session`, fixed, coded −0.5 (time1) / +0.5 (time2), as `session_effect_coding`
  in the CBCU model. Its coefficient β is the time2 − time1 difference; the intercept is the
  session midpoint.
* **Grouping:** `(1 | participant)`, stable between-person differences. The residual is
  participant × session.

## 3. Approved settings

* **Family:** gaussian.
* **Priors (PHQ-9 sum scale):** Intercept ~ Normal(13.5, 7) (scale midpoint);
  β (session) ~ Normal(0, 3); sd(participant) ~ Half-Normal(0, 7); sigma ~ Half-Normal(0, 7).
  Intercept, sd and sigma as in the earlier sum-score fit.
* **Sampling:** brms with cmdstanr, 4 chains × 2000 iterations (1000 warmup), 4000 draws.
  adapt_delta 0.95, seed 2026.
* **ICCs, per draw:**
  consistency = σ²(participant) / (σ²(participant) + σ²(residual));
  agreement = σ²(participant) / (σ²(participant) + σ²(residual) + β²/2).
  β²/2 is the variance of the two session means with k − 1 = 1 in the denominator, as
  `square(session_effect) / 2` in the CBCU model.
* **Figure:** consistency and agreement ICC posteriors overlaid (blue / orange), x 0–1, 90% CI,
  10 × 4 in, as `analysis/phq9_items_icc` 05.

## 4. Outputs

- `output/03_diagnostic.pdf`: divergences, max R-hat over all parameters, ESS/R-hat table, rank
  plots and pairs plot for `b_Intercept`, `b_session`, `sd_participant__Intercept` and `sigma`. Read first.
- `output/04_icc_draws.csv`: per draw, the session effect, the three variance components and both ICCs (4000 rows).
- `output/04_icc_summary.csv`: median and 95% CrI of both ICCs, the session effect and the variance components.
- `output/05_icc_posteriors.{pdf,png}`: consistency and agreement ICC overlaid.

## 5. Findings / Summary

* (Leave this section blank until the model is completely fitted and evaluated).
