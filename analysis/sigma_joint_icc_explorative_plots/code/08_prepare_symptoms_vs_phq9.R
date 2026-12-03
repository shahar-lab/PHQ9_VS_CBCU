#### PREPARE: SYMPTOM UTILITIES RELATIVE TO TAU, WITH PHQ-9 ####
# reads:  analysis/sigma_joint_icc/artifacts/participant_parameters.csv,
#         analysis/sigma_joint_icc/artifacts/item_lookup.csv
#         data/processed/cbcu.csv, artifacts/choice_measures_by_participant_session.csv
# writes: artifacts/08_symptom_count.rds, artifacts/08_symptom_items.rds, artifacts/08_rt_prediction.rds
#
# "Above tau" = posterior-median u above tau (None) for that participant-session; the same
# with or without dividing by sigma (sigma > 0).
# symptom_count: one row per participant-session, number of the 15 symptoms above tau.
# symptom_items: one row per participant-session-item, with the PHQ-9 answer (0-3) to the
#   item's parent question (split items 2a/2b, ... share it) and (u - tau) / sigma.

df_estimates <- read_csv(fit_estimates_path, show_col_types = FALSE) |>
  filter(!is.na(phq9_sum))
df_items     <- read_csv(file.path(dirname(fit_estimates_path), "item_lookup.csv"), show_col_types = FALSE) |>
  mutate(phq9_question = as.integer(str_extract(item_phq9, "^\\d+")))

# Count per participant-session
u_matrix <- as.matrix(df_estimates[, paste0("u_", 1:n_items)])
df_symptom_count <- df_estimates |>
  mutate(n_above_tau = rowSums(u_matrix > tau)) |>
  select(prolific_id, time, phq9_sum, n_above_tau)

# One row per participant-session-item
df_phq9_long <- df_estimates |>
  pivot_longer(paste0("phq9_", 1:9), names_to = "phq9_question", names_prefix = "phq9_",
               values_to = "phq9_response", names_transform = as.integer) |>
  select(prolific_id, time, phq9_question, phq9_response)

df_symptom_items <- df_estimates |>
  pivot_longer(all_of(paste0("u_", 1:n_items)), names_to = "item_number", names_prefix = "u_",
               values_to = "u", names_transform = as.integer) |>
  left_join(df_items |> select(item_number, phq9_question), by = "item_number") |>
  left_join(df_phq9_long, by = c("prolific_id", "time", "phq9_question")) |>
  filter(!is.na(phq9_response)) |>
  mutate(u_minus_tau_before_sigma = (u - tau) / sigma,
         above_tau = factor(if_else(u > tau, "Above tau", "Below tau"), levels = c("Below tau", "Above tau"))) |>
  select(prolific_id, time, item_number, phq9_question, phq9_response, u, tau, sigma,
         u_minus_tau_before_sigma, above_tau)

message("Participant-sessions: ", nrow(df_symptom_count),
        " | participant-session-items: ", nrow(df_symptom_items))

# Mean RT (all trials, no RT cutoff: RT is exploratory) with mean choice prediction (step 02)
df_rt_prediction <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE) |>
  group_by(prolific_id, time) |>
  summarise(mean_rt_s = mean(rt) / 1000, .groups = "drop") |>
  inner_join(read_csv(file.path(artifacts_dir, "choice_measures_by_participant_session.csv"),
                      show_col_types = FALSE) |> select(prolific_id, time, cp_all),
             by = c("prolific_id", "time"))
stopifnot(!anyNA(df_rt_prediction$cp_all))

saveRDS(df_symptom_count, file.path(artifacts_dir, "08_symptom_count.rds"))
saveRDS(df_symptom_items, file.path(artifacts_dir, "08_symptom_items.rds"))
saveRDS(df_rt_prediction, file.path(artifacts_dir, "08_rt_prediction.rds"))
