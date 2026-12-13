#### PARTICIPANT TABLE: POSTERIOR MEDIANS + PHQ-9 ####
# reads: artifacts/summary_individual.rds, artifacts/subject_lookup.csv, data/processed/phq.csv
# writes: artifacts/participant_parameters.csv
#
# One row per participant per session: sigma, u_std_1..u_std_15 and tau_std (= u_std_16, None).
# Utilities are BEFORE sigma, and sum to zero over the 16 utilities:
#   u_std_subject_per_session[i, j, k] = old u_subject_per_session[i, j, k] / sigma_subject_per_session[i, j]
# PHQ-9 joined as in sigma_joint_icc step 07.

summary_individual <- readRDS(file.path(artifacts_dir, "summary_individual.rds"))
df_subject_lookup  <- read_csv(file.path(artifacts_dir, "subject_lookup.csv"), show_col_types = FALSE)
# 185 x 2

df_phq9 <- read_csv(file.path(data_path, "phq.csv"), show_col_types = FALSE) |>
  select(prolific_id, time, phq9_sum, phq9_1:phq9_9)
# 370 x 12 (185 people x 2 sessions)

# sigma_subject_per_session[i,j] or u_std_subject_per_session[i,j,k]
index_pattern <- "^(\\w+)\\[(\\d+),(\\d+)(?:,(\\d+))?\\]$"

df_medians <- summary_individual |>
  filter(str_starts(variable, "sigma_subject_per_session\\[|u_std_subject_per_session\\[")) |>
  mutate(
    idx       = str_match(variable, index_pattern),
    parameter = idx[, 2],
    subject   = as.integer(idx[, 3]),
    session   = as.integer(idx[, 4]),
    k         = as.integer(idx[, 5]),
    column    = case_when(
      parameter == "sigma_subject_per_session" ~ "sigma",
      k == none_index                          ~ "tau_std",
      .default                                 = paste0("u_std_", k)
    )
  ) |>
  select(subject, session, column, median)
# 6290 x 4 (370 sigma + 5920 u_std)

df_medians <- df_medians |>
  pivot_wider(names_from = column, values_from = median)
# 370 x 19 (185 people x 2 sessions)

df_bt_params <- df_medians |>
  left_join(df_subject_lookup, by = "subject") |>
  mutate(time = session_names[session]) |>
  select(prolific_id, time, sigma, all_of(paste0("u_std_", 1:n_items)), tau_std) |>
  arrange(prolific_id, time)
# 370 x 19
stopifnot(nrow(df_bt_params) == nrow(df_subject_lookup) * n_sessions, !anyNA(df_bt_params))

# Left join: the CBCU fit sets the rows; PHQ-9 is added where it exists
df_participant_parameters <- df_bt_params |>
  left_join(df_phq9, by = c("prolific_id", "time"))
# 370 x 29

message("Participant-sessions without PHQ-9: ", sum(is.na(df_participant_parameters$phq9_sum)))

write_csv(df_participant_parameters, file.path(artifacts_dir, "participant_parameters.csv"), na = "NA")
