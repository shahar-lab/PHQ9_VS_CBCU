# Analysis Notebook: tau_vs_phq9_sum

**Model:** none fitted here. Plots the posterior medians of the joint two-session sigma fit
(`analysis/sigma_joint_icc/`).
**Date Created:** 2026-12-07

## 1. Hypotheses

* Does the CBCU None utility (tau) track the PHQ-9 sum score? A high tau means None is preferred
  over symptoms (less burden), so agreement shows as a **negative** correlation. Pearson r describes
  association; it is not a test of equivalence.
* Companion to `analysis/sigma_joint_icc/output/15_icc_difference_phq9`, which compares the two
  measures' symptom-profile test-retest ICCs.

## 2. Variables

* **Input:** `analysis/sigma_joint_icc/artifacts/participant_parameters.csv`: posterior medians of
  sigma and tau per participant per session, with the PHQ-9 sum joined by (prolific_id, time).
  185 participants × 2 sessions. No further filtering; rows missing tau, sigma or PHQ-9 sum are dropped
  (step 01 prints the counts).
* **Exception to the folder rules (researcher's decision, 2026-12-07):** this job reads
  `sigma_joint_icc/artifacts/` directly, as `sigma_joint_icc_explorative_plots` does.
  `sigma_joint_icc/` is read only and never written. When that fit is rerun, rerun this job.
* **x:** PHQ-9 sum score, full range 0–27.
* **y, panel A:** tau / sigma, the None utility before sigma (median tau / median sigma), on the
  same scale as the item utilities. The same quantity as panel A of
  `sigma_joint_icc_explorative_plots/output/07`.
* **y, panel B:** tau after sigma, the raw None utility on the choice logit scale (it includes
  choice consistency).

## 3. Outputs

- `output/02_tau_vs_phq9_sum.{pdf,png}`: two square panels, one dot per participant-session,
  time1 `#4477AA` / time2 `#EE6677`, an OLS line (no band) and Pearson r per session. 120 × 68 mm,
  Arial, vector PDF + 600 dpi PNG.
- 2026-12-07: PNG export raised from 300 to 600 dpi (researcher's request, for the presentation
  slide). The PDF and the figure content are unchanged.

## 4. Findings / Summary

* (Leave this section blank until the code has been run and the figure read.)
