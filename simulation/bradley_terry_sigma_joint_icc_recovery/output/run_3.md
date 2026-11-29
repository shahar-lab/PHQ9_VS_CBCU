---
title: "Bradley-Terry sigma joint ICC"
subtitle: "Parameter recovery simulation"
run: "Run 3: N = 600, excellent ICC = 0.90 (sigma, items, tau)"
date: "29 November 2026"
---

# Run 3: N = 600, excellent ICC = 0.90 (sigma, items, tau)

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
| n_subjects | 600 |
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
| u_location (items 1-15; tau) | -0.06, -0.36, 1.16, 0.39, -2.05, -0.21, -0.74, -1.64, 0.42, 1.18, 0.56, 0.91, 0.99, -0.03, -0.27; tau = -0.25 |
| u_session_effect (items 1-15; tau) | -0.05, 0.05, 0.04, 0.06, -0.01, -0.05, -0.06, 0.00, -0.03, -0.02, 0.03, -0.01, 0.02, 0.05, -0.03; tau = 0.01 |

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
| Value scaled | -0.31 | -1.89 | 6.02 | 2.02 | -10.70 | -1.08 | -3.83 | -8.54 | 2.21 | 6.15 | 2.94 | 4.73 | 5.18 | -0.18 | -1.41 | -1.30 |
| Value scaled session 1 | -0.18 | -1.98 | 5.76 | 1.82 | -10.40 | -0.94 | -3.59 | -8.32 | 2.22 | 6.05 | 2.80 | 4.64 | 5.00 | -0.30 | -1.29 | -1.29 |
| Value scaled session 2 | -0.44 | -1.79 | 6.28 | 2.22 | -10.99 | -1.23 | -4.07 | -8.77 | 2.19 | 6.24 | 3.09 | 4.82 | 5.36 | -0.06 | -1.53 | -1.31 |

</div>
</details>


</div>
</details>

<details id="individual-parameters">
<summary><strong>Individual parameters</strong></summary>
<div>

True individual-level draws for this run (session densities and session-1 vs session-2 scatters).

### True parameter densities (sigma, tau)

[Open PNG](PNG/02_parameters_run_3.png)

![True parameter densities (sigma, tau)](PNG/02_parameters_run_3.png)

### Session 1 vs session 2 (sigma, tau)

[Open PNG](PNG/02_parameters_sessions_run_3.png)

![Session 1 vs session 2 (sigma, tau)](PNG/02_parameters_sessions_run_3.png)

### Session 1 vs session 2 by utility

[Open PNG](PNG/02_parameters_utilities_sessions_run_3.png)

![Session 1 vs session 2 by utility](PNG/02_parameters_utilities_sessions_run_3.png)


</div>
</details>

<details id="clinical-readouts-association-with-true-values">
<summary><strong>Clinical readouts association with true values</strong></summary>
<div>

True clinical read-outs: consistency vs sigma (sessions overlaid); per-item Session 1 vs Session 2 of utility, pairwise, overall, and offer-conditional choice rate; person-level burden.

### Clinical consistency vs true sigma

[Open PNG](PNG/07_clinical_consistency_run_3.png)

![Clinical consistency vs true sigma](PNG/07_clinical_consistency_run_3.png)

### Item clinical readouts: Session 1 vs Session 2

[Open PNG](PNG/08_clinical_utilities_sessions_run_3.png)

![Item clinical readouts: Session 1 vs Session 2](PNG/08_clinical_utilities_sessions_run_3.png)

### Person-level burden: Session 1 vs Session 2

[Open PNG](PNG/08_clinical_burden_sessions_run_3.png)

![Person-level burden: Session 1 vs Session 2](PNG/08_clinical_burden_sessions_run_3.png)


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
| Min E-BFMI | 0.773 |
| Max R-hat (population) | 1.017 |
| Min ESS bulk (population) | 259 |
| Min ESS tail (population) | 419 |
| Max R-hat (individual, Stan) | 1.013 |
| Min ESS bulk (individual, Stan) | 548 |
| Wall time (hours) | 4.49 |

### Free parameters

Estimated free parameters: true value, posterior median, 95% interval, and whether the interval covers the truth.

| Name | True | Median | 95% CI | Covered |
| --- | --- | --- | --- | --- |
| sigma_location_logscale | 1.650 | 1.624 | [1.578, 1.672] | yes |
| sigma_scale_logscale | 0.450 | 0.466 | [0.431, 0.510] | yes |
| sigma_session_effect_logscale | 0.050 | 0.047 | [0.008, 0.088] | yes |
| sigma_icc_consistency | 0.900 | 0.901 | [0.836, 0.960] | yes |
| u_sym_icc_consistency | 0.900 | 0.897 | [0.890, 0.904] | yes |
| u_tau_icc_consistency | 0.900 | 0.888 | [0.868, 0.905] | yes |

### Free population parameters

u_location for items 1–15, then None (utility 16). Session effects are not reported.

| Name | True | Median | 95% CI | Covered |
| --- | --- | --- | --- | --- |
| u_location[1] | -0.059 | -0.076 | [-0.163, 0.008] | yes |
| u_location[2] | -0.363 | -0.489 | [-0.583, -0.404] | no |
| u_location[3] | 1.156 | 1.220 | [1.136, 1.296] | yes |
| u_location[4] | 0.387 | 0.387 | [0.306, 0.466] | yes |
| u_location[5] | -2.054 | -2.066 | [-2.181, -1.950] | yes |
| u_location[6] | -0.207 | -0.203 | [-0.291, -0.121] | yes |
| u_location[7] | -0.735 | -0.751 | [-0.841, -0.665] | yes |
| u_location[8] | -1.641 | -1.570 | [-1.680, -1.468] | yes |
| u_location[9] | 0.424 | 0.466 | [0.384, 0.548] | yes |
| u_location[10] | 1.181 | 1.254 | [1.172, 1.335] | yes |
| u_location[11] | 0.565 | 0.534 | [0.453, 0.615] | yes |
| u_location[12] | 0.908 | 0.901 | [0.819, 0.979] | yes |
| u_location[13] | 0.994 | 0.940 | [0.859, 1.030] | yes |
| u_location[14] | -0.035 | -0.073 | [-0.164, 0.013] | yes |
| u_location[15] | -0.270 | -0.180 | [-0.264, -0.094] | no |
| u_location[16] | -0.250 | -0.286 | [-0.365, -0.209] | yes |

[Open PNG](PNG/21_free_population_run_3.png)

![Recovery: free population parameters](PNG/21_free_population_run_3.png)

### Derived population parameters

Agreement ICCs, derived from the free consistency ICCs and the session effects.

| Name | True | Median | 95% CI | Covered |
| --- | --- | --- | --- | --- |
| sigma_icc_agreement | 0.894 | 0.895 | [0.831, 0.955] | yes |
| u_sym_icc_agreement | 0.899 | 0.896 | [0.889, 0.903] | yes |
| u_tau_icc_agreement | 0.900 | 0.888 | [0.868, 0.905] | yes |

[Open PNG](PNG/21_derived_population_run_3.png)

![Recovery: derived population parameters](PNG/21_derived_population_run_3.png)

### Subject-level sigma and utilities

Subject level only (sigma, the 15 item utilities, and tau). Per-session quantities are not reported. Pearson r (true vs median), mean bias (median − true), and 95% coverage.

| Parameter | n | Pearson r | Bias | Coverage |
| --- | --- | --- | --- | --- |
| sigma_subject | 600 | 0.779 | -0.215 | 0.952 |
| u_sym_subject | 9000 | 0.912 | 0.089 | 0.950 |
| u_tau_subject | 600 | 0.913 | -0.025 | 0.950 |

[Open PNG](PNG/22_individual_subject_run_3.png)

![Recovery: subject-level sigma and utilities](PNG/22_individual_subject_run_3.png)

### Clinical estimates

Same summaries for clinical read-outs (consistency, discriminability, utility probabilities, burden, offer rates).

| Parameter | n | Pearson r | Bias | Coverage |
| --- | --- | --- | --- | --- |
| choice_prediction | 1200 | 0.980 | 0.002 | 0.958 |
| choice_prediction_max | 1200 | 0.946 | 0.001 | 0.961 |
| choice_prediction_symptoms | 1200 | 0.958 | 0.001 | 0.952 |
| disc_max_median | 1200 | 0.780 | 0.001 | 0.932 |
| disc_max_q1 | 1200 | 0.764 | 0.000 | 0.946 |
| disc_max_q3 | 1200 | 0.704 | 0.006 | 0.942 |
| disc_max_q4 | 1200 | 0.499 | 0.043 | 0.945 |
| u_subject_per_session_sd | 1200 | 0.804 | -0.330 | 0.953 |
| u_sym_above_tau_count | 1200 | 0.984 | -0.004 | 0.988 |
| u_sym_offer_choice_rate | 18000 | 1.000 | 0.000 | 1.000 |
| u_sym_overall_probability | 18000 | 0.908 | -0.003 | 0.940 |
| u_sym_pairwise_probability | 18000 | 0.965 | -0.001 | 0.946 |
| u_tau_none_probability | 1200 | 0.996 | -0.002 | 0.944 |

[Open PNG](PNG/18_clinical_recovery_run_3.png)

![Recovery: clinical read-outs (true vs posterior)](PNG/18_clinical_recovery_run_3.png)


</div>
</details>

