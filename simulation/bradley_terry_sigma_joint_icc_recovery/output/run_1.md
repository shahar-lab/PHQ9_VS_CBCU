---
title: "Bradley-Terry sigma joint ICC"
subtitle: "Parameter recovery simulation"
run: "Run 1: N = 200, excellent ICC = 0.90 (sigma, items, tau)"
date: "29 November 2026"
---

# Run 1: N = 200, excellent ICC = 0.90 (sigma, items, tau)

Model: [`bradley_terry_sigma_joint_icc`](../../models/bradley_terry_sigma_joint_icc/)

## Contents

1. [Setup](#setup)
2. [Population parameters](#population-parameters)
3. [Individual parameters](#individual-parameters)
4. [Clinical readouts association with true values](#clinical-readouts-association-with-true-values)
5. [Recovery (true vs posterior)](#recovery-true-vs-posterior)

<details id="setup">
<summary><strong>Setup</strong></summary>
<div>

Study size, fixed constants, and the simulator settings used to draw the true utilities for this run.

| Name | Value |
| --- | --- |
| n_subjects | 200 |
| n_sessions | 2 |
| n_items | 15 |
| n_utilities | 16 |
| n_trials | 105 |
| session_effect_coding | -1/2, +1/2 |
| u_scale (fixed) | 1.00 |
| u_sym_location_spread | 0.70 |
| u_tau_location | -0.25 |
| u_session_effect_spread | 0.05 |
| consistency ICC | excellent (0.90) |
| n_chains | 4 |
| n_warmup | 500 |
| n_sampling | 500 |
| init | 0.5 |
| parallel_chains | 4 |

</div>
</details>

<details id="population-parameters">
<summary><strong>Population parameters</strong></summary>
<div>

True population parameters used to generate the data. Free parameters are estimated by the model; derived parameters are not part of the setup but follow directly from the free parameters and are meaningful for reporting.

### Free parameters

| Name | Value |
| --- | --- |
| sigma_location_logscale | 1.65 |
| sigma_scale_logscale | 0.45 |
| sigma_session_effect_logscale | 0.05 |
| sigma_icc_consistency | 0.90 |
| u_sym_icc_consistency | 0.90 |
| u_tau_icc_consistency | 0.90 |
| u_location (items 1-15; tau) | -0.61, -0.34, -0.04, -1.06, -0.39, 0.57, 1.08, 0.35, 0.27, -0.41, 0.91, -0.04, 0.20, -0.43, 0.20; tau = -0.25 |
| u_session_effect (items 1-15; tau) | 0.01, 0.01, 0.09, -0.07, -0.09, 0.00, 0.01, 0.02, 0.06, -0.01, -0.02, 0.02, -0.04, -0.02, 0.05; tau = -0.02 |

<details id="derived">
<summary><strong>Derived</strong></summary>
<div>

#### Derived sigma

| Name | Value |
| --- | --- |
| sigma_mid | 5.21 |
| sigma_session[1] | 5.08 |
| sigma_session[2] | 5.34 |

#### Derived ICC agreement

| Name | Value |
| --- | --- |
| sigma_icc_agreement | 0.89 |
| u_sym_icc_agreement | 0.90 |
| u_tau_icc_agreement | 0.90 |

#### Derived utilities

Scaled readings (rows = quantity; columns = utility).

| Quantity | item 1 | item 2 | item 3 | item 4 | item 5 | item 6 | item 7 | item 8 | item 9 | item 10 | item 11 | item 12 | item 13 | item 14 | item 15 | tau (None) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Value scaled | -3.16 | -1.79 | -0.20 | -5.52 | -2.04 | 2.95 | 5.64 | 1.81 | 1.38 | -2.13 | 4.72 | -0.21 | 1.06 | -2.23 | 1.03 | -1.30 |
| Value scaled session 1 | -3.10 | -1.78 | -0.42 | -5.20 | -1.75 | 2.86 | 5.46 | 1.71 | 1.20 | -2.05 | 4.66 | -0.27 | 1.14 | -2.12 | 0.88 | -1.23 |
| Value scaled session 2 | -3.22 | -1.80 | 0.03 | -5.86 | -2.34 | 3.03 | 5.82 | 1.91 | 1.57 | -2.21 | 4.78 | -0.16 | 0.97 | -2.33 | 1.17 | -1.38 |

</div>
</details>


</div>
</details>

<details id="individual-parameters">
<summary><strong>Individual parameters</strong></summary>
<div>

True individual-level draws for this run (session densities and session-1 vs session-2 scatters).

### True parameter densities (sigma, tau)

[Open PNG](PNG/02_parameters_run_1.png)

![True parameter densities (sigma, tau)](PNG/02_parameters_run_1.png)

### Session 1 vs session 2 (sigma, tau)

[Open PNG](PNG/02_parameters_sessions_run_1.png)

![Session 1 vs session 2 (sigma, tau)](PNG/02_parameters_sessions_run_1.png)

### Session 1 vs session 2 by utility

[Open PNG](PNG/02_parameters_utilities_sessions_run_1.png)

![Session 1 vs session 2 by utility](PNG/02_parameters_utilities_sessions_run_1.png)


</div>
</details>

<details id="clinical-readouts-association-with-true-values">
<summary><strong>Clinical readouts association with true values</strong></summary>
<div>

True clinical read-outs: consistency vs sigma (sessions overlaid); per-item Session 1 vs Session 2 of utility, pairwise, overall, and offer-conditional choice rate; person-level burden.

### Clinical consistency vs true sigma

[Open PNG](PNG/07_clinical_consistency_run_1.png)

![Clinical consistency vs true sigma](PNG/07_clinical_consistency_run_1.png)

### Item clinical readouts: Session 1 vs Session 2

[Open PNG](PNG/08_clinical_utilities_sessions_run_1.png)

![Item clinical readouts: Session 1 vs Session 2](PNG/08_clinical_utilities_sessions_run_1.png)

### Person-level burden: Session 1 vs Session 2

[Open PNG](PNG/08_clinical_burden_sessions_run_1.png)

![Person-level burden: Session 1 vs Session 2](PNG/08_clinical_burden_sessions_run_1.png)


</div>
</details>

<details id="recovery-true-vs-posterior">
<summary><strong>Recovery (true vs posterior)</strong></summary>
<div>

Posterior recovery for this run: true generative values vs posterior summaries.

### Chain diagnostics

Sampler diagnostics for this run (cmdstanr).

| Quantity | Value |
| --- | --- |
| Divergences (sum over chains) | 0 |
| Max treedepth hits (sum) | 0 |
| Min E-BFMI | 0.754 |
| Max R-hat (population) | 1.022 |
| Min ESS bulk (population) | 231 |
| Min ESS tail (population) | 147 |
| Max R-hat (individual, Stan) | 1.010 |
| Min ESS bulk (individual, Stan) | 610 |
| Wall time (hours) | 1.08 |

### Free parameters

Estimated free parameters: true value, posterior median, 95% interval, and whether the interval covers the truth.

| Name | True | Median | 95% CI | Covered |
| --- | --- | --- | --- | --- |
| sigma_location_logscale | 1.650 | 1.685 | [1.613, 1.757] | yes |
| sigma_scale_logscale | 0.450 | 0.453 | [0.393, 0.527] | yes |
| sigma_session_effect_logscale | 0.050 | 0.042 | [-0.024, 0.117] | yes |
| sigma_icc_consistency | 0.900 | 0.849 | [0.714, 0.962] | yes |
| u_sym_icc_consistency | 0.900 | 0.893 | [0.880, 0.905] | yes |
| u_tau_icc_consistency | 0.900 | 0.902 | [0.870, 0.927] | yes |

### Free population parameters

u_location for items 1–15, then None (utility 16). Session effects are not reported.

| Name | True | Median | 95% CI | Covered |
| --- | --- | --- | --- | --- |
| u_location[1] | -0.606 | -0.582 | [-0.737, -0.424] | yes |
| u_location[2] | -0.344 | -0.341 | [-0.496, -0.184] | yes |
| u_location[3] | -0.039 | 0.012 | [-0.123, 0.158] | yes |
| u_location[4] | -1.060 | -0.965 | [-1.123, -0.795] | yes |
| u_location[5] | -0.392 | -0.434 | [-0.577, -0.274] | yes |
| u_location[6] | 0.566 | 0.464 | [0.315, 0.603] | yes |
| u_location[7] | 1.083 | 1.097 | [0.954, 1.250] | yes |
| u_location[8] | 0.347 | 0.225 | [0.079, 0.380] | yes |
| u_location[9] | 0.265 | 0.190 | [0.045, 0.350] | yes |
| u_location[10] | -0.409 | -0.545 | [-0.690, -0.393] | yes |
| u_location[11] | 0.907 | 0.960 | [0.812, 1.106] | yes |
| u_location[12] | -0.041 | -0.068 | [-0.214, 0.073] | yes |
| u_location[13] | 0.203 | 0.337 | [0.195, 0.493] | yes |
| u_location[14] | -0.427 | -0.471 | [-0.639, -0.309] | yes |
| u_location[15] | 0.197 | 0.294 | [0.148, 0.435] | yes |
| u_location[16] | -0.250 | -0.190 | [-0.341, -0.055] | yes |

[Open PNG](PNG/21_free_population_run_1.png)

![Recovery: free population parameters](PNG/21_free_population_run_1.png)

### Derived population parameters

Agreement ICCs, derived from the free consistency ICCs and the session effects.

| Name | True | Median | 95% CI | Covered |
| --- | --- | --- | --- | --- |
| sigma_icc_agreement | 0.894 | 0.843 | [0.707, 0.954] | yes |
| u_sym_icc_agreement | 0.899 | 0.890 | [0.877, 0.902] | yes |
| u_tau_icc_agreement | 0.900 | 0.900 | [0.868, 0.926] | yes |

[Open PNG](PNG/21_derived_population_run_1.png)

![Recovery: derived population parameters](PNG/21_derived_population_run_1.png)

### Subject-level sigma and utilities

Subject level only (sigma, the 15 item utilities, and tau). Per-session quantities are not reported. Pearson r (true vs median), mean bias (median − true), and 95% coverage.

| Parameter | n | Pearson r | Bias | Coverage |
| --- | --- | --- | --- | --- |
| sigma_subject | 200 | 0.826 | -0.310 | 0.970 |
| u_sym_subject | 3000 | 0.896 | 0.082 | 0.958 |
| u_tau_subject | 200 | 0.935 | 0.289 | 0.950 |

[Open PNG](PNG/22_individual_subject_run_1.png)

![Recovery: subject-level sigma and utilities](PNG/22_individual_subject_run_1.png)

### Clinical estimates

Same summaries for clinical read-outs (consistency, discriminability, utility probabilities, burden, offer rates).

| Parameter | n | Pearson r | Bias | Coverage |
| --- | --- | --- | --- | --- |
| choice_prediction | 400 | 0.983 | 0.001 | 0.965 |
| choice_prediction_max | 400 | 0.951 | 0.000 | 0.953 |
| choice_prediction_symptoms | 400 | 0.956 | 0.002 | 0.950 |
| disc_max_median | 400 | 0.736 | 0.001 | 0.950 |
| disc_max_q1 | 400 | 0.918 | 0.000 | 0.968 |
| disc_max_q3 | 400 | 0.676 | 0.008 | 0.945 |
| disc_max_q4 | 400 | 0.575 | 0.045 | 0.942 |
| u_subject_per_session_sd | 400 | 0.823 | -0.314 | 0.955 |
| u_sym_above_tau_count | 400 | 0.989 | 0.036 | 0.990 |
| u_sym_offer_choice_rate | 6000 | 1.000 | 0.000 | 1.000 |
| u_sym_overall_probability | 6000 | 0.935 | -0.003 | 0.953 |
| u_sym_pairwise_probability | 6000 | 0.942 | -0.001 | 0.946 |
| u_tau_none_probability | 400 | 0.997 | -0.002 | 0.950 |

[Open PNG](PNG/18_clinical_recovery_run_1.png)

![Recovery: clinical read-outs (true vs posterior)](PNG/18_clinical_recovery_run_1.png)


</div>
</details>

