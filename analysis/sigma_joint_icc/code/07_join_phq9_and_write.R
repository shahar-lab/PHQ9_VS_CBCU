#### PARTICIPANT TABLE: POSTERIOR MEDIANS + PHQ-9 ####
# reads: artifacts/summary_individual.rds, artifacts/subject_lookup.csv, data/processed/phq.csv
# writes: artifacts/participant_parameters.csv
#
# One row per participant per session: sigma, u_1..u_15 and tau (= u_16, None).
# Utilities are on the logit scale of the choice rule (already multiplied by sigma).
# They sum to zero over the 16 utilities, so u_1..u_15 sum to -tau.

summary_individual <- readRDS(file.path(artifacts_dir, "summary_individual.rds"))
df_subject_lookup  <- read_csv(file.path(artifacts_dir, "subject_lookup.csv"), show_col_types = FALSE)

df_phq9 <- read_csv(file.path(data_path, "phq.csv"), show_col_types = FALSE) |>
  select(prolific_id, time, phq9_sum, phq9_1:phq9_9)

# sigma_subject_per_session[i,j] or u_subject_per_session[i,j,k]
index_pattern <- "^(\\w+)\\[(\\d+),(\\d+)(?:,(\\d+))?\\]$"

df_medians <- summary_individual |>
  mutate(
    idx       = str_match(variable, index_pattern),
    parameter = idx[, 2],
    subject   = as.integer(idx[, 3]),
    session   = as.integer(idx[, 4]),
    k         = as.integer(idx[, 5]),
    column    = case_when(
      parameter == "sigma_subject_per_session" ~ "sigma",
      k == none_index                          ~ "tau",
      .default                                 = paste0("u_", k)
    )
  ) |>
  select(subject, session, column, median) |>
  pivot_wider(names_from = column, values_from = median)

df_bt_params <- df_medians |>
  left_join(df_subject_lookup, by = "subject") |>
  mutate(time = session_names[session]) |>
  select(prolific_id, time, sigma, all_of(paste0("u_", 1:n_items)), tau) |>
  arrange(prolific_id, time)

stopifnot(nrow(df_bt_params) == nrow(df_subject_lookup) * n_sessions, !anyNA(df_bt_params))

# Left join: the CBCU fit sets the rows; PHQ-9 is added where it exists
df_participant_parameters <- df_bt_params |>
  left_join(df_phq9, by = c("prolific_id", "time"))

message("Participant-sessions without PHQ-9: ", sum(is.na(df_participant_parameters$phq9_sum)))

write_csv(df_participant_parameters, file.path(artifacts_dir, "participant_parameters.csv"), na = "NA")
