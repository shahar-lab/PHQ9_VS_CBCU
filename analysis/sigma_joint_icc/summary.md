# Analysis Notebook: sigma_joint_icc

**Model:** `models/bradley_terry_sigma_joint_icc/bradley_terry_sigma_joint_icc.stan`, used unchanged (names and equations: `models/bradley_terry_sigma_joint_icc/model_parameters_summary.md`), fit to `data/processed/cbcu.csv`.
**Recovery:** `simulation/bradley_terry_sigma_joint_icc_recovery/`
**Date Created:** 2026-12-01

## 1. Hypotheses

Estimate test-retest reliability of the CBCU task in one step. Both sessions are fitted
together, and the consistency ICCs of choice consistency (sigma), of the symptom profile
(the 15 item utilities, one shared ICC; Hypothesis 1, eq. [1]) and of the None utility (tau)
are model parameters. The agreement ICCs (Hypothesis 1, eq. [2] for the items) are derived from
them and the session effects. This replaces the two-step ICC (per-session fits, then brms on
posterior medians) used in `analysis/sigma/`.

## 2. Design notes

i = participant, j = session (time1 = 1, time2 = 2; coding -1/2, +1/2, so the session effect is
time2 - time1), k = utility (1-15 symptoms, 16 = None = tau).

```
log sigma[i,j] = sigma_location_logscale + sigma_session_effect_logscale * c_j
               + sigma_scale_logscale * ( sqrt(sigma_icc_consistency) * z_i + sqrt(1 - sigma_icc_consistency) * e_ij )
u[i,j,k]       = sigma[i,j] * ( u_location[k] + u_session_effect[k] * c_j + sqrt(16/15) * centred(ICC-weighted z_ik, e_ijk) )
choice         : softmax over u[A], u[B], u[None]
```

* **Data:** 185 participants, both sessions each, 105 trials per session (38,850 trials).
  Choice: left = A, right = B, skip = None. No exclusions beyond `data/processed/`.
* **sigma population shape:** log-normal (the model as is). Discussed on 2026-12-01: the
  per-session sigma medians from `analysis/sigma/` are left-skewed, strongly so on the log
  scale (skew of log sigma -1.8 / -2.4). A half-normal (natural-scale) joint-ICC variant
  would be a new `models/` pair with its own recovery; not part of this job.
* **Sampling:** Stan via cmdstanr, 4 chains, 2000 warmup, 2000 sampling, `init = 0.5` (set in `main.R`).
  The fit object is not saved; population draws and individual summaries are.
  2026-12-02: step 02 now also saves `artifacts/draws_individual.rds` (sigma and the 16 utilities
  per participant per session, thinned evenly to 1000 of the 8000 draws) for the clinical report,
  which needs intervals on quantities derived from several individual parameters. Sampling unchanged.

## 3. Priors

Defined in the `.stan` file's `model {}` block.

| Parameter | Prior |
|---|---|
| `sigma_location_logscale` | Normal(1.6, 0.75) (median sigma about 5) |
| `sigma_scale_logscale` | Half-Normal(0, 1) |
| `sigma_session_effect_logscale` | Normal(0, 0.5) |
| `sigma_icc_consistency`, `u_sym_icc_consistency`, `u_tau_icc_consistency` | Beta(1, 1) |
| `u_location` (16, sum-to-zero) | Normal(0, 1) per utility |
| `u_session_effect` (16, sum-to-zero) | Normal(0, 0.5) per utility |
| individual z-scores | Normal(0, 1) |

## 4. Outputs

- `output/03_diagnostic.pdf`, `output/03_convergence.csv`: divergences, max treedepth, E-BFMI per chain;
  R-hat and bulk/tail ESS for every population quantity; worst R-hat and ESS over the individual
  quantities; rank plots; pairs plot of the population scalars. Read first.
- `output/04_icc_posteriors.{pdf,png}`: ICC posteriors for tau, items and sigma, consistency vs agreement, x 0-1, 90% CI.
- 2026-12-10: step 04 panel order changed to tau, items, sigma, to match the reliability table in the presentation; median labels moved left of the line when it sits above 0.6, legend moved to top left (researcher's request).
- `output/05_sigma_population.{pdf,png}`: location, scale and session effect of log sigma.
- `output/06_u_location.{pdf,png}`, `output/06_u_session_effect.{pdf,png}`: 16 panels each, before multiplying by sigma.
- `artifacts/participant_parameters.csv`: posterior medians per participant per session (sigma,
  u_1..u_15, tau), PHQ-9 left-joined by (prolific_id, time).
- `output/08_individual_u.{pdf,png}`: one dot per participant-session per utility, before sigma
  (approximated as median u / median sigma), time1 above and time2 below, population location marked.
- `output/09_raw_vs_u.{pdf,png}`: share of offers in which each item was chosen vs the individual
  median utility (after sigma), with Spearman rho per item. Checks for over-shrinkage.
- `output/10_population_and_individual_u.{pdf,png}`: 06 and 08 combined on one before-sigma axis:
  the posterior of u_location (slab, point, 90% CI) drawn over the individual dots.
- `output/12_clinical_report_v1_probabilities`, `output/13_clinical_report_v2_utilities`,
  `output/14_clinical_report_v3_recommended` (`.pdf`, `.png`): three draft designs of a clinical
  report for one participant-session (`report_participant`, `report_session` in `main.R`),
  compared with all participants at that session. v1: P(symptom over None) and win rate against
  the person's other 14 symptoms. v2: utilities with None as a line and the sample median.
  v3: win rate filled by the PHQ-9 answer, and distance from the population mean in SDs
  (u / sigma minus u_location + u_session_effect * c_j). Posterior medians only, no intervals.
  Read-outs computed in step 11 (`artifacts/clinical_report.rds`).
- Item panels/rows in 06, 08, 09 and 10 are ordered by the median of u_location (PI's request, 2026-12-02).
- 2026-12-02: added 08 and 09 (researcher's request), to check whether the hierarchical model lets
  individuals depart from the population utilities. Before-sigma individual spread is fixed at
  SD 1 for every utility (`u_scale = 1`), so items cannot differ in between-person variance.
- 2026-12-02: added steps 11-14, the clinical report in three versions (researcher's request,
  after reviewing drafts). Example: a PHQ-9 = 16 participant at session 1. No thresholds used.
  Intervals to be added from `artifacts/draws_individual.rds` once the refit has saved it.
- 2026-12-02: report version 3 regrouped at the PI's request. Rows now run top to bottom in three
  groups, each sorted by distance from typical: red = above None and more than
  `report_distance_cutoff_sd` = +0.5 SD above the population mean (cut-off set by the researcher);
  blue = above None, similar to or below typical; white = below None. Group colours are on the
  panel B dots; panel A keeps its PHQ-9 fill. Versions 1 and 2 still sort by utility.
- 2026-12-08: report version 3 subtitle now gives the participant's gender and age, read from
  `data/processed/demographics.csv` (`gender`, `age`) in step 14 (researcher's request).
- `output/15_icc_difference_phq9.csv`, `output/15_icc_difference_phq9.{pdf,png}`: ICC of the CBCU
  symptom profile (`u_sym_icc_consistency`, `u_sym_icc_agreement`) minus the PHQ-9 item-profile ICC
  from `analysis/phq9_items_icc/` (`output/04_icc_draws.csv`; run that folder first). Per draw,
  draw k paired with draw k (8000 each). Table: both ICC medians, and for the difference the
  median, 95% CrI, P(difference > 0) and pd. Figure: consistency and agreement differences
  overlaid, x axis -1 to 1 (full range), zero line, 90% CI.
- 2026-12-06: added step 15 (researcher's request). Caveats: (1) the two models are fitted
  separately, so pairing draws treats the posteriors as independent; the correlation between the
  two ICCs (same participants) is not modelled. (2) The CBCU ICC is on the before-sigma symptom
  profile, inside a model of choice noise; the PHQ-9 ICC is on the observed ratings, with no
  measurement-error layer. (3) For agreement, CBCU counts its session shifts as fixed per-item
  effects (mean squared effect / 2); PHQ-9 counts them as a random occasion x item variance.

## 5. Findings / Summary

* (Leave this section blank until the model is completely fitted and evaluated).
