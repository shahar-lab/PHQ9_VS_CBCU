# Analysis Notebook: phq9_items_icc

**Regression Formula:** `rating ~ 1 + (1 | item) + (1 | participant:item) + (1 | occasion:item)`, gaussian
**Date Created:** 2026-12-06
**Used by:** `analysis/sigma_joint_icc/` step 15 (ICC difference, CBCU − PHQ-9), which reads `output/04_icc_draws.csv`.

## 1. Hypotheses

* Item-profile test-retest reliability of the PHQ-9 (preregistration eq. [1]–[2]): is an
  individual's symptom profile preserved from time1 to time2? This gives the PHQ-9 side of the
  comparison with the CBCU symptom-profile ICC of the joint model (`u_sym_icc_*`).
* Same specification as the earlier PHQ-9 item ICC in `analysis/beta_tau_halfnormal_stz/`
  (`code/fit_icc_phq9_items.R`), refitted here so the comparison has its own fit.

## 2. Variables

* **Data:** `data/processed/phq.csv`, items `phq9_1`…`phq9_9` (0–3). Participants: the 185 in the
  joint CBCU fit (`data/processed/cbcu.csv`, both sessions) who have PHQ-9 at both sessions.
  Step 01 prints how many CBCU participants lack a PHQ-9 at either session (expected 0).
* **Outcome (rating):** item rating centred (not scaled) within participant × session. Scaling
  to SD 1 is not used because flat profiles (all 9 ratings equal) have SD 0. Flat profiles stay in
  and are all zeros after centring.
* **Grouping terms:** item; participant × item (stable profile); occasion × item (an item shifts
  for everyone between sessions); the residual is participant × occasion × item. No participant
  intercept and no participant × occasion term: centring makes their variance exactly zero.
* **Priors:** Intercept ~ Normal(0, 1); sd(item), sd(participant:item), sd(occasion:item) and
  sigma ~ Half-Normal(0, 1).
* **Sampling:** brms with cmdstanr, 4 chains × 3000 iterations (1000 warmup), giving 8000 draws,
  the same count as the joint CBCU fit. adapt_delta 0.95, seed 2026.
* **ICCs, per draw:**
  consistency = σ²(participant:item) / (σ²(participant:item) + σ²(residual));
  agreement = σ²(participant:item) / (σ²(participant:item) + σ²(occasion:item) + σ²(residual)).
  The item variance is in neither. One variance per component is shared by all items, so each ICC
  is one number for the measure.

## 3. Outputs

- `output/03_diagnostic.pdf`: divergences, max R-hat over all parameters, ESS/R-hat table, rank
  plots and pairs plot for `b_Intercept`, the three SDs and sigma. Read first.
- `output/04_icc_draws.csv`: per draw, the four variance components and both ICCs (8000 rows).
- `output/04_icc_summary.csv`: median and 95% CrI of both ICCs and the variance components.
- `output/05_icc_posteriors.{pdf,png}`: consistency and agreement ICC overlaid, x 0–1, 90% CI.

## 4. Findings / Summary

* (Leave this section blank until the model is completely fitted and evaluated).
