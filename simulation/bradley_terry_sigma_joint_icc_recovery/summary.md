# Recovery Notebook: joint two-session sigma model with ICCs as parameters

**Generative model:** `models/bradley_terry_sigma_joint_icc/bradley_terry_sigma_joint_icc.R`
**Fitted model:** `models/bradley_terry_sigma_joint_icc/bradley_terry_sigma_joint_icc.stan`
**Names and equations:** `models/bradley_terry_sigma_joint_icc/model_parameters_summary.md`
**This study's values:** `simulation_parameters.md` (this folder)
**Job-folder:** `simulation/bradley_terry_sigma_joint_icc_recovery/`
**Date Created:** 2026-11-26

## Change log

* 2026-12-02 — New step `23_plot_auc_vs_log_sigma.R`: one choice AUC per subject per session (three option-level pairs per trial, A/B/None: true softmax probability vs chosen 0/1; Mann-Whitney AUC), scattered against true log σ, by session, one panel per run → `output/PNG/23_auc_vs_log_sigma.png`, `artifacts/23_auc_by_subject_session.csv`. Uses true utilities only; no refit.
* 2026-12-02 — Step 23: x-axis is true σ on the natural scale (was log σ) and the fitted line is loess (was OLS), because AUC saturates near 1 at high σ. Pearson r now uses σ on the natural scale. Renamed to `23_plot_auc_vs_sigma.R` → `output/PNG/23_auc_vs_sigma.png`.
* 2026-11-29 — Recovery notes split population recovery into free scalars, `u_location` (items 1–16), and derived agreement ICCs. Per-session quantities and `u_session_effect` are left out of the recovery tables and the new figures (`21` free and derived panels; `22` subject-level sigma and utilities).
* 2026-11-29 — Redesign: all runs excellent ICC = 0.90; runs vary N = 200 / 400 / 600. Recovery figures are per-run. Recovery markdown includes a chain-diagnostics table. Sampler 4×500+500; fit all three runs.
* 2026-11-29 — Recovery figures: `13` population sigma; `14`–`15` ICCs; `16` each `u_location`; `17` individual u true vs recovered; `18` clinical true vs recovered. Compile/docx renumbered `19`–`20`. Linked in run-markdown Recovery section.
* 2026-11-29 — `output/` keeps `run_<n>.md` and `PNG/` only. Tables, recovery PDF, Word report, run PDFs, and overnight logs go to `artifacts/`.
* 2026-11-29 — Run-report helpers moved from `output/func/` to `code/func/`. `main.R` and `_launch_overnight.R` source `code/func/run_report.R`.
* 2026-11-29 — Overnight finished: `run_2` (good) + `run_3` (excellent) fitted (4×500+500), recovery extracted, figures 13–16 written, recovery sections in `output/run_2.md` / `run_3.md`. Convergence: 0 divergences both runs; max R̂ ≈ 1.01–1.02; run_2 ≈ 1.4 h, run_3 ≈ 1.0 h wall. Sampler shortened for the morning window; clinical draws thinned 4×. `run_1` (acceptable) not fitted.
* 2026-11-28 (overnight) — Fitting good + excellent only (`fit_run_names = run_2, run_3`); sampler 4×500 warmup + 500 sampling after timing (~12 iter/min) and a clinical-summary NA crash on the first finished fit. Clinical summarise now uses `na.rm`; Stan draws saved before clinical; clinical draws thinned 4×. Step 09 clarified as true-values lookup (Stan data is step 04). Run markdown gains a Recovery section (population → individual → clinical). Launcher: `code/_launch_overnight.R`.
* 2026-11-28 — Fit no longer asks Stan for `sigma_session`, `u_sym_session` or `u_tau_session` (not in the .stan). Step 10 derives them from the population draws, same formulas as step 05. Recovery from before this change is stale — re-run from step 10.
* 2026-11-28 — Discriminability: `disc_max_q1` / `median` / `q3` / `q4` = plogis(u_max − ref); Q4 = 2nd-highest item (not the max). Consistency figure keeps a separate contrast legend (patchwork no longer swallows it). Dropped fixed `discriminability_gap`.
* 2026-11-28 — Consistency read-outs: added `choice_prediction_max` (mean P(max)).
* 2026-11-28 — Re-ran steps 04–08: `simulated_data` had drifted from `true_subject_session` (choices scored under the wrong utilities), which made `choice_prediction` look uncorrelated with σ (mean≈1/3). After regenerate, mean choice prediction ≈0.87 and r(σ, cp)≈0.59.
* 2026-11-28 — Clinical figures: consistency overlays Session 1/2 by colour; item grid is 15×4 (utility | pairwise | overall | offer choice rate) S1 vs S2; separate person-level burden (None probability, above-tau count). Added `u_sym_offer_choice_rate` to `compute_clinical_readouts()`.
* 2026-11-28 — Dropped absolute-utility vs clinical-probability scatters (misleading: clinical read-outs are within-person relative).
* 2026-11-28 — Clinical utility figures are per item (4×4). Run markdown: section "Clinical readouts association with true values"; portable `<details>` for Obsidian Reading view + GitHub.
* 2026-11-28 — After clinical compute: steps 07–08 plot true clinical read-outs (consistency vs sigma; utilities vs true u), session panels. Later recovery steps renumbered 09–18.
* 2026-11-28 — Step 02: session scatters split — sigma/tau as before; item utilities are now 16 small Session-1-vs-Session-2 panels (15 items + tau) in a 4×4 figure (`02_parameters_utilities_sessions_*`).
* 2026-11-28 — Fixed session effects smaller so sessions stay close: `sigma_session_effect_logscale` 0.20→0.05, `u_session_effect_spread` 0.3→0.05 (ICC never controlled the fixed shift). Utility table columns: Value, Value scaled, Value scaled session 1/2. Makes generated parameters, plots and recovery stale — re-run from step 01.
* 2026-11-28 — Dropped step 03: `output/func/run_report.R` is sourced in setup; `refresh_all_run_markdown()` runs in `main.R` after step 02; `compile_run_pdfs()` stays last.
* 2026-11-28 — Run markdown is name/value only (true population parameters for that run) with hyperlinked contents and figure links; no “what it is” tables. Step 03 refreshes `output/run_<n>.md`; PDFs compile at the end of `main.R` via `output/func/run_report.R`.
* 2026-11-28 — Run reports are markdown first: step 03 writes `output/run_<n>.md` (definitions + PNG links) via `output/func/run_report.R`. PDFs (`output/run_<n>.pdf`) compile only as the last line of `main.R`. Re-source 03 after new PNGs; re-source `output/func/run_report.R` + `compile_run_pdfs()` to refresh PDFs.
* 2026-11-28 — Step 03 PDF structure: title page → contents → population then individual parameter-definition tables (from `model_parameters_summary.md`, via `helpers_parameters_pdf.R`) → figures. Portrait A4; session scatters stacked in the figure RDS so landscape is not needed. Re-source 03 after adding plots.
* 2026-11-28 — Step 03 rebuilds one aggregated PDF per run (`03_run_*.pdf`) from every `artifacts/<run>/figure_*.rds` (auto-discovered). Re-source 03 after adding plots; no hand-maintained figure list.
* 2026-11-28 — True consistency ICCs aligned across sigma, items and tau: run 1 acceptable 0.60, run 2 good 0.75, run 3 excellent 0.90 (was crossed). Makes generated parameters, plots and any recovery from the old draws stale — re-run from step 01.
* 2026-11-28 — Output layout: separate PNGs go in `output/PNG/`; `output/` holds aggregated PDFs and tables. Step 02 saves PNGs + figure RDS; step 03 compiles per-run PDFs. Pipeline renumbered 01–16.
* 2026-11-28 — Step 02 also writes session-1 vs session-2 scatters (`02_parameters_sessions_<run>`): σ, τ, and pooled item utilities; identity + OLS + Pearson r (Shahar-Lab scatter craft). Density figure unchanged.
* 2026-11-28 — Stan titles aligned with the `.R` (`parameters`, `sigma`/`utilities` for the current subject in the current session, `individual z-scores`, `choose: softmax…`). GQ trimmed further: dropped full `u_session`/`u_subject` matrices (only σ and τ session/subject kept); `u_tau_subject_per_session` taken in R from `u_subject_per_session`.
* 2026-11-28 — Pipeline head renamed: `01_generate_parameters.R` (population, z's, and subject×session σ/u) then `02_plot_parameters.R`; execute block subtitled "Generating parameters". Later steps renumbered 03–06 (data, reporting, clinical, true-values table).
* 2026-11-28 — Clinical read-outs moved out of the `.stan` generated quantities into R (`compute_clinical_readouts()` / `compute_clinical_readouts_draws()` in the model `.R`). Step 05 still builds true clinical values; step 07 computes the same quantities from each posterior draw of `u_subject_per_session` and summarises them into `summary_individual.rds`. Likelihood, priors, ICCs and cheap GQ summaries (agreement ICCs, session/subject locations, tau indexes) are unchanged. Makes sampling lighter; recovery variable names are unchanged.
* 2026-11-28 — Model pair and pipeline rewritten for readability; the math, priors, true values and sampler are unchanged. Names now follow `model_parameters_summary.md` (parameter first, then role, then scale: e.g. `sigma_location_logscale`, `sigma_icc_consistency`, `u_error_z`). Indexing is subject × session (`[i, j]`) instead of "units". New reporting quantities: `sigma_session`, `sigma_subject`, `u_tau_session`, `u_tau_subject`, `u_subject_per_session_sd`, `choice_prediction`, `choice_prediction_symptoms`. The model `.R` holds `generate_subject_session()` (one subject in one session); step 02 loops over subjects and sessions. No lapply or map. Pipeline renumbered 01–15 (step 04 computes the true clinical read-outs). The findings in section 6 come from the 2026-11-26 code and need a new run of `main.R`.

## 1. Design (set in `main.R`)

The model fits both sessions at once. i = subject, j = session, k = utility (1–15 items, 16 = None = τ).

```
sigma_subject_per_session[i, j] = exp(
                                      sigma_location_logscale                                                        # fixed: intercept
                                    + sigma_session_effect_logscale * session_effect_coding[j]                       # fixed: session
                                    + sigma_scale_logscale * sqrt(sigma_icc_consistency)     * sigma_subject_z[i]    # random: subject
                                    + sigma_scale_logscale * sqrt(1 - sigma_icc_consistency) * sigma_error_z[i, j] ) # random: subject × session
u_subject_per_session[i, j, k]  = sigma_subject_per_session[i, j] * (
                                      u_location[k]                                                                  # fixed: intercept
                                    + u_session_effect[k] * session_effect_coding[j]                                 # fixed: session
                                    + u_scale * sum_to_zero_rescale
                                      * (u_subject_per_session_z[k] - mean(u_subject_per_session_z)) )               # random: both, centred
choice: softmax over u[A], u[B], u[None]
```

`u_subject_per_session_z` is the ICC-weighted combination of `u_subject_z` and `u_error_z`; it is centred over the 16 utilities and rescaled to SD 1 by `sum_to_zero_rescale` = √(16/15). `u_scale = 1` (fixed), so σ alone carries the spread of the utilities.

* **ICCs:** consistency ICCs are parameters (`sigma_icc_consistency`; `u_sym_icc_consistency`, shared by the 15 items, Hypothesis 1 eq. [1]; `u_tau_icc_consistency`). Agreement ICCs (McGraw & Wong ICC(A,1)) are derived: `sigma_icc_agreement = sigma_icc_consistency * sigma_scale_logscale^2 / (sigma_scale_logscale^2 + sigma_session_effect_logscale^2 / 2)`; `u_sym_icc_agreement = u_sym_icc_consistency / (1 + mean(u_session_effect[1:15]^2) / 2)` (Hypothesis 1, eq. [2]); `u_tau_icc_agreement` likewise with utility 16.
* **n_subjects:** 200 / 400 / 600 across runs · **n_sessions:** 2 · **n_trials:** 105 per subject per session
* **σ (log scale):** `sigma_location_logscale` = 1.65, `sigma_scale_logscale` = 0.45, `sigma_session_effect_logscale` = 0.05
* **Utilities (before multiplying by σ):** item locations ~ Normal(0, 0.7) centred; None at −0.25; session effects ~ Normal(0, 0.05) centred
* **True consistency ICCs:** excellent 0.90 for sigma, items and tau in every run; runs differ only by N
* **Fitted priors:** see `model_parameters_summary.md` (unchanged)
* **Sampler:** Stan via cmdstanr, 4 chains, 500 warmup, 500 sampling, `init = 0.5`; fit all three runs
* **Recovery criteria:** reported, no pass/fail thresholds: posterior median vs true value and 95% coverage; individual-level Pearson r, bias, OLS slope, median posterior SD

## 2. Generating parameters and data

* `01_generate_parameters.R` → per run `true_population.rds`, `true_z.rds`, and `true_subject_session.rds` (σ and utilities per subject and session).
* `02_plot_parameters.R` → `output/PNG/02_parameters_*.png` and `02_parameters_sessions_*.png`; figure RDS in `artifacts/<run>/`.
* After step 02, `refresh_all_run_markdown()` → `output/run_<n>.md` (helpers in `code/func/`). `compile_run_pdfs()` at end of `main.R` → `output/run_<n>.pdf`.
* `04_generate_data.R` → `simulated_data.rds`, `stan_data.rds` (refreshes `true_subject_session.rds`); prints None / higher-item choice shares.
* `05_compute_true_reporting_quantities.R` → `true_reporting.rds`.
* `06_compute_true_clinical_readouts.R` → `true_clinical.rds` via `compute_clinical_readouts()`.
* `07_plot_clinical_consistency.R` → consistency read-outs vs true σ (Session 1 / Session 2 overlaid).
* `08_plot_clinical_utilities.R` → item grid (utility | pairwise | overall | offer choice rate) and person-level burden, all Session 1 vs Session 2.

## 3. Recover parameters

* `09_build_true_values_table.R` → `true_values.rds` (one row per quantity, named as Stan names it).
* `10_fit_model.R`: one joint fit per run. Draws the Stan parameters, agreement ICCs and individual quantities. `sigma_session`, `u_sym_session` and `u_tau_session` are derived here from the population draws (same formulas as step 05; they are not in the `.stan`). Clinical read-outs are computed from each draw of `u_subject_per_session`. Saves `draws_population.rds`, `summary_individual.rds`, `diagnostics.rds`. The fit object is not saved.
* `11_extract_recovery.R` → `artifacts/recovery.rds` (true value, posterior median, 95% interval, coverage).

## 4. Plot true versus recovered parameters

* Separate PNGs live in `output/PNG/`. Tables, the recovery PDF and the Word report live in `artifacts/`.
* `artifacts/12_convergence.csv` — divergences, tree depth, E-BFMI, R-hat, ESS per run (read first).
* `13`–`16` recovery figure PNGs in `output/PNG/`; `artifacts/15_icc_recovery.csv`, `artifacts/16_individual_recovery.csv`, `artifacts/16_consistency_measures.csv`.
* `artifacts/17_recovery_figures.pdf` (Figures 1–4), `artifacts/18_recovery_report.docx`.

## 5. Consistency measures

σ's split from the spread of the profile rests on the model's assumption (`u_scale` = 1), because the choices only see the product u = σ × (utility before σ). `u_subject_per_session_sd`, `choice_prediction` and `choice_prediction_symptoms` are identified by the data directly but mix inconsistency with a flat symptom profile. `16_consistency_measures.csv` shows how closely each tracks the true σ.

## 6. Findings / Summary (run of 2026-11-26, previous code version; to be replaced by the new run)

* **Sampling:** all three fits clean: 0 divergences, 0 max-treedepth hits, E-BFMI ≥ 0.74, R-hat ≤ 1.007, bulk ESS ≥ 927 (population; lowest for the σ ICC) and ≥ 3268 (individual). 4.9–6.0 h per run (12 chains run in parallel).
* **Item profile ICC (Hypothesis 1):** recovered precisely in every run. Consistency 0.80 / 0.61 / 0.42 (true 0.8 / 0.6 / 0.4); agreement (eq. [2]) 0.77 / 0.59 / 0.40 (true 0.78 / 0.58 / 0.39); 95% intervals ~±0.04, all covering.
* **ICC of τ:** recovered well: 0.64 / 0.89 / 0.49 (true 0.7 / 0.9 / 0.5), intervals ~±0.1, all covering; agreement likewise.
* **ICC of σ:** covered in all three runs, but imprecise (95% interval width 0.29–0.42) and the median is below the true value in every run: 0.43 / 0.57 / 0.84 (true 0.5 / 0.7 / 0.9). The agreement ICC of σ missed in run 2 (0.45, interval 0.26–0.62, true 0.64) because the session effect of log σ was overestimated there (0.31, interval 0.21–0.41, true 0.20).
* **Other population parameters:** location and scale of log σ, the 16 locations and the 16 session effects recovered well (r ≥ 0.94; coverage 0.88–1.0).
* **Individual:** σ per subject per session r = 0.68 / 0.76 / 0.80, OLS slope 0.46–0.65 (strong shrinkage of large σ); τ r = 0.94, item utilities r = 0.90–0.91; 95% coverage 0.95–0.97 for all.
* **Reading:** the joint model recovers the utility-level ICCs accurately, so the H1 ICC can be estimated in one step. The σ ICC is identified but weak and leans low, consistent with the ceiling on large σ (near-deterministic choosers) and with σ being separated from the profile spread only by the model's assumption. Three runs cannot tell a systematic bias from chance.

## 7. Manuscript excerpt — example 1

[Placeholder until the pipeline is run.]

## 8. Manuscript excerpt — example 2

[Placeholder until the pipeline is run.]
