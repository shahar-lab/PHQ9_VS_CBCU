# Analysis Notebook: sigma_joint_icc_ppc

**Model checked:** `models/bradley_terry_sigma_joint_icc`, fitted in `analysis/sigma_joint_icc/` (no refit here).
**Check:** posterior predictive check: symptom choice share and skip rate, observed vs simulated.
**Date Created:** 2026-12-09

## 1. Question

If the fitted joint sigma model were the true process, would it generate choices that look like the
ones we observed? Two features are checked, one per part of the model:

* **Symptom choice share** (checks the symptom utilities `u`): per participant-session and symptom, the
  share of the symptom's 14 offers in which it was chosen.
* **Skip rate** (checks the None utility `tau`): per participant-session, the share of the 105 trials answered None.

## 2. Method

* **Inputs.** The observed trials from `data/processed/cbcu.csv` (185 participants x 2 sessions x 105 trials),
  in the order of the fit (`arrange(subject, session, block, trial)`, subject indices from the fit job's
  `subject_lookup.csv`). The 1000 posterior draws of `u_subject_per_session` saved by
  `analysis/sigma_joint_icc` step 02 (`artifacts/draws_individual.rds`, thinned evenly from 8000). This read
  of another job's `artifacts/` was approved by the researcher on 2026-12-09.
* **Simulation.** For every draw and participant-session, the observed 105 trials are replayed: same two
  symptoms, same order. Each trial's probabilities are P(A), P(B), P(None) = softmax(u[left], u[right], u[None]),
  exactly as in the `.stan` likelihood (`u` is already multiplied by sigma). One response is drawn per trial.
  The model has no perseveration term, so trials are independent given the parameters. Seed: `simulation_seed` in `main.R`.
* **Comparison.** Both statistics are computed with the same function on the observed choices and on each of the
  1000 simulated datasets. Per participant-session (and symptom): the simulated median and the
  **90% predictive interval** (5% and 95% quantiles). An observed value outside the interval is a **miss**;
  about 10% misses are expected if the model fits. Misses are split into below (the model expected more) and above
  (the model expected less).

## 3. Outputs

* `output/03_ppc_outside_interval.csv`: share of participant-sessions outside the 90% interval, per symptom x session
  and for the skip rate per session, with the below/above split.
* `output/04_ppc_item_share.{pdf,png}`: 15 panels (one per symptom, ordered by the median of `u_location`). One point
  per participant-session: x = observed share, y = simulated median with its 90% interval; time1 blue, time2 orange;
  dashed equality line, black least-squares line, Pearson r and the miss share per panel.
* `output/05_ppc_skip_rate.{pdf,png}`: the same layout for the skip rate, one panel.

How to read the figures: points on the dashed line are reproduced exactly. A black line flatter than the dashed
line means the model pulls participants towards the population (over-shrinkage): low observed shares are
simulated too high and high ones too low.

## 4. Limitations

* **The data are used twice.** The same trials fitted the model and are checked, so the check is optimistic and
  catches only clear misfit. Passing it does not show that the model is right.
* **Discrete statistics.** A choice share takes only 15 values (0/14 to 14/14). With such coarse steps the
  interval ends often coincide with the observed value, so the miss share can sit somewhat below 10% even
  for a well-fitting model.
* **No trial-level conclusions.** Each pair is offered once per session, so the checks are about whole sessions.

## 5. Findings / Summary

* (Leave this section blank until the code has been run.)
