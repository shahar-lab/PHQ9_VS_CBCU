Job Card
JOB
Fit the PHQ-9 item-profile ICC (consistency and agreement) for comparison with the CBCU joint-model ICC
FOLDER
analysis/phq9_items_icc/ (new)
ROUTED READS
- 02-analysis/context.md
- 02-analysis/template_main.R
- 02-analysis/template_summary.md
- regression/01_sampling_and_priors.md
- regression/02_diagnostics.md
- visualization/plot-types/plot-posterior.md
- visualization/standards/EXPORT_STANDARD.md
- visualization/standards/COLOR_STANDARD.md
CHECKS
- Formula and RE structure
- Family
- Priors (offer weakly informative)
- Sampling (offer 4 / 2000 / half warmup)
- Which parameters or effects
- Effect vs bounded vs other
- Single figure or composite
SPECIFICATION
- Data: data/processed/phq.csv, phq9_1..phq9_9 (0-3); participants = the 185 in data/processed/cbcu.csv (both sessions) with PHQ-9 at both sessions
- Ratings centred (not scaled) within participant x session; flat profiles kept
- Formula: rating ~ 1 + (1 | item) + (1 | participant:item) + (1 | occasion:item); family gaussian
- Priors: Intercept ~ Normal(0, 1); sd(item), sd(participant:item), sd(occasion:item), sigma ~ Half-Normal(0, 1)
- Sampling: 4 chains x 3000 iter, 1000 warmup (8000 draws), adapt_delta 0.95, seed 2026, cmdstanr
- ICC consistency = s2(p:i) / (s2(p:i) + s2(res)); ICC agreement = s2(p:i) / (s2(p:i) + s2(o:i) + s2(res)); per draw
- Diagnostics: ESS/R-hat table, divergences, rank plots, pairs plot on b_, sd_, sigma; no interpretation
- Figure: posterior of both ICCs overlaid, bounded x 0-1, 90% CI, median label, blue/orange as sigma_joint_icc 04
- Output: CSV of the 8000 ICC draws in output/ (read by analysis/sigma_joint_icc step 15)

Job Card
JOB
ICC difference: CBCU symptom-profile ICC minus PHQ-9 item-profile ICC, consistency and agreement
FOLDER
analysis/sigma_joint_icc/ (existing)
ROUTED READS
- 02-analysis/context.md
- visualization/plot-types/plot-posterior.md
- visualization/standards/EXPORT_STANDARD.md
- visualization/standards/COLOR_STANDARD.md
CHECKS
- Which parameters or effects
- Effect vs bounded vs other
- Single figure or composite
SPECIFICATION
- New step 15; reads artifacts/draws_population.rds (u_sym_icc_consistency, u_sym_icc_agreement) and analysis/phq9_items_icc/output PHQ-9 ICC draws CSV
- Difference per draw, draw k paired with draw k (8000 each); treats posteriors as independent
- Table: median, 95% CrI, P(diff > 0), pd, for consistency and agreement differences
- Figure: one panel, both differences overlaid (blue = consistency, orange = agreement), x [-1, 1] full range, zero line, 90% CI, median and pd labels
- Waits for Job 1's draws CSV; no refit of the joint model
- summary.md: dated line, caveats (independent pairing; before-sigma profile vs observed ratings; fixed vs random session shifts)
