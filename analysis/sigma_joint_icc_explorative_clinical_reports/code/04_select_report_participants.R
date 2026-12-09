#### SELECT THE PARTICIPANTS TO REPORT: ONE GRID OF BURDEN x CONSISTENCY ####
# reads:  artifacts/report_participants.rds, artifacts/report_items.rds
# writes: artifacts/report_selection_contrasts.csv
#
# Researcher's request, 2026-12-08: for each overall-burden level (Minimal ... Severe), three reports:
#   two very consistent ones with different symptom profiles, one leading with physical symptoms and one with
#   mood / self-blame symptoms (report_theme_items, main.R), and one very inconsistent one. Uses report_ids from
#   main.R instead, when it is set.
# ASSUMED[very consistent = the highest consistency tier present at that level, Very high where possible;
#   very inconsistent = the lowest mean choice predictability at that level; theme score = mean burden of the
#   theme's items minus the mean of the other theme's items, highest picked].

df_report_participants <- readRDS(file.path(artifacts_dir, "report_participants.rds"))
df_report_items        <- readRDS(file.path(artifacts_dir, "report_items.rds"))

theme_mean  <- \(items) df_report_items |> filter(item_number %in% items) |>
  summarise(m = mean(burden), .by = prolific_id)
df_theme <- full_join(rename(theme_mean(report_theme_items$physical), physical = m),
                      rename(theme_mean(report_theme_items$self), self = m), by = "prolific_id") |>
  mutate(physical_lead = physical - self)
pool <- left_join(df_report_participants, df_theme, by = "prolific_id")

pick_level <- function(level) {
  at_level <- filter(pool, burden_label == level)
  top_tier <- consistency_labels[consistency_labels %in% at_level$consistency_tier][1]   # labels run Very high -> Very low
  steady   <- filter(at_level, consistency_tier == top_tier)
  # (pick_ names: "physical" and "self" are also columns, which filter() would read first)
  pick_physical <- slice_max(steady, physical_lead, n = 1, with_ties = FALSE) |> mutate(role = "Consistent, physical symptoms lead")
  pick_self     <- steady |> filter(prolific_id != pick_physical$prolific_id) |>
    slice_min(physical_lead, n = 1, with_ties = FALSE) |> mutate(role = "Consistent, mood / self-blame symptoms lead")
  pick_shaky    <- at_level |> filter(!prolific_id %in% c(pick_physical$prolific_id, pick_self$prolific_id)) |>
    slice_min(choice_prediction, n = 1, with_ties = FALSE) |> mutate(role = "Least consistent at this burden")
  bind_rows(pick_physical, pick_self, pick_shaky)
}

df_selection <- if (!is.null(report_ids)) {
  df_report_participants |> filter(prolific_id %in% report_ids) |> mutate(role = "Chosen by the researcher")
} else {
  map(burden_labels, pick_level) |> list_rbind()
}
stopifnot(!anyDuplicated(df_selection$prolific_id))

df_selection <- df_selection |>
  select(prolific_id, time, role, n_active, n_active_phq9, minus_tau, burden_label, choice_prediction, consistency_tier, safety_status)
print(df_selection, width = Inf)
write_csv(df_selection, file.path(artifacts_dir, "report_selection_contrasts.csv"))
