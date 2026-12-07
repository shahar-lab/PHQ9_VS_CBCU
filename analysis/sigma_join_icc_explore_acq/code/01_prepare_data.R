#### PREPARE DATA: CBCU BURDEN MAPPED TO THE 9 PHQ-9 QUESTIONS ####
# reads:  analysis/sigma_joint_icc/artifacts/participant_parameters.csv, item_lookup.csv
# writes: artifacts/df_long.rds, output/01_dual_endorsement_counts.csv
#
# Burden of CBCU item k:  B[i,k] = (u_k - tau) / sigma   (before sigma; u and tau share the logit scale)
# PHQ-9 question j:       B_phq9[i,j] = max over the CBCU items under question j (2a/2b -> 2, ...)
# Dual-endorsement flag:  how many of the 3 opposing pairs have both items above burden_threshold

df_estimates <- read_csv(fit_estimates_path, show_col_types = FALSE) |>
  filter(!is.na(phq9_sum))
df_items <- read_csv(item_lookup_path, show_col_types = FALSE) |>
  mutate(item_phq9     = as.character(item_phq9),
         phq9_question = as.integer(str_extract(item_phq9, "^\\d+")))

message("Participant-sessions with PHQ-9: ", nrow(df_estimates),
        " | participants: ", n_distinct(df_estimates$prolific_id))

# One row per participant x session x CBCU item
df_burden <- df_estimates |>
  pivot_longer(all_of(paste0("u_", 1:n_items)), names_to = "item_number",
               names_prefix = "u_", values_to = "u") |>
  mutate(item_number = as.integer(item_number),
         burden      = (u - tau) / sigma) |>
  left_join(df_items, by = "item_number") |>
  select(prolific_id, time, item_number, item_phq9, phq9_question, burden)

stopifnot(!anyNA(df_burden$phq9_question))

# Dual-endorsement flag per participant-session
df_pairs <- enframe(opposing_pairs, name = "pair", value = "item_phq9") |>
  unnest(item_phq9)

df_dual <- df_burden |>
  inner_join(df_pairs, by = "item_phq9") |>
  group_by(prolific_id, time, pair) |>
  summarise(both_endorsed = all(burden > burden_threshold), .groups = "drop") |>
  group_by(prolific_id, time) |>
  summarise(n_dual_endorsed = sum(both_endorsed), .groups = "drop")

df_dual_counts <- df_dual |>
  count(time, n_dual_endorsed, name = "n_participants") |>
  complete(time, n_dual_endorsed = 0:length(opposing_pairs), fill = list(n_participants = 0))
write_csv(df_dual_counts, file.path(output_dir, "01_dual_endorsement_counts.csv"))

# One row per participant x session x PHQ-9 question: max burden and the Likert answer
df_phq9_answers <- df_estimates |>
  select(prolific_id, time, all_of(paste0("phq9_", phq9_questions))) |>
  pivot_longer(-c(prolific_id, time), names_to = "phq9_question",
               names_prefix = "phq9_", values_to = "phq_item") |>
  mutate(phq9_question = as.integer(phq9_question))

df_long <- df_burden |>
  group_by(prolific_id, time, phq9_question) |>
  summarise(B_phq9 = max(burden), n_cbcu_items = n(), .groups = "drop") |>
  inner_join(df_phq9_answers, by = c("prolific_id", "time", "phq9_question")) |>
  left_join(df_dual, by = c("prolific_id", "time")) |>
  filter(!is.na(phq_item)) |>
  # brms cumulative() needs an ordered factor (or integers from 1); gaussian uses phq_item as is
  mutate(phq_item_ord = factor(phq_item, levels = 0:3, ordered = TRUE))

stopifnot(all(df_long$phq_item %in% 0:3), nrow(df_long) <= nrow(df_estimates) * length(phq9_questions))
message("Rows in df_long: ", nrow(df_long), " (", nrow(df_estimates), " participant-sessions x 9 questions)")

saveRDS(df_long, file.path(artifacts_dir, "df_long.rds"))
