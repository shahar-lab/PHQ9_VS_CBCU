#### PREPARE: THE TWO POLES OF EACH BIPOLAR PHQ-9 QUESTION ####
# reads:  artifacts/08_symptom_items.rds, artifacts/choice_measures_by_participant_session.csv,
#         analysis/sigma_joint_icc/artifacts/item_lookup.csv
# writes: artifacts/10_polar_items.rds, artifacts/10_polar_differences.rds, output/10_polar_patterns.csv
#
# PHQ-9 questions 3 (sleep), 5 (appetite) and 8 (psychomotor) each ask about two opposite
# symptoms in one rating; the CBCU offers them as two items (a, b).
# polar_items:       one row per participant-session-pole, (u - tau) / sigma and the PHQ-9 answer.
# polar_differences: one row per participant-session-question, (u_a - u_b) / sigma.
# polar_patterns:    participant-sessions by answer: neither / a only / b only / both above tau.

polar_questions <- c(3, 5, 8)

df_items  <- read_csv(file.path(dirname(fit_estimates_path), "item_lookup.csv"), show_col_types = FALSE)
# ASSUMED[panel titles]: short names for the item texts (8a/8b are too long for a strip)
df_labels <- tribble(
  ~phq9_question, ~panel_label,
  3, "Q3 Sleep\na: trouble falling/staying asleep\nb: sleeping too much",
  5, "Q5 Appetite\na: poor appetite\nb: overeating",
  8, "Q8 Psychomotor\na: moving or speaking slowly\nb: fidgety or restless"
) |>
  mutate(panel_label = factor(panel_label, levels = panel_label))

# Consistency filter: participants whose time1 mean choice prediction (cp_all, step 02) is
# High or above; both their sessions are kept
kept_ids <- read_csv(file.path(artifacts_dir, "choice_measures_by_participant_session.csv"),
                     show_col_types = FALSE) |>
  filter(time == consistency_session, cp_all >= consistency_cutoff) |>
  pull(prolific_id)
message(sprintf("Consistency filter: %d participants with %s choice prediction >= %.0f%%",
                length(kept_ids), consistency_session, 100 * consistency_cutoff))

df_polar <- readRDS(file.path(artifacts_dir, "08_symptom_items.rds")) |>
  filter(phq9_question %in% polar_questions, prolific_id %in% kept_ids) |>
  left_join(df_items |> select(item_number, item_phq9), by = "item_number") |>
  mutate(pole = str_extract(item_phq9, "[ab]$")) |>
  left_join(df_labels, by = "phq9_question")

# a minus b, before sigma; tau cancels
df_polar_wide <- df_polar |>
  select(prolific_id, time, phq9_question, panel_label, phq9_response, sigma, pole, u, above_tau) |>
  pivot_wider(names_from = pole, values_from = c(u, above_tau))
df_polar_diff <- df_polar_wide |>
  mutate(u_diff_before_sigma = (u_a - u_b) / sigma) |>
  select(prolific_id, time, phq9_question, panel_label, phq9_response, u_diff_before_sigma)
stopifnot(!anyNA(df_polar_diff$u_diff_before_sigma))

df_pattern <- df_polar_wide |>
  mutate(pattern = case_when(above_tau_a == "Above tau" & above_tau_b == "Above tau" ~ "both",
                             above_tau_a == "Above tau" ~ "a only", above_tau_b == "Above tau" ~ "b only",
                             .default = "neither")) |>
  count(phq9_question, phq9_response, pattern) |>
  pivot_wider(names_from = pattern, values_from = n, values_fill = 0) |>
  select(phq9_question, phq9_response, neither, `a only`, `b only`, both)
print(df_pattern, n = Inf)

saveRDS(df_polar, file.path(artifacts_dir, "10_polar_items.rds"))
saveRDS(df_polar_diff, file.path(artifacts_dir, "10_polar_differences.rds"))
write_csv(df_pattern, file.path(output_dir, "10_polar_patterns.csv"))
