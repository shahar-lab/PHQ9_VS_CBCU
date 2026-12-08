#### NOTICEABLE SUICIDAL IDEATION: YES / NO AND ITS CREDIBILITY ####
# reads:  analysis/sigma_joint_icc/artifacts/draws_individual.rds, subject_lookup.csv;
#         artifacts/report_participants.rds, artifacts/report_items.rds, artifacts/report_selection.csv
# writes: artifacts/report_suicidality.rds, output/08_suicidality.csv
#
# Researcher's decision, 2026-12-08 (rule and cut-offs in main.R):
#   Yes / No      = either suicidality item (9a, 9b) is noticeable: the same median rule as the panels and
#                   the earlier safety status, so the tile never contradicts panel B.
#   p_above_none  = share of posterior draws in which at least one of the two items is above None.
#   credibility   = "High" for a Yes with p_above_none >= si_prob_high, or a No with p_above_none <= si_prob_low;
#                   otherwise "Low". Capped at "Low" when choice consistency is in si_cap_tiers, because a
#                   near-random responder's answer means little.
# Also the raw choices: how often 9a or 9b was chosen, of the times they were offered (28 = 2 x 14).

df_selection      <- read_csv(file.path(artifacts_dir, "report_selection.csv"), show_col_types = FALSE)
df_subject_lookup <- read_csv(subject_lookup_path, show_col_types = FALSE)
df_participants   <- readRDS(file.path(artifacts_dir, "report_participants.rds"))
df_report_items   <- readRDS(file.path(artifacts_dir, "report_items.rds"))
draws             <- unclass(as_draws_matrix(readRDS(draws_individual_path)))  # plain matrix, draws x variables
session_index     <- match(report_session, c("time1", "time2"))                # j in the .stan

p_safety_above_none <- function(id) {
  s     <- df_subject_lookup$subject[df_subject_lookup$prolific_id == id]
  sigma <- draws[, sprintf("sigma_subject_per_session[%d,%d]", s, session_index)]
  u     <- draws[, sprintf("u_subject_per_session[%d,%d,%d]", s, session_index, c(safety_items, n_items + 1))]
  burden <- (u[, seq_along(safety_items)] - u[, length(safety_items) + 1]) / as.vector(sigma)   # None is last
  mean(apply(burden > burden_threshold, 1, any))
}

df_safety_choices <- df_report_items |>
  filter(safety_item) |>
  group_by(prolific_id) |>
  summarise(si_n_chosen = sum(n_chosen), si_n_offered = sum(n_offered), .groups = "drop")

df_suicidality <- df_participants |>
  filter(prolific_id %in% df_selection$prolific_id) |>
  select(prolific_id, n_safety_active, consistency_tier) |>
  mutate(si_noticeable    = n_safety_active > 0,
         si_p_above_none  = map_dbl(prolific_id, p_safety_above_none),
         si_clear_by_post = if_else(si_noticeable, si_p_above_none >= si_prob_high, si_p_above_none <= si_prob_low),
         si_capped        = consistency_tier %in% si_cap_tiers,
         si_credibility   = if_else(si_clear_by_post & !si_capped, "High", "Low")) |>
  left_join(df_safety_choices, by = "prolific_id")
stopifnot(nrow(df_suicidality) == nrow(df_selection), !anyNA(df_suicidality))

print(select(df_suicidality, prolific_id, si_noticeable, si_p_above_none, consistency_tier, si_credibility, si_n_chosen))
saveRDS(df_suicidality, file.path(artifacts_dir, "report_suicidality.rds"))
df_suicidality |>
  mutate(si_p_above_none = round(si_p_above_none, 3)) |>
  write_csv(file.path(output_dir, "08_suicidality.csv"))
