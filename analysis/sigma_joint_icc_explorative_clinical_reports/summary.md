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

* **Medians, plus a 90% HDI on the symptom panels** (updated 2026-12-08, see the last entry of this section).
  Researcher's decision of 2026-12-03 was medians only, because the joint fit then saved no per-subject draws; the
  refit saves them, so the dots, the "noticeable" rule and the safety check still use medians, and the HDI is a thin
  whisker beside them.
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

* 2026-12-08 — **Reports updated to the three-page layout of `analysis/sigma_single_participant_A`** (researcher's request:
  "update all the clinical reports according to what we have now in the participant A report"). Ported from A's
  steps 09–15 with its wording; no cut point, colour, sorting or consistency category changed. The priority reports
  (steps 16–18) keep their content and were only renumbered. Participants are tagged by the joint fit, as before.
  * **Page 1** (header, tiles, panels A and B; heights 0.7 / 4.3 / 13.5): first tile "Noticeable depression symptoms",
    **x of 9** (the 15 items map to nine symptoms by the number in `item_phq9`; a symptom counts when any of its items
    is above None, `n_active_phq9`, step 03), and one sentence: "None" chosen on n of 105 trials (percent). The x of 15
    count and the global-burden sub-line left the page (`n_active` stays in the summary csv; global burden is on page 3).
    Consistency tile: the percentage at the right and two observed agreements under the scale, as percentages, under
    plain names: **Picks noticeable symptoms** (was presence agreement) and **Picks the stronger symptom** (ranking
    agreement). The safety tile lost its sub-line. The footer line is gone. The panels (step 08) are unchanged, i.e.
    this folder's 2026-12-08 tidy-up stays (not A's older panel layout).
  * **Page 2:** a table of percent chosen per symptom (times chosen ÷ times offered, from the trials alone; "None"
    counts as offered, not chosen; step 03 → step 09) beside the **RT difficulty coupling** (step 10): one dot per trial,
    x = the model's choice entropy H = −Σ p log p over A, B, None (nats; step 01, `artifacts/trial_entropy.csv`, from the
    posterior-median utilities), y = RT on a log axis, with a linear fit of log RT on H and Spearman's rho. ASSUMED[entropy,
    not 1 − max p; `entropy_alt` = 1 − max p is saved in the same file]. No RT cutoff or exclusion. Ticks follow the
    data range, since RTs differ a lot between people.
  * **Page 3:** supplementary table (step 11): the two agreements with counts, transitivity breaks, global burden;
    typical range (25th–75th percentile of the time1 sessions above the floor) and test-retest r with n. The Prolific
    ID is not printed.
  * **New step 06 (agreement):** scoring as in A. A participant's tags are the joint-fit medians (the report's
    tags); norms and test-retest score the study sample with each session's own **separate** fit
    (`analysis/sigma/artifacts/participant_parameters.csv`, new read-only input, as in A), so the two sessions of a
    person are not tied by the joint model. Caveat: the norm tags come from a different model than the participant's.
    Outputs `artifacts/agreement.rds`, `output/06_agreement_norms.csv` (test-retest presence r = .60, n = 116;
    ranking r = .53, n = 136; typical range 94–99% and 87–97%).
  * **Floors (researcher, 2026-12-07 for A; reserved), copied unchanged to `main.R`:** an agreement is shown only with
    ≥ `presence_min_none = 5` None choices and ≥ `presence_min_symptom = 5` symptom choices (presence), or ≥
    `ranking_min_pairs = 10` choices between two noticeable symptoms (ranking). Below a floor the tile says "not
    estimable" and page 3 names the floor. In this selection that applies to presence for 5 of 8 and to ranking for 2
    of 8 reports (people who choose None rarely, or have few or no noticeable symptoms).
  * **Files:** one PDF per participant now has three pages; the combined PDF has 24 pages. Steps renumbered, the
    outputs with them:
    old 06–08 → 07, 08, 12; render 09 → 13; baseline 10 → 14; tiers table 11 → 15; priority 12–14 → 16–18; new 06, 09,
    10, 11. Output prefixes: `13_clinical_report_<id>.pdf`, `13_clinical_reports_combined.pdf`,
    `13_report_selection_summary.csv`, `15_consistency_tiers.{csv,md}`, `18_priority_*`. `show_synthesis` must stay
    FALSE (the synthesis text has no place on the three-page layout).
  * **The selection changed.** The joint fit (`sigma_joint_icc`) was refitted since the last run, and the unchanged
    selection rules now pick different people for two roles: "High burden, high consistency" (6a1081… instead of
    6a119f…) and "Low / mild burden" (65465a… instead of 6673ee…); the other six are unchanged. The four PDFs of the
    two dropped participants (13_ and 18_) were deleted. The Picks list further up describes the earlier run.
  * Stale: nothing. `main.R` was run in full on 2026-12-08 (exit 0); every output above is from that run.

* 2026-12-08 — **90% HDI on the clinical report** (researcher's request: "a gentle 90% HDI taken from the posteriors").
  * **New step `07_compute_burden_hdi.R`** → `artifacts/report_item_hdi.rds`, `output/07_burden_hdi.csv`. For each of
    the 8 selected participants and each symptom, per draw of `draws_individual.rds` (1000 thinned draws, read only,
    as in the priority report): burden = (u_k − tau) / sigma. The HDI is the shortest single interval holding
    `hdi_width` = 0.90 of the draws (new value in `main.R`). Panel A's HDI is the same interval mapped to z with that
    symptom's population mean and SD (a straight-line map, so it stays the HDI).
  * **Panels (step 09):** a thin grey whisker with end ticks, drawn over the stem and under the dot, on both A and B; the
    dot stays the posterior median (ratio of medians, as before). In A the whisker is cut at the ±3 axis like the dot.
    A caption under the panels says what the whisker is. Nothing else on the page changed: "noticeable", the tiles,
    the sorting and the colours still use medians.
  * **Check in the code:** every plotted dot lies inside its own HDI (it did, for all 8 × 15), which also confirms the
    draws belong to the right participant.
  * **Steps renumbered:** everything from the old 07 on moved up by one (banner 08, panels 09, page-2 table 10, RT 11,
    supplement 12, synthesis 13, render 14, baseline 15, tiers table 16, priority 17–19). Outputs with them:
    `14_clinical_report_<id>.pdf`, `14_clinical_reports_combined.pdf`, `14_report_selection_summary.csv`,
    `16_consistency_tiers.{csv,md}`, `19_priority_*`; the old `13_`, `15_` and `18_` outputs were deleted. The
    numbers in the 2026-12-08 entry above are the pre-renumbering ones.
  * **Not changed:** the priority report keeps its own 90% interval, which is equal-tailed (quantiles), not an HDI; the
    two can differ slightly for skewed posteriors. The consistency percentage, the agreements and the percent-chosen
    table are not posterior quantities of one symptom and carry no interval. `analysis/sigma_joint_icc` (v1–v3 drafts)
    was not touched.
  * Stale: nothing. `main.R` was run in full on 2026-12-08 after this change (exit 0).

* 2026-12-08 — **Wording of the ranking agreement** (researcher's request, after reading page 3). "Picks the stronger
  symptom" is now **"Picks more burdening symptom"** on the tile and in the table; on page 3 it carries a grey second line
  "in trials where two noticeable symptoms were offered", and "Picks noticeable symptoms" carries one too ("a noticeable
  symptom is chosen, or None when neither offered symptom is noticeable"). Below the floor the table now shows the trial
  count: "not estimable (6 trials)". The measure and the floor (`ranking_min_pairs` = 10) are unchanged.
  `sigma_single_participant_A` still has the old name. `main.R` run again (exit 0).

* 2026-12-08 — **Four-page redesign** (researcher's decisions after a discussion of six proposals; then two independent
  design reviews, one visual and one clinical, a round of fixes, and a second review).
  * **Decisions (reserved values in `main.R`):**
    * Noticeable suicidal ideation: Yes/No by the panel median rule.
    * Its credibility comes from the posterior probability that 9a or 9b is above None. A Yes is High at
      ≥ `si_prob_high` = 0.90, a No is High at ≤ `si_prob_low` = 0.10, and anything else is Low. It is capped at Low
      when consistency is in `si_cap_tiers` = Low / Very low (new step 08).
    * PHQ-9 agreement only on the PHQ-9 page.
    * Overall burden shows the label plus its percentile in the sample (step 03, `burden_pct`).
    * Response time by trial with four kinds of trial (step 13).
    * PHQ-9 severity bands 5/10/15/20, from Kroenke, Spitzer & Williams (2001), J Gen Intern Med 16(9):606–613
      (`phq9_severity_*`). Item 9 counts as reported at ≥ `phq9_item9_present_min` = 1.
  * **Pages:**
    1. CBCU report: three tiles and panels A/B with soft 90% HDI bands.
    2. CBCU details: percent-picked table, response time by trial, and the supplementary table, which now holds the
       typical range of transitivity breaks and of −τ, and P(9a or 9b above None).
    3. PHQ-9: total and band, item 9 with its CBCU agreement, and the nine questions with their CBCU items.
    4. How to read the CBCU report: a miniature of the participant's page 1 with numbered callouts, the texts in
       step 17, and every cut-off read from `main.R`.
  * **Step 02** now traces back the best ranking and writes `artifacts/trial_transitivity.csv`, marking for each trial
    whether it fits that ranking. ASSUMED[ties: the first best ranking found]. The count is unchanged.
  * **From the reviews:**
    * Suicidality chips: red "Ask about it" for Yes, and a neutral outline "Not indicated by task" for No. There is no
      green "Clear", because a choice task cannot rule out risk. Page 3's chip is red when either measure flags item 9,
      and a disagreement is printed in red.
    * Plain-language panel titles. The formulas are on page 4 only.
    * Not-estimable values say why, quietly ("too few trials (6)").
    * One type scale and grid on all pages, a 9-dot symptom strip, page numbers, chevrons where a band runs past ±3 SD,
      and true minus signs.
  * **Amber caution:** "Inconsistent answers: read every estimate as provisional" on pages 1–2 when consistency is in
    `si_cap_tiers`. This reuses the researcher's cap tiers and is to be confirmed by the researcher.
  * **Bug found by the review and fixed:** in the response-time panel `1 + !fits + 2 * none` parsed as `1 + !(...)`, so
    "None" trials were drawn as symptom choices. It now uses `case_when`, with a check that the hollow-dot count
    equals the "None" count.
  * **Files:** steps renumbered: new 08 (suicidality), 09 (page elements), 17 (explanation texts); render is now 19;
    tiers 21; priority 22–24. Outputs: `19_clinical_report_<id>.pdf` (4 pages), `19_clinical_reports_combined.pdf`
    (32 pages), `19_report_selection_summary.csv`, `08_suicidality.csv`, `21_*`, `24_*`. The old 13_/14_/15_/16_/17_/18_/
    19_/22_ outputs were deleted. `trial_entropy.csv` (step 01) is no longer used by the reports.
  * **Second review round:**
    * Panel B has no x title, and its 0 tick reads "None".
    * Pages 1–3 share the "not estimable" and credibility wording (`presence_missing_text()` and `credibility_text()` in
      step 09). An all-"None" responder now reads "too few symptom choices" instead of "too few None".
    * Page-4 callout badges are placed per region. The supplementary table's last column is "Retest r (n)".
    * Page 3 has a red key dot, and its credibility now gives its reason.
    * Chevrons are larger, with a "‹ ›" footnote. The page-2 table is called "Percent picked per symptom".
  * **Third round (researcher's comments on the rendered reports, same day):**
    * Page 1 now has four tiles.
      * Noticeable symptoms: x of 9, with no dot strip, and a row giving task items above "None", x of 15.
      * Overall burden, a new tile: its label, its percentile among participants, the "None" choices, and their
        percentile (`none_pct`, step 03, same `percent_rank` as `burden_pct`).
      * Choice consistency: the mean choice probability at the size of the category, and one row only, "Choices
        inconsistent with burden". These are the trials that break the person's own best ranking (step 02), which
        are orange in the response-time plot; the legend now uses the same words.
      * Suicidal ideation: Yes (red) or No, credibility (High or Low, no reason text) and times picked. There is no
        chip.
    * Page 2:
      * The percent-picked rows are spaced like page 1.
      * The supplementary table now holds the specific estimates. "None" inconsistencies is 100% minus the
        agreement with the noticeable split, so the value matches its name; its typical range is inverted the same
        way. Symptom discrimination is the old "more burdening symptom" agreement.
    * Page 3:
      * The total tile shows the sum score with its band and the cut-offs; the scale strip is gone.
      * There is no chip on the item-9 tile.
      * Each question shows its four answer options with the chosen one filled, then its CBCU items with their burden
        (u−τ)/σ. Rows are sorted by the highest CBCU burden.
    * Page 4 is the same in every report: a blank page-1 template with grey placeholders, no participant's answers and
      no header details. Seven callouts. The tile outlines come from the tile layout (`banner_x0`/`banner_x1`,
      step 09).
* 2026-12-08 — **Five-page layout and the model-based consistency row** (researcher's 24 points, gathered and then
  approved in one go). "Choice inconsistencies with burden structure" was the share of trials that break the best
  single ranking (step 02, no model). It is now the share the model did not predict: the chosen option did not
  have the highest posterior-median utility (step 01, `model_right`; 1 − `n_model_top`/105). Orange means the same
  in both page-2 plots. The model-free count stays, smaller, as "Choices that violate transitivity". By definition
  it is never higher than the model-based share, which holds on all 185 session-1 participants.
  * **Pages:**
    1. CBCU Depression Symptom Profile
    2. CBCU Trial by Trial
    3. CBCU Depression Profile Details
    4. PHQ-9 Depression Questionnaire
    5. How to Read the CBCU Report
  * **Step 14 (new):** model prediction per trial. Dots sit in a "Model right" or "Model wrong" lane; a faint line
    shows the probability of the chosen option, with chance (1/3) dashed. It shares the trial axis and legend with
    the response-time plot (step 13). Steps 14–24 became 15–25, and their outputs `20_*`, `22_*`, `25_*`.
  * **Page 1:**
    * Three cards with visible rounded borders and no clipping.
    * Depression burden merges the old symptoms and burden tiles. It shows two equal headline values, x of 9 and the
      burden label with its percentile, and one row: "No burden indicated: n of 105 trials".
    * Choice consistency: the caption reads "mean choice predictability", plus the model-based row and the small
      transitivity line.
    * Suicidal ideation: "items above no burden" (0–2) beside Yes/No, and a red accent bar on Yes.
    * Panel titles lose the letters A and B. New subtitles. The 0 tick of Personal burden reads "No burden".
    * Header: gender, age and session as a labelled block.
    * Removed: the "None" percentile (`none_pct`), and "task items above None", which moved to page 3.
  * **Page 3:** the old supplementary table is now "Choice consistency details", restricted to consistency.
    * Rows: the total, then its two kinds, then transitivity.
    * The two kinds are wrong side of "no burden" (100% minus the noticeable-split agreement) and wrong order of two
      noticeable symptoms (100% minus the ranking agreement). They add up to the total exactly, since they use the
      same medians; step 20 checks this with `stopifnot`.
    * The overall-burden and suicidal-ideation rows were removed.
  * **Page 4:**
    * The item-9 card is gone, so the PHQ-9 vs CBCU agreement line is no longer shown. `phq9_item9_present_min` is
      kept but unused.
    * CBCU dots are black (red for a noticeable suicidality item), with a legend in the column header.
    * The column header reads "Personal burden (vs no burden = 0)".
  * **Page 5:** six callouts; texts updated in step 18.
  * **Design review (UI/UX subagent with the design-critique, dataviz and accessibility skills). Adopted:**
    * The page-2 trial axes are aligned again: the "chance" label had widened the lower plot's x range.
    * The burden caption says "task scale".
    * Grey "not noticeable" marks changed from #c4c4c4 to #949494 (3:1 contrast).
    * Likert labels are 7.5 pt in #595959. Not-estimable values on page 3 are grey.
    * The PHQ band caption no longer collides with the band.
    * Callout 5 on page 5 moved outside the panel, and page 4 shows the amber caution.
  * **Still open, for the researcher (reserved values, not implemented):**
    * (a) A rule for participants who rarely choose "None": a caution and a credibility cap? For example, 6a1081 chose
      "None" 0 times, yet its suicidality reads "Yes · High".
    * (b) An all-"None" responder (65465a) shows "Very high" consistency. Should it read "Not assessable"?
    * (c) Confirm the amber caution. Answered later the same day: dropped (see below).
* 2026-12-08 — **New selection, named reports, and later layout tweaks** (researcher, in conversation).
  * **Selection (steps 04–05) is now a burden × consistency grid.**
    * For each burden level (`burden_labels`), the top consistency tier present supplies two reports:
      * one most physical: the highest mean burden of `report_theme_items$physical` minus `$self`;
      * one most self-blame or mood: the lowest of the same difference.
    * One more report per level is the least consistent participant (lowest `choice_prediction`).
    * Special case (researcher): 9 of 9 PHQ-9 symptoms noticeable, PHQ-9 ≥ `phq9_severity_breaks[4]`, lowest
      predictability. This is 60b932 (PHQ 16, predictability 55%, Very low).
    * `ASSUMED[the theme items in main.R and the "top tier present" rule]`.
  * **File names** carry the profile: `NN_<burden>-burden_<consistency>-consistency[_A/B]`, numbered by burden level,
    for example `01_minimal-burden_very-high-consistency_A`. A letter is added when two reports share a burden and
    consistency. 16 reports.
  * **Page 1:**
    * Burden label first, x of 9 second.
    * The caption is "Nth percentile among participants".
    * One sentence: "Burden indicated on **n of 105 trials**", meaning trials where a symptom was picked rather
      than "None". It was "No burden indicated", the count of "None" picks.
    * Captions are 10 pt, and the card hairline is lower.
    * The two consistency rows are one style.
    * Suicidal ideation: plain Yes/No, with no red and no accent bar. The caption reads "noticeable suicidal
      ideation symptoms".
    * A red-to-green tint on the consistency scale was tried and reverted: it stays black and white.
    * The footnote is shorter.
  * **Page 2:**
    * Model prediction is on top and response time below, at equal heights with a rule between them.
    * One prediction lane: violet means correct, red-orange (`miss` #dd4b26, more reddish than `above`) means
      incorrect. The pair was validated with the dataviz checker.
    * The 1/3 tick reads "chance level".
    * The response-time axis is in real seconds on log spacing.
    * The key is its own boxed row beside the "Model prediction" title. Its columns are "Correct" and "Incorrect";
      its rows are "Symptom picked" and "None" picked. The explanatory subtitle is gone.
  * **Page 4:**
    * The PHQ-9 total card is narrower (0.90 canvas units).
    * CBCU dots are black (noticeable) or hollow (not noticeable), with no red for the suicidality items.
    * The key is stacked at the right of the card row.
  * **The amber caution chip was dropped** (researcher: too dramatic). The page-1 scale carries the level.
    `si_cap_tiers` still caps the suicidality credibility.

## 3. Artifacts

`choice_prediction.csv` (with `n_model_top`), `trial_entropy.csv` (per trial, report session: `p_chosen`, `model_right`, entropy; read by the page-2 plots), `transitive_trials.csv`, `trial_transitivity.csv` (per trial: fits the best ranking, chose None, RT), `report_items.rds` (participant × symptom, with `pct_chosen`), `report_item_hdi.rds` (selected participants × symptom, burden and z HDI), `report_participants.rds` (with `n_active_phq9`, `burden_pct`), `report_suicidality.rds` (Yes/No, P above None, credibility), `agreement.rds`, `report_selection.csv`.

## 4. Findings

[Left empty until the researcher has read the reports.]
