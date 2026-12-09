Job Card
JOB
Compare participants with and without a depression diagnosis on the CBCU parameters (global burden, choice consistency, noticeable symptom count), per session, as posterior group differences
FOLDER
analysis/sigma_joint_icc_diagnosis_groups/ (new)
ROUTED READS
- visualization/plot-types/plot-posterior.md
- visualization/plot-types/plot-posterior.png
- visualization/standards/EXPORT_STANDARD.md
- visualization/standards/PANEL_TAGGING_STANDARD.md
CHECKS
- Which parameters or effects
- Effect vs bounded vs other
- Single figure or composite
SPECIFICATION
- Groups: depression_diagnosis (data/processed/demographics.csv) Yes (n = 44) vs No (n = 137); "Prefer not to say" (4) left out
- Estimates: analysis/sigma_joint_icc/artifacts/draws_individual.rds (1000 thinned draws per participant-session), read only; no new fit
- Parameters, per draw and participant: global burden -tau/sigma; sigma; noticeable count = number of the 15 items with (u - tau)/sigma > 0
- Sessions: time1 and time2, side by side (each estimated separately)
- Group difference per draw: mean(Yes) - mean(No); reported as median, 90% interval, pd
- Effect posteriors (symmetric about 0, zero line, [median, pd])
- Composite: one figure, difference posteriors only; rows = parameter, columns = session; x range shared within a row
- Table of the same numbers (CSV)
- Caveat: the fit had no diagnosis term, so the differences are shrunk toward 0
