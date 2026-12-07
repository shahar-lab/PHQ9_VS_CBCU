# Figures: joint two-session sigma model (`sigma_joint_icc`)

Model: `bradley_terry_sigma_joint_icc`, both sessions fitted together, 185 participants.
Notebook with the model, priors and settings: [analysis/sigma_joint_icc/summary.md](../../analysis/sigma_joint_icc/summary.md)

The links point to the live files in `analysis/sigma_joint_icc/output/`, so they always show the latest run.

| # | Figure | What it shows | Files |
|---|---|---|---|
| 03 | Diagnostics | Divergences, R-hat, ESS, rank plots. Check before using the other figures. | [PDF](../../analysis/sigma_joint_icc/output/03_diagnostic.pdf) · [CSV](../../analysis/sigma_joint_icc/output/03_convergence.csv) |
| 04 | ICC posteriors | Test-retest ICC of sigma, the 15 symptom items and None (tau): consistency vs agreement, 90% CI. | [PNG](../../analysis/sigma_joint_icc/output/04_icc_posteriors.png) · [PDF](../../analysis/sigma_joint_icc/output/04_icc_posteriors.pdf) |
| 05 | Sigma population | Location, scale and session effect of log sigma (choice consistency). | [PNG](../../analysis/sigma_joint_icc/output/05_sigma_population.png) · [PDF](../../analysis/sigma_joint_icc/output/05_sigma_population.pdf) |
| 06 | Utility location | Population utility of each symptom and None, sorted from lowest. | [PNG](../../analysis/sigma_joint_icc/output/06_u_location.png) · [PDF](../../analysis/sigma_joint_icc/output/06_u_location.pdf) |
| 06 | Utility session effect | Change in each utility from time1 to time2. | [PNG](../../analysis/sigma_joint_icc/output/06_u_session_effect.png) · [PDF](../../analysis/sigma_joint_icc/output/06_u_session_effect.pdf) |
| 08 | Individual utilities | One dot per participant and session for each utility (time1 above, time2 below), with the population location marked. | [PNG](../../analysis/sigma_joint_icc/output/08_individual_u.png) · [PDF](../../analysis/sigma_joint_icc/output/08_individual_u.pdf) |
| 09 | Raw choices vs utilities | Share of offers in which each item was chosen vs the participant's utility, with Spearman rho. Checks for over-shrinkage. | [PNG](../../analysis/sigma_joint_icc/output/09_raw_vs_u.png) · [PDF](../../analysis/sigma_joint_icc/output/09_raw_vs_u.pdf) |
| 10 | Population and individual utilities | 06 and 08 combined: the population posterior drawn over the individual dots. | [PNG](../../analysis/sigma_joint_icc/output/10_population_and_individual_u.png) · [PDF](../../analysis/sigma_joint_icc/output/10_population_and_individual_u.pdf) |
| 12 | Clinical report, version 1 | One example participant (PHQ-9 = 16, session 1): P(symptom chosen over None) and win rate against their other symptoms. | [PNG](../../analysis/sigma_joint_icc/output/12_clinical_report_v1_probabilities.png) · [PDF](../../analysis/sigma_joint_icc/output/12_clinical_report_v1_probabilities.pdf) |
| 13 | Clinical report, version 2 | Same participant: symptom utilities, with None as a line and the typical participant as grey ticks. | [PNG](../../analysis/sigma_joint_icc/output/13_clinical_report_v2_utilities.png) · [PDF](../../analysis/sigma_joint_icc/output/13_clinical_report_v2_utilities.pdf) |
| 14 | Clinical report, version 3 | Same participant, symptoms in three groups (PI's request): red = above None and more than +0.5 SD above typical; blue = above None, similar to or below typical; white = below None. A: win rate coloured by the PHQ-9 answer. B: distance from the typical participant in SDs. | [PNG](../../analysis/sigma_joint_icc/output/14_clinical_report_v3_recommended.png) · [PDF](../../analysis/sigma_joint_icc/output/14_clinical_report_v3_recommended.pdf) |

Note: the model is being refitted to save the individual posterior draws (for the clinical report). The figures will then be regenerated, and the numbers may change slightly.
