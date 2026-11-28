# Recovery Notebook: joint two-session sigma model with ICCs as parameters

**Generative model:** `models/bradley_terry_sigma_joint_icc/bradley_terry_sigma_joint_icc.R`
**Fitted model:** `models/bradley_terry_sigma_joint_icc/bradley_terry_sigma_joint_icc.stan`
**Names and equations:** `models/bradley_terry_sigma_joint_icc/model_parameters_summary.md`
**This study's values:** `simulation_parameters.md` (this folder)
**Job-folder:** `simulation/bradley_terry_sigma_joint_icc_recovery/`
**Date Created:** 2026-11-26

## Change log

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
* **n_subjects:** 185 · **n_sessions:** 2 · **n_trials:** 105 per subject per session (every pair once, random order and sides)
* **σ (log scale):** `sigma_location_logscale` = 1.65, `sigma_scale_logscale` = 0.45, `sigma_session_effect_logscale` = 0.20
* **Utilities (before multiplying by σ):** item locations drawn from Normal(0, `u_sym_location_spread` = 0.7) and centred, None location fixed at `u_tau_location` = −0.25, all 16 sum to zero (25–28% None choices; real data 27.5%); session effects drawn from Normal(0, `u_session_effect_spread` = 0.3) for all 16 and centred
* **True consistency ICCs, three runs (crossed):** run 1: σ 0.5, items 0.8, τ 0.7 · run 2: σ 0.7, items 0.6, τ 0.9 · run 3: σ 0.9, items 0.4, τ 0.5 (`artifacts/run_<n>/`)
* **Fitted priors:** see `model_parameters_summary.md` (unchanged)
* **Sampler:** Stan via cmdstanr, 4 chains, 3000 warmup, 2000 sampling, `init = 0.5`
* **Recovery criteria:** reported, no pass/fail thresholds: posterior median vs true value and 95% coverage; individual-level Pearson r, bias, OLS slope, median posterior SD

## 2. Generating parameters and data

* `01_generate_parameters.R` → per run `true_population.rds`, `true_z.rds`, and `true_subject_session.rds` (σ and utilities per subject and session).
* `02_plot_parameters.R` → `output/02_parameters_<run>.{pdf,png}`: true σ and τ per session with their population densities.
* `03_generate_data.R` → calls `generate_subject_session()` per subject per session → `simulated_data.rds`, `stan_data.rds` (and refreshes `true_subject_session.rds`); prints the share of None choices and of symptom choices for the higher item.
* `04_compute_true_reporting_quantities.R` → `true_reporting.rds`: the cheap generated quantities of the `.stan`, from the true values.
* `05_compute_true_clinical_readouts.R` → `true_clinical.rds`: clinical read-outs from the true utilities via `compute_clinical_readouts()`.
* `06_build_true_values_table.R` → `true_values.rds`: one row per checked quantity, named as in Stan / the clinical R helpers.

## 3. Recovering parameters

* `07_fit_model.R`: one joint fit per run; saves `draws_population.rds`, `summary_individual.rds` (Stan individual quantities plus clinical read-outs computed in R from `u_subject_per_session` draws), `diagnostics.rds` (the fit object is not saved).
* `08_extract_recovery.R` → `artifacts/recovery.rds`: true vs recovered for every quantity, one join on the variable name.

## 4. Outputs

* `09_convergence.csv` — divergences, tree depth, E-BFMI, R-hat, ESS per run (read first).
* `10_population_location` (Fig. 1), `11_icc_posteriors` (Fig. 2), `12_icc_recovery` (Fig. 3 + `.csv`), `13_individual_recovery` (Fig. 4 + `.csv`), `13_consistency_measures.csv` (Pearson r of the true σ with each consistency measure, true and recovered).
* `14_recovery_figures.pdf` (Figures 1–4), `15_recovery_report.docx`.

## 5. Consistency measures

σ's split from the spread of the profile rests on the model's assumption (`u_scale` = 1), because the choices only see the product u = σ × (utility before σ). `u_subject_per_session_sd`, `choice_prediction` and `choice_prediction_symptoms` are identified by the data directly but mix inconsistency with a flat symptom profile. `13_consistency_measures.csv` shows how closely each tracks the true σ.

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
