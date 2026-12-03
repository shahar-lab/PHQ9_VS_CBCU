# sigma_joint_icc_explorative_plots

Exploratory plots of the joint two-session sigma fit (`analysis/sigma_joint_icc/`): how well each
participant's estimated utilities predict their own choices, against their estimated sigma.

**Date Created:** 2026-12-02

## 1. The sample

* Trials: `data/processed/cbcu.csv`, all participants and both sessions (no further filtering).
* Estimates: `analysis/sigma_joint_icc/artifacts/participant_parameters.csv`, the posterior medians
  of sigma, `u_1`..`u_15` and `tau` (None) for each participant and session, on the logit scale of the choice rule.
* **Exception to the folder rules (researcher's decision, 2026-12-02):** this job reads
  `sigma_joint_icc/artifacts/` directly. `sigma_joint_icc/` is read only and never written.
  When that fit is rerun, rerun this job.

## 2. What is reported

* `01_compute_choice_auc.R`: one choice AUC for each participant and session. Each trial gives three
  (probability, chosen 0/1) pairs, for A (left), B (right) and None (skip). The probability is
  the softmax over the posterior-median utilities u[A], u[B] and tau, giving 315 pairs per
  participant-session. AUC is the Mann-Whitney rank form (ties = 1/2).
* `02_plot_auc_vs_sigma.R` → `output/02_auc_vs_sigma.{pdf,png}`: estimated sigma (natural scale,
  posterior median) against choice AUC. time1 is `#4477AA` and time2 is `#EE6677`, each with its own
  loess line and Pearson r. Mirrors `simulation/bradley_terry_sigma_joint_icc_recovery/` step 23
  (true utilities and true sigma).
* 2026-12-02 — Figure 02: x-axis on a log scale (ticks 0.5, 1, 2, 5, 10, 20, labelled in natural
  sigma) and round y ticks (0.75–1.00 by 0.05), at the researcher's request. Loess is fitted on the
  log-x scale. Pearson r is still computed on natural sigma.
* 2026-12-02 — Figure 02 now has two panels (researcher's request): A is the choice AUC; B is the mean
  choice prediction (mean softmax probability of the chosen option, the same definition as
  `choice_prediction` in the model `.R`). Step 01 adds `choice_prediction` to the artifact. The figure is
  publication-sized: 120 × 68 mm at 1:1 print size, Arial, text ≥ 8 pt, tags 12 pt; vector PDF + 300 dpi PNG.
* 2026-12-02 — Two more rows (researcher's request), and the pipeline split into three steps:
  `01_compute_trial_probabilities.R` → `artifacts/trial_probabilities.rds`;
  `02_compute_choice_measures.R` → `artifacts/choice_measures_by_participant_session.csv`;
  `03_plot_choice_measures_vs_sigma.R` → `output/03_choice_measures_vs_sigma.{pdf,png}` (3 × 2, 120 × 172 mm).
  The rows are: all options (as before); None vs symptom (P(None) against chose None, all trials); and A vs B on
  trials where a symptom was chosen (P(A) / (P(A) + P(B)) against chose A). Each row shows AUC and mean
  choice prediction. AUC is undefined when a participant-session has only one outcome: 58 for None vs symptom
  (never or always chose None), 19 for A vs B. These are left out of the AUC panels only. The old
  `01_compute_choice_auc.R`, `02_plot_auc_vs_sigma.R` and their outputs were removed.
* 2026-12-02 — New step `04_plot_utility_by_phq9_response.R` → `output/04_utility_by_phq9_response.{pdf,png}`
  (researcher's request). 15 panels, one per CBCU item. x is the PHQ-9 answer (0–3) to the item's parent
  question: split items (2a/2b, 3a/3b, 5a/5b, 6a/6b, 8a/8b, 9a/9b) repeat the same answer. y is the
  utility before sigma (median u / median sigma). One dot per participant-session, time1/time2 coloured.
  No tau line (researcher's decision). 170 × 215 mm. The shared session palette and publication theme
  moved to `main.R`.
* 2026-12-02 — New step `05_plot_tau_sigma_by_phq9_sum.R` → `output/05_tau_sigma_by_phq9_sum.{pdf,png}`
  (researcher's request). A is tau / sigma (before sigma, the same scale as figure 04) against the PHQ-9 sum;
  B is estimated sigma (log y axis) against the PHQ-9 sum. One dot per participant-session, time1/time2
  coloured, with an OLS line and Pearson r per session (r on natural sigma). 120 × 68 mm.
* 2026-12-02 — Regression added, and the figure above renumbered from 05 to 07 (researcher's request).
  The researcher decided to fit it in this folder rather than a job-folder of its own, an exception
  to the lab's one-fit-per-folder rule.
  - `05_fit_phq9_regression.R` → `artifacts/fit_phq9_regression.rds`, fitting
    `phq9_sum | trials(27) ~ tau_z * log_sigma_z + (1 | prolific_id)`, binomial (logit), with 370
    participant-sessions from 185 participants. `tau_z` is z-scored tau / sigma; `log_sigma_z` is z-scored log sigma.
  - Priors: Intercept normal(-1, 1.5); b normal(0, 1); sd normal(0, 1) (half-normal).
  - Sampling: brms with cmdstanr, 4 chains, 2000 iterations, 1000 warmup, seed 20261202.
  - `06_check_regression_diagnostics.R` → `output/06_regression_diagnostics.pdf` (summary table, rank
    plots, pairs) and `output/06_regression_summary.csv`.
  - `07_plot_tau_sigma_by_phq9_sum.R` → `output/07_tau_sigma_by_phq9_sum.{pdf,png}`, 170 × 75 mm. Panels A and B
    are as before. Panel C shows the posteriors of the three coefficients (slab, median, 66% and 95% intervals),
    with a dashed line at 0.
  - The old `05_plot_tau_sigma_by_phq9_sum.R` and its figure were removed.
* 2026-12-02 — Regression formula changed to `phq9_sum | trials(27) ~ tau_z + log_sigma_z + (1 | prolific_id)`,
  dropping the interaction (researcher's request). Priors and sampling are unchanged. The fit, the step 06
  diagnostics and figure 07 were regenerated; panel C now shows two coefficients.
* 2026-12-02 — New step `08_plot_n_symptoms_above_tau_by_phq9_sum.R` → `output/08_n_symptoms_above_tau_by_phq9_sum.{pdf,png}`
  (researcher's request). y is the number of the 15 item utilities (posterior medians) above tau, per
  participant-session (the same count with or without dividing by sigma); x is the PHQ-9 sum. One dot per
  participant-session (small jitter, both axes are integers), time1/time2 coloured, OLS line and Pearson r
  per session. 80 × 85 mm.
* 2026-12-03 — The clinical reports (steps 09–14, added earlier today) were moved to their own job-folder,
  `analysis/sigma_joint_icc_explorative_clinical_reports/`, at the researcher's request. Their code, artifacts and outputs
  were removed from this folder. This folder is back to steps 01–08.
* 2026-12-03 — Step 08 is now a two-panel figure (researcher's request), renamed
  `08_plot_symptoms_above_tau_vs_phq9.R` → `output/08_symptoms_above_tau_vs_phq9.{pdf,png}`, 140 × 80 mm;
  the old single-panel script and outputs were removed. A is the former figure 08 (axes zoomed with
  `coord_cartesian` so the OLS lines are not cut; r label bottom-right). B: one dot per participant-session-item,
  x = item utility below vs above tau, y = PHQ-9 answer (0–3) to the item's parent question (split items share it);
  time1/time2 side by side, jittered, with the session mean as a large outlined point.
* 2026-12-03 — Panel C added (researcher's request). It has one dot per participant-session-item:
  x = (u − tau) / sigma (utility minus the person's tau, before sigma), y = PHQ-9 answer to the
  parent question (jittered vertically), time1/time2 coloured, and a dashed line at 0 (tau).
  - The layout is now 2 × 2, 140 × 150 mm, with the bottom-right slot left empty for a later panel.
  - To stay under 80 lines the step was split: `08_prepare_symptoms_vs_phq9.R` →
    `artifacts/08_symptom_count.rds`, `08_symptom_items.rds`; `09_plot_symptoms_above_tau_vs_phq9.R` →
    `output/09_symptoms_above_tau_vs_phq9.{pdf,png}`.
  - The old `08_plot_symptoms_above_tau_vs_phq9.R` and its figure were removed.
* 2026-12-03 — Figure 09 panel D filled (researcher's request): mean choice prediction (all options, `cp_all`
  from step 02) against mean RT per participant-session (all trials, no RT cutoff, in seconds, log x axis);
  OLS line and Pearson r per session (r on natural seconds). Step 08 now also writes
  `artifacts/08_rt_prediction.rds` (reads `data/processed/cbcu.csv` and step 02's csv).
* 2026-12-03 — New step `10_plot_polar_items_by_phq9_response.R` → `output/10_polar_items_by_phq9_response.{pdf,png}`
  and `output/10_polar_patterns.csv` (researcher's request: does one PHQ-9 rating oversimplify a two-pole symptom?).
  One panel per bipolar PHQ-9 question: 3 (sleep: 3a trouble sleeping / 3b sleeping too much), 5 (appetite:
  5a poor / 5b overeating), 8 (psychomotor: 8a slowed / 8b restless). x = PHQ-9 answer (0–3); y = (u − tau) / sigma
  for item a and item b side by side, both sessions pooled, mean per answer and pole as an outlined point; dashed
  line at tau. 170 × 90 mm. The csv counts participant-sessions by answer: neither / a only / b only / both above tau.
* 2026-12-03 — Figure 10 axes swapped (researcher's request): y = PHQ-9 answer (0–3), a just below b within each
  answer; x = (u − tau) / sigma, dashed line at tau.
* 2026-12-03 — Figure 10 gets a second row (researcher's request) and the step is split in two:
  `10_prepare_polar_items.R` → `artifacts/10_polar_items.rds`, `10_polar_differences.rds`, `output/10_polar_patterns.csv`;
  `11_plot_polar_items_by_phq9_response.R` → `output/11_polar_items_by_phq9_response.{pdf,png}` (170 × 165 mm).
  Row A as before; row B is (u_a − u_b) / sigma per participant-session against the PHQ-9 answer, with the mean per
  answer and a dashed line at no difference. The old `10_plot_polar_items_by_phq9_response.R` and its figure were removed.
* 2026-12-03 — **Consistency filter on figure 11 and `10_polar_patterns.csv`** (researcher's decision): only participants
  with "High" consistency or above, i.e. time1 mean choice prediction (`cp_all`, step 02) >= 85%, the cut used by
  `sigma_joint_icc_explorative_clinical_reports`; both sessions of each kept participant are shown. Set in `main.R` as
  `consistency_cutoff = 0.85`, `consistency_session = "time1"`; 149 of 185 participants kept (matches that folder's tiers
  table). The figure caption states the rule and n. Other figures are unfiltered.
* 2026-12-03 — Figure 11 now shows only the difference row (researcher's request): (u_a − u_b) / sigma against the
  PHQ-9 answer, one panel per bipolar question, 170 × 90 mm. The per-pole row was removed. Step 10 still writes
  `10_polar_items.rds`, which feeds `10_polar_patterns.csv`.
* Caveats: the AUC is in-sample (the same choices estimated the utilities), and it uses
  point estimates, not the full posterior (only medians were saved for each subject).

## 3. Artifacts

`auc_by_participant_session.csv`: `prolific_id`, `time`, `auc`, `n_trials`, `sigma`.

## 4. Findings

[Left empty until the researcher has run the code and read the figure.]
