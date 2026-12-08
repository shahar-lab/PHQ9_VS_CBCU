# sigma_joint_icc_explorative_clinical_reports

Single-subject CBCU clinical reports (one A4 page each) from the joint two-session sigma fit
(`analysis/sigma_joint_icc/`).

**Date Created:** 2026-12-03. The steps were moved here from `analysis/sigma_joint_icc_explorative_plots/`
(steps 09–14 there), at the researcher's request.

## 1. The sample

* Trials: `data/processed/cbcu.csv`, all participants, both sessions (used only for the choice prediction).
* Estimates: `analysis/sigma_joint_icc/artifacts/participant_parameters.csv`, the posterior medians of sigma,
  `u_1`..`u_15` and `tau` per participant and session (logit scale, already multiplied by sigma). Item labels come from
  `analysis/sigma_joint_icc/artifacts/item_lookup.csv`.
* **Exception to the folder rules (researcher's decision, 2026-12-02):** this job reads `sigma_joint_icc/artifacts/`
  directly. That folder is read only and never written. Rerun this job when that fit is rerun.
* Reports use `time1` only (`report_session`); the population norm is the `time1` sample (185 participants).

## 2. What is reported

* **Medians only, no HDIs** (researcher's decision, 2026-12-03): the joint fit saved no per-subject draws, so
  panel A has no interval bars and the safety check uses medians.
* `01_compute_choice_prediction.R`: mean choice prediction is the mean softmax probability (over u[A], u[B], tau)
  of the option chosen, across the 105 trials. It is in-sample, and chance is 33%.
* `02_compute_report_metrics.R`: personal burden is `B_k = (u_k − tau) / sigma` (before sigma), and a symptom is
  active when `B_k > 0`. `z_k` standardises `B_k` by that symptom's `time1` mean and SD.
  * Global burden is `−tau / sigma`, labelled by fixed cut points: Minimal < −0.5 ≤ Mild < 0 ≤ Moderate < 0.75 ≤
    Moderately Severe < 1.5 ≤ Severe.
  * Consistency tiers: High ≥ 85%, Moderate 70–84%, Low < 70% (replaced later the same day by five categories, see below).
  * Safety is REVIEW if item 14 (9a) or item 15 (9b) has `B_k > 0`; otherwise CLEAR.
* `03_select_report_participants.R`: uses `report_ids`; when that is NULL, it picks four contrasting participants:
  1. the most burden among High consistency;
  2. the most burden among Low consistency;
  3. the least burden;
  4. the highest suicidality burden among the rest.

  "Most burden" means the most active symptoms, with ties broken by `−tau`. When nobody meets a rule, the closest
  case is taken and its `role` says so.
* Steps 04–06 define the page parts:
  * a header strip;
  * a banner (active count, consistency, safety badge);
  * panel A (burden lollipops with the active/absent divider) and panel B (z, −3 to +3 SD, clipped); absent
    symptoms are grey;
  * three synthesis bullets and a footer guide.
* `07_render_clinical_reports.R` → `output/07_clinical_report_<id>.pdf`, `output/07_clinical_reports_combined.pdf`,
  `output/07_report_selection_summary.csv`. The output folder is flat; lab rules allow subfolders only in preprocessing.

* 2026-12-03 — Consistency tiers table (researcher's request), now step `09_write_consistency_tiers_table.R` →
  `output/09_consistency_tiers.{csv,md}`. For each tier it gives the rule (from `consistency_cuts`), N and %, and
  median [min–max] of three measures:
  * mean choice prediction;
  * transitive trials (of 105), from the new step `08_compute_transitive_trials.R`. This is model-free: the most
    trials any single ranking of the 16 options explains, where a trial agrees when the chosen option ranks above the
    other two offered. It is found by an exact search over subsets of the 16 options;
  * trials where the choice had the model's highest fitted utility of the three offered (`n_model_top`, added to
    step 01).

* 2026-12-03 — The table now uses five categories of mean choice prediction (researcher's decision):
  Very high ≥ 95%, High 85–<95%, Moderate 75–<85%, Low 65–<75%, Very low < 65% (`table_consistency_cuts`).
  At first this applied to the table only (the reports kept High ≥ 85 / Moderate 70–84 / Low < 70); see the next entry.
  * New step `09_simulate_random_baseline.R` → `artifacts/random_baseline.csv`: `n_random_responders = 1000`
    simulated responders (seed 20261203), each choosing A, B or None uniformly on the same 105 pairs.
  * Their transitive count is the table's last row. Its mean choice prediction (33) and model's-top-option (35)
    are nominal chance, since no model was fitted to the simulated choices.
  * The table step became `10_write_consistency_tiers_table.R` → `output/10_consistency_tiers.{csv,md}`, and the
    `09_` outputs were removed.

* 2026-12-03 — The table was reworded to be sent outside the lab (researcher's request). Participants are shown as
  n (%); columns are named in full and labelled median [range], since the cells are medians, not means; notes below the
  table define each column. The CSV now holds the same readable table, saved as Excel-readable UTF-8.

  Checks run on 2026-12-03:
  * transitive ≥ model's top option for every participant, as it must be;
  * a uniformly random responder on the same 105 pairs scores about 59 transitive trials (range 50–65 over
    30 simulations). The transitive count's floor is therefore about 59/105, not 35/105.

* 2026-12-03 — Report layout changed (researcher's request):
  * "Active symptoms" is now **"symptoms noticeable to the respondent"** (banner), and the divider labels read
    NOTICEABLE / NOT NOTICEABLE (above / below "None"). The rule is unchanged: `B_k > 0`.
  * Panels swapped: **A = Compared to norms** (z), **B = Personal burden**. Rows are sorted by A, most above the
    norms on top, within the noticeable and the not-noticeable sections. Sorting within sections keeps the divider.
  * Symptom labels are left-aligned and larger (9 pt).
  * The text below the panels is switched off (`show_synthesis <- FALSE` in `main.R`), and the panels take its space.
* 2026-12-03 — **The reports now use the five consistency categories** (researcher's decision), replacing High ≥ 85 /
  Moderate 70–84 / Low < 70. These are one set of cut points (`consistency_cuts`, `consistency_labels`), used by
  step 02 for the reports and by the step 10 table.
  * Selection: "high consistency" is Very high or High (≥ 85%, as before); "low consistency" is Very low (< 65%).
  * The four selected participants are unchanged.

* 2026-12-03 — Four more reports, of participants between 0 and 15 noticeable symptoms (researcher's request), from the
  new step `04_select_intermediate_profiles.R`. Steps 04–10 became 05–11, and their outputs were renamed (`08_` reports,
  `11_` table).
  * The ranges are set in `intermediate_profiles` in `main.R`: 3–4 noticeable (the researcher's "few but pronounced"),
    then 5–7, 8–10 and 11–14 (ASSUMED).
  * Each pick needs consistency Moderate or better and a top symptom that no earlier report has.
  * Ordering: the 3–4 profile takes the highest mean burden of its noticeable symptoms; the others take the most
    pronounced top symptom.
  * Step 03 now writes `report_selection_contrasts.csv`, and step 04 writes the combined `report_selection.csv`.
  * Picks: 4 noticeable (top: trouble falling or staying asleep), 7 (trouble concentrating), 9 (overeating),
    14 (sleeping too much; REVIEW).

* 2026-12-03 — Step 04 now picks themed profiles instead of the 5–7 / 8–10 / 11–14 ranges (researcher's request:
  "somatic, blame/shame, and a third that is different").
  * Clusters (`symptom_clusters`, ASSUMED membership): Somatic = items 4–8, 12, 13; Shame / blame = 9, 10; Mood &
    anhedonia = 1–3.
  * Rule: 2–14 noticeable symptoms, consistency Moderate or better, and the top 3 burden symptoms (both, for shame)
    all in the cluster. Among those, the largest gap between the cluster's mean burden and the rest.
  * Qualified: 28 somatic, 3 shame, 1 mood. Picks: somatic (6 noticeable, led by fidgety / restless), shame (8, led by
    let self or family down), mood (13, led by feeling down). The few-but-pronounced pick stays.
* 2026-12-03 — The safety tile shows how many of the 2 suicidality items are above None (`n_safety_active`, step 02).
* 2026-12-03 — Report redesigned to fit one 16:9 screen (338.7 × 190.5 mm), following the dataviz guidance:
  * a header line, then three stat tiles: noticeable symptoms, choice consistency, and suicidality items with a
    Clear / Review chip;
  * one-line short symptom names at 13 pt (`symptom_short_labels`, ASSUMED wording);
  * noticeable and not-noticeable as two separate row groups, labelled "Noticeable" / "Not noticeable";
  * solid hairline grid and reference lines.
  * Colours were validated per panel with the dataviz validator: A orange `#e2601c` above / blue `#257de0` below the
    norms; B violet `#6a4ce2`, with the safety items in the reserved critical red `#dc3c3d`; grey when not noticeable.

* 2026-12-03 — Tiles and footer revised (researcher's comments):
  * tile titles are bold 14 pt;
  * the consistency tile leads with its category, shows the percentage beside it, and shows a five-box scale
    (Very low → Very high) with the participant's category filled;
  * the safety tile is titled "Suicidality items reported as present";
  * panel A's axis reads "less than norm | more than norm";
  * a small supplementary line under the panels gives the raw "None" choices (`n_none`, step 01) and the choices that
    break transitivity (105 − `n_transitive`).
  * The footer needs transitivity before the reports are drawn, so the steps were renumbered:
    * 01 choice prediction; 02 transitive trials (was 09); 03 report metrics; 04–05 selection;
    * 06–08 page parts; 09 render (outputs `09_`); 10 random baseline; 11 table.
  * Report PDFs from the earlier range-based picks were deleted.

* 2026-12-08 — Age and gender added, and the page tidied (researcher's request: "cleaner"). No values,
  cut points, sorting or colours changed.
  * Step 09 joins `gender` and `age` from `data/processed/demographics.csv` (one row per participant).
  * Header right now reads gender · age · session. The Prolific ID is no longer printed on the page
    (researcher's request); it stays in the file names and `09_report_selection_summary.csv`.
  * Consistency tile: one big value (the category); the percentage moved into the sub-line.
  * Footer shortened: "None" chosen and intransitive choices, without the "Supplementary" label.
  * Panel B: the rotated "Noticeable / Not noticeable" strip was removed. The two row-groups keep their gap
    and the grey rows; the subtitle says "grey = not noticeable" when such rows exist. The x-axis title
    (U − τ, before σ) moved into the subtitle.

* 2026-12-08 — **Priority report with credible intervals** (researcher's specification), new steps 12–14.
  The step 09 reports are unchanged and stay medians-only; this report adds intervals, because
  `sigma_joint_icc` has saved 1000 per-subject draws (`draws_individual.rds`) since 2026-12-02.
  * Reads two more files from `sigma_joint_icc/artifacts/`: `draws_individual.rds` and `subject_lookup.csv`
    (extension of the read-only exception, researcher's decision 2026-12-08).
  * `12_compute_priority_intervals.R` → `artifacts/priority_items.rds`. For the 8 selected participants at
    `report_session`, per draw: burden_k = (u_k − tau) / sigma. Per symptom: median, `priority_ci_width` = 90%
    credible interval (equal-tailed quantiles), and P(top `priority_top_n` = 3) = share of draws in which the
    symptom is among the person's 3 highest. PHQ-9 answer to the parent question (split items share it).
  * Flags (interval-based): "CBCU higher" when the whole 90% interval is above None and the PHQ-9 answer is
    ≤ `flag_cbcu_higher_phq_max` = 0; "PHQ-9 higher" when the whole interval is below None and the answer is
    ≥ `flag_phq_higher_phq_min` = 2.
  * `13_define_priority_panels.R`: one row per symptom, sorted by median burden (highest on top), point = median,
    bar = 90% interval, dashed line = None; x axis symmetric about None (PI rule). Beside it, on the same rows:
    P(top 3), PHQ-9 answer (number and wording), flag.
  * `14_render_priority_reports.R` → `output/14_priority_report_<id>.pdf`, `14_priority_reports_combined.pdf`
    (16:9 page; header gender · age · session, no ID on the page; a summary line with PHQ-9 sum, noticeable count
    by median and by whole interval, and consistency; two lines of notes), and `output/14_priority_items.csv`.
  * "Noticeable" here is the median of the per-draw burden, so a borderline symptom can differ from the step 09
    report, which uses median u / median sigma.

## 3. Artifacts

`choice_prediction.csv` (with `n_model_top`), `transitive_trials.csv`, `report_items.rds` (participant × symptom), `report_participants.rds`, `report_selection.csv`.

## 4. Findings

[Left empty until the researcher has read the reports.]
