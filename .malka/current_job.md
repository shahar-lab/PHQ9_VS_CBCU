Job Card
JOB
Posterior predictive check of the joint sigma model: symptom choice share and skip rate, observed vs 1000 simulated datasets
FOLDER
analysis/sigma_joint_icc_ppc/ (new)
ROUTED READS
- visualization/plot-types/plot-scatter.md
- visualization/standards/EXPORT_STANDARD.md
- visualization/standards/COLOR_STANDARD.md
- visualization/standards/PANEL_TAGGING_STANDARD.md
CHECKS
- x and y columns
- Same-scale or different
- Colour mapping
- Trend-line band or line alone
- Single figure or composite
SPECIFICATION
- Model checked: models/bradley_terry_sigma_joint_icc, fit in analysis/sigma_joint_icc; no refit
- Draws: analysis/sigma_joint_icc/artifacts/draws_individual.rds (1000 draws of u_subject_per_session), read only (researcher approved the cross-job read)
- Observed data: data/processed/cbcu.csv; choice left = A, right = B, skip = None
- Simulation: per draw and participant-session, replay the observed 105 trials (same pairs, same order); P = softmax(u[left], u[right], u[None]); one response drawn per trial; set.seed for reproducibility
- Statistic 1: per participant-session and symptom, share of the item's offers (14) in which it was chosen
- Statistic 2: per participant-session, skip rate (share of None among 105 trials)
- Interval: 90% predictive interval (5%, 95% quantiles over draws); observed outside = miss; table of miss share per symptom x session and skip rate x session
- Plot: scatter, x = observed, y = simulated median with vertical 90% interval, one point per participant-session; same scale, equality line, Pearson r
- Colour: session (time1 #0072B2, time2 #E69F00), sessions shown separately by colour
- Composite: 15 facets for symptom share ordered by median u_location; one panel for skip rate
- Limitation: data used twice; check is optimistic
