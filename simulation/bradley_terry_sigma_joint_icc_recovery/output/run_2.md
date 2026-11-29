---
title: "Bradley-Terry sigma joint ICC"
subtitle: "Parameter recovery simulation"
run: "Run 2: N = 400, excellent ICC = 0.90 (sigma, items, tau)"
date: "29 November 2026"
---

# Run 2: N = 400, excellent ICC = 0.90 (sigma, items, tau)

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
| n_subjects | 400 |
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
| u_location (items 1-15; tau) | 0.69, -0.65, -1.19, 1.79, 0.08, -0.72, -0.40, 0.23, -0.03, 0.33, -0.51, -0.26, 0.26, 1.18, -0.56; tau = -0.25 |
| u_session_effect (items 1-15; tau) | -0.01, 0.02, -0.02, -0.05, 0.09, 0.01, 0.04, -0.02, -0.01, 0.12, -0.09, 0.00, -0.05, -0.03, 0.06; tau = -0.04 |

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
| Value scaled | 3.59 | -3.36 | -6.20 | 9.30 | 0.43 | -3.74 | -2.08 | 1.21 | -0.16 | 1.73 | -2.64 | -1.37 | 1.36 | 6.15 | -2.92 | -1.30 |
| Value scaled session 1 | 3.52 | -3.32 | -5.99 | 9.19 | 0.20 | -3.67 | -2.12 | 1.22 | -0.14 | 1.38 | -2.33 | -1.33 | 1.46 | 6.08 | -2.99 | -1.16 |
| Value scaled session 2 | 3.66 | -3.40 | -6.43 | 9.41 | 0.68 | -3.81 | -2.03 | 1.20 | -0.19 | 2.10 | -2.95 | -1.42 | 1.26 | 6.23 | -2.84 | -1.45 |

</div>
</details>


</div>
</details>

<details id="individual-parameters">
<summary><strong>Individual parameters</strong></summary>
<div>

True individual-level draws for this run (session densities and session-1 vs session-2 scatters).

### True parameter densities (sigma, tau)

[Open PNG](PNG/02_parameters_run_2.png)

![True parameter densities (sigma, tau)](PNG/02_parameters_run_2.png)

### Session 1 vs session 2 (sigma, tau)

[Open PNG](PNG/02_parameters_sessions_run_2.png)

![Session 1 vs session 2 (sigma, tau)](PNG/02_parameters_sessions_run_2.png)

### Session 1 vs session 2 by utility

[Open PNG](PNG/02_parameters_utilities_sessions_run_2.png)

![Session 1 vs session 2 by utility](PNG/02_parameters_utilities_sessions_run_2.png)


</div>
</details>

<details id="clinical-readouts-association-with-true-values">
<summary><strong>Clinical readouts association with true values</strong></summary>
<div>

True clinical read-outs: consistency vs sigma (sessions overlaid); per-item Session 1 vs Session 2 of utility, pairwise, overall, and offer-conditional choice rate; person-level burden.

### Clinical consistency vs true sigma

[Open PNG](PNG/07_clinical_consistency_run_2.png)

![Clinical consistency vs true sigma](PNG/07_clinical_consistency_run_2.png)

### Item clinical readouts: Session 1 vs Session 2

[Open PNG](PNG/08_clinical_utilities_sessions_run_2.png)

![Item clinical readouts: Session 1 vs Session 2](PNG/08_clinical_utilities_sessions_run_2.png)

### Person-level burden: Session 1 vs Session 2

[Open PNG](PNG/08_clinical_burden_sessions_run_2.png)

![Person-level burden: Session 1 vs Session 2](PNG/08_clinical_burden_sessions_run_2.png)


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
| Min E-BFMI | 0.679 |
| Max R-hat (population) | 1.027 |
| Min ESS bulk (population) | 249 |
| Min ESS tail (population) | 396 |
| Max R-hat (individual, Stan) | 1.014 |
| Min ESS bulk (individual, Stan) | 631 |
| Wall time (hours) | 2.29 |

### Free parameters

Estimated free parameters: true value, posterior median, 95% interval, and whether the interval covers the truth.

| Name | True | Median | 95% CI | Covered |
| --- | --- | --- | --- | --- |
| sigma_location_logscale | 1.650 | 1.664 | [1.612, 1.716] | yes |
| sigma_scale_logscale | 0.450 | 0.444 | [0.401, 0.495] | yes |
| sigma_session_effect_logscale | 0.050 | 0.078 | [0.029, 0.131] | yes |
| sigma_icc_consistency | 0.900 | 0.861 | [0.759, 0.943] | yes |
| u_sym_icc_consistency | 0.900 | 0.899 | [0.889, 0.907] | yes |
| u_tau_icc_consistency | 0.900 | 0.930 | [0.911, 0.943] | no |

### Free population parameters

u_location for items 1–15, then None (utility 16). Session effects are not reported.

| Name | True | Median | 95% CI | Covered |
| --- | --- | --- | --- | --- |
| u_location[1] | 0.689 | 0.687 | [0.586, 0.797] | yes |
| u_location[2] | -0.645 | -0.565 | [-0.675, -0.455] | yes |
| u_location[3] | -1.191 | -1.160 | [-1.276, -1.039] | yes |
| u_location[4] | 1.786 | 1.908 | [1.798, 2.020] | no |
| u_location[5] | 0.083 | 0.075 | [-0.032, 0.178] | yes |
| u_location[6] | -0.718 | -0.757 | [-0.863, -0.644] | yes |
| u_location[7] | -0.399 | -0.473 | [-0.581, -0.365] | yes |
| u_location[8] | 0.232 | 0.234 | [0.134, 0.336] | yes |
| u_location[9] | -0.032 | -0.059 | [-0.168, 0.040] | yes |
| u_location[10] | 0.332 | 0.238 | [0.140, 0.341] | yes |
| u_location[11] | -0.506 | -0.557 | [-0.663, -0.446] | yes |
| u_location[12] | -0.264 | -0.278 | [-0.381, -0.171] | yes |
| u_location[13] | 0.262 | 0.312 | [0.211, 0.420] | yes |
| u_location[14] | 1.182 | 1.178 | [1.077, 1.281] | yes |
| u_location[15] | -0.561 | -0.557 | [-0.667, -0.451] | yes |
| u_location[16] | -0.250 | -0.228 | [-0.332, -0.120] | yes |

[Open PNG](PNG/21_free_population_run_2.png)

![Recovery: free population parameters](PNG/21_free_population_run_2.png)

### Derived population parameters

Agreement ICCs, derived from the free consistency ICCs and the session effects.

| Name | True | Median | 95% CI | Covered |
| --- | --- | --- | --- | --- |
| sigma_icc_agreement | 0.894 | 0.846 | [0.742, 0.928] | yes |
| u_sym_icc_agreement | 0.899 | 0.896 | [0.886, 0.904] | yes |
| u_tau_icc_agreement | 0.899 | 0.928 | [0.910, 0.942] | no |

[Open PNG](PNG/21_derived_population_run_2.png)

![Recovery: derived population parameters](PNG/21_derived_population_run_2.png)

### Subject-level sigma and utilities

Subject level only (sigma, the 15 item utilities, and tau). Per-session quantities are not reported. Pearson r (true vs median), mean bias (median − true), and 95% coverage.

| Parameter | n | Pearson r | Bias | Coverage |
| --- | --- | --- | --- | --- |
| sigma_subject | 400 | 0.759 | -0.169 | 0.955 |
| u_sym_subject | 6000 | 0.909 | 0.090 | 0.954 |
| u_tau_subject | 400 | 0.928 | 0.089 | 0.912 |

[Open PNG](PNG/22_individual_subject_run_2.png)

![Recovery: subject-level sigma and utilities](PNG/22_individual_subject_run_2.png)

### Clinical estimates

Same summaries for clinical read-outs (consistency, discriminability, utility probabilities, burden, offer rates).

| Parameter | n | Pearson r | Bias | Coverage |
| --- | --- | --- | --- | --- |
| choice_prediction | 800 | 0.980 | 0.002 | 0.955 |
| choice_prediction_max | 800 | 0.944 | 0.002 | 0.951 |
| choice_prediction_symptoms | 800 | 0.928 | 0.002 | 0.952 |
| disc_max_median | 800 | 0.716 | 0.001 | 0.955 |
| disc_max_q1 | 800 | 0.696 | 0.000 | 0.959 |
| disc_max_q3 | 800 | 0.715 | 0.006 | 0.951 |
| disc_max_q4 | 800 | 0.580 | 0.041 | 0.950 |
| u_subject_per_session_sd | 800 | 0.790 | -0.170 | 0.950 |
| u_sym_above_tau_count | 800 | 0.986 | 0.018 | 0.986 |
| u_sym_offer_choice_rate | 12000 | 1.000 | 0.000 | 1.000 |
| u_sym_overall_probability | 12000 | 0.945 | -0.002 | 0.953 |
| u_sym_pairwise_probability | 12000 | 0.948 | -0.000 | 0.947 |
| u_tau_none_probability | 800 | 0.997 | -0.001 | 0.944 |

[Open PNG](PNG/18_clinical_recovery_run_2.png)

![Recovery: clinical read-outs (true vs posterior)](PNG/18_clinical_recovery_run_2.png)


</div>
</details>

