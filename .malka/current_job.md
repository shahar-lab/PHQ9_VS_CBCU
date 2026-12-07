Job Card
JOB
Two-panel scatter: tau against the PHQ-9 sum score (A: tau / sigma, B: tau after sigma)
FOLDER
analysis/tau_vs_phq9_sum/ (new)
ROUTED READS
- 02-analysis/rules.md
- 02-analysis/template_main.R
- 02-analysis/template_summary.md
- visualization/plot-types/plot-scatter.md
- visualization/standards/COLOR_STANDARD.md
- visualization/standards/EXPORT_STANDARD.md
- visualization/standards/PANEL_TAGGING_STANDARD.md
CHECKS
- x and y columns
- Same-scale or different
- Colour mapping
- Trend-line band or line alone
- Single figure or composite
SPECIFICATION
- Input: analysis/sigma_joint_icc/artifacts/participant_parameters.csv (posterior medians per
  participant-session; researcher-approved read of another folder's artifacts, 2026-12-07, read only)
- x: phq9_sum, full range 0-27. y: A = tau / sigma; B = tau (after sigma). Different scales.
- Colour: session, time1 #4477AA, time2 #EE6677. One point per participant-session (370).
- OLS line per session, no band. Pearson r per session, top-right.
- Composite: two square panels, A/B tags, 120 x 68 mm, PDF + 300 dpi PNG, sibling publication theme.
- No thresholds.
