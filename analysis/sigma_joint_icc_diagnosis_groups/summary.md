# Analysis Notebook: CBCU parameters by depression diagnosis

**Model:** none fitted here. Group differences are computed from the per-participant posterior draws of the joint
two-session fit `analysis/sigma_joint_icc` (model `models/bradley_terry_sigma_joint_icc`).
**Date Created:** 2026-12-09

## 1. Question

Do participants who report a depression diagnosis differ from those who do not on three CBCU parameters, and is
the difference the same in both sessions?

## 2. Data and groups

* **Groups:** `depression_diagnosis` from `data/processed/demographics.csv`: **Yes** (n = 44) vs **No** (n = 137).
  The question covers a current or past diagnosis. The 4 participants who answered "Prefer not to say" are left out.
  All 185 participants have both sessions.
* **Estimates:** `analysis/sigma_joint_icc/artifacts/draws_individual.rds`, 1000 thinned posterior draws per
  participant and session. **Exception to the folder rules (researcher's decision, 2026-12-09):** this job reads
  `sigma_joint_icc/artifacts/` directly, read only, as the clinical-report job does. Rerun this job whenever that
  fit is rerun.

## 3. Parameters

Computed per draw for each participant and session, with the same definitions as the clinical reports. The
utilities are already multiplied by sigma, and utility 16 is "None" (tau).

* **Global burden:** `−tau / sigma`. Higher means "None" is chosen less often: more burden.
* **Choice consistency:** `sigma`. Higher means more consistent choices.
* **Noticeable symptom count:** the number of the 15 items with `(u_k − tau) / sigma > 0` (`burden_threshold`),
  i.e. above "None". Range 0–15.

## 4. Group difference

For each draw: the mean over the Yes group minus the mean over the No group. This gives a posterior of the
difference per parameter and session (time1 and time2 separately), summarised by its median, a 90% equal-tailed
interval (`ci_width`) and pd (the probability of direction).

**Caveat:** the fit has no diagnosis term, so every participant was pulled toward one shared population mean.
Differences estimated this way are likely **smaller** than the true ones. A clear difference here is therefore
conservative; a small one does not show that there is none.

## 5. Steps and outputs

1. `01_prep_groups.R`: diagnosis per participant, matched to the fit's subject index → `artifacts/df_groups.rds`.
2. `02_compute_group_draws.R`: per draw, each participant's parameters, the group means and the difference →
   `artifacts/df_group_draws.rds`. Checks that the subject mapping matches the fit's saved medians.
3. `03_summarise_differences.R` → `output/03_group_differences.csv`: group means, difference, 90% interval, pd.
4. `04_plot_differences.R` → `output/04_diagnosis_differences.{pdf,png}`: the difference posteriors (lab effect
   posterior plot), rows = parameters, columns = sessions, x range symmetric about 0 and shared within a row.

## 6. Findings / Summary

* (Left blank until the researcher has run `main.R` and read the outputs.)
