#### ADD THE INCONSISTENT HIGH-BURDEN CASE AND NAME THE REPORTS ####
# reads:  artifacts/report_participants.rds, artifacts/report_selection_contrasts.csv, data/processed/phq.csv
# writes: artifacts/report_selection.csv (the burden x consistency grid of step 04, plus the case added here,
#         each with report_tag, the name of its report file)
#
# Researcher's request, 2026-12-08: (1) one participant with all nine symptoms noticeable and a high PHQ-9 but
# completely inconsistent choices. ASSUMED[high PHQ-9 = at least the lower edge of "Moderately severe"
# (phq9_severity_breaks); completely inconsistent = the lowest mean choice predictability among them]. When that
# person is already in the grid, the grid entry gets the extra role and nobody is added.
# (2) Report files named by burden and consistency, numbered in burden order (Minimal first), with A, B, C only
# when two or more reports share both, e.g. 01_minimal-burden_very-high-consistency_A.

df_report_participants <- readRDS(file.path(artifacts_dir, "report_participants.rds"))
df_contrasts           <- read_csv(file.path(artifacts_dir, "report_selection_contrasts.csv"), show_col_types = FALSE)
df_phq_sum             <- read_csv(file.path(data_path, "phq.csv"), show_col_types = FALSE) |>
  filter(time == report_session) |> select(prolific_id, phq9_sum)

special_role <- "All nine symptoms, high PHQ-9, very inconsistent"
special <- df_report_participants |>
  left_join(df_phq_sum, by = "prolific_id") |>
  filter(n_active_phq9 == 9, phq9_sum >= phq9_severity_breaks[4]) |>
  slice_min(choice_prediction, n = 1, with_ties = FALSE) |>
  mutate(role = special_role)
stopifnot(nrow(special) == 1)
message(sprintf("%s: %s (PHQ-9 %d, predictability %.2f, %s)", special_role, special$prolific_id,
                special$phq9_sum, special$choice_prediction, special$consistency_tier))

df_selection <- if (!is.null(report_ids)) df_contrasts else if (special$prolific_id %in% df_contrasts$prolific_id) {
  mutate(df_contrasts, role = if_else(prolific_id == special$prolific_id, paste(role, "·", special_role), role))
} else {
  bind_rows(df_contrasts, select(special, any_of(names(df_contrasts))))
}

slug <- \(s) str_replace_all(str_to_lower(s), " ", "-")
df_selection <- df_selection |>
  mutate(level = match(burden_label, burden_labels), order_in_level = row_number(), .by = burden_label) |>
  arrange(level, order_in_level) |>
  mutate(combo  = paste0(slug(burden_label), "-burden_", slug(consistency_tier), "-consistency")) |>
  mutate(letter = if (n() > 1) LETTERS[row_number()] else "", .by = combo) |>
  mutate(report_tag = paste0(sprintf("%02d_", row_number()), combo, if_else(letter == "", "", paste0("_", letter)))) |>
  select(-level, -order_in_level, -combo, -letter)
stopifnot(!anyDuplicated(df_selection$report_tag))
print(select(df_selection, report_tag, prolific_id, role), width = Inf)
write_csv(df_selection, file.path(artifacts_dir, "report_selection.csv"))
