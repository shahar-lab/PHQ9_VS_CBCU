Job Card
JOB
Empirical joint fit of the two-session sigma model with ICCs as parameters
FOLDER
analysis/sigma_joint_icc/ (new)
ROUTED READS
- 02-analysis/context.md
- 02-analysis/template_main.R
- 02-analysis/template_summary.md
- regression/02_diagnostics.md
- visualization/plot-types/plot-posterior.md
- visualization/standards/EXPORT_STANDARD.md
- visualization/standards/COLOR_STANDARD.md
- visualization/standards/PANEL_TAGGING_STANDARD.md
CHECKS
- Formula and RE structure
- Family
- Priors
- Sampling
- Which parameters or effects
- Effect vs bounded vs other
- Single figure or composite
SPECIFICATION
- Model: models/bradley_terry_sigma_joint_icc/ (.stan), unchanged: formula, softmax over A / B / None, priors as in the .stan
- Data: data/processed/cbcu.csv; 185 participants x 2 sessions (time1 = 1, time2 = 2) x 105 trials; left = 1, right = 2, skip = 3; no exclusions
- Sampling: Stan via cmdstanr, 4 chains, 2000 warmup, 2000 sampling, init 0.5; fit object not saved
- Diagnostics: divergences, max treedepth, E-BFMI; R-hat, bulk/tail ESS for population; worst R-hat / ESS individual; rank plots; no interpretation
- Figure: ICC posteriors, 3 panels (sigma, items, tau), consistency vs agreement overlaid, x 0-1, 90% CI, median label
- Figure: sigma population, 3 panels: location (draws range +20%), scale (from 0), session effect (symmetric about 0, zero line, pd)
- Figures: u_location and u_session_effect, 4x4 grids (15 items + None), symmetric about 0, zero line; pd on session effect only
- Table: posterior medians per participant per session (sigma, u_1..u_15, tau), PHQ-9 left-joined by (prolific_id, time), artifacts/
- Researcher chose the log-normal sigma (model as is); a half-normal variant is not part of this job
