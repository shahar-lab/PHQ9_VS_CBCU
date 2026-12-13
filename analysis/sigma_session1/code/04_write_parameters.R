#### WRITE PARTICIPANT PARAMETERS ####
# reads: artifacts/summary_individual.rds, artifacts/subject_lookup.csv
# writes: artifacts/participant_parameters.csv
#
# One row per participant: posterior medians of sigma_subject and u_std_subject[, 1:16]
# (standardised utilities, before sigma; k = 16 is None = tau_std).
# u_std is the same quantity as the joint fit's u_subject_per_session / sigma_subject_per_session.

summary_individual <- readRDS(file.path(artifacts_dir, "summary_individual.rds"))
df_subject_lookup  <- read_csv(file.path(artifacts_dir, "subject_lookup.csv"), show_col_types = FALSE)
# 185 x 2

# sigma_subject[i]
df_sigma <- summary_individual |>
  filter(str_starts(variable, "sigma_subject\\[")) |>
  mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
  select(subject, sigma = median)
# 185 x 2

# u_std_subject[i,k] -> columns u_std_1 .. u_std_15, tau_std
df_u_std <- summary_individual |>
  filter(str_starts(variable, "u_std_subject\\[")) |>
  mutate(
    subject = as.integer(str_match(variable, "\\[(\\d+),")[, 2]),
    k       = as.integer(str_match(variable, ",(\\d+)\\]")[, 2]),
    column  = if_else(k == n_utilities, "tau_std", paste0("u_std_", k))
  ) |>
  select(subject, column, median)
# 2960 x 3 (185 people x 16 utilities)

df_u_std <- df_u_std |>
  pivot_wider(names_from = column, values_from = median)
# 185 x 17

df_parameters <- df_subject_lookup |>
  left_join(df_sigma, by = "subject") |>
  left_join(df_u_std, by = "subject") |>
  mutate(time = session_name) |>
  select(prolific_id, time, sigma, all_of(paste0("u_std_", 1:n_items)), tau_std)
# 185 x 19 (prolific_id, time, sigma, u_std_1 .. u_std_15, tau_std)
stopifnot(nrow(df_parameters) == nrow(df_subject_lookup), !anyNA(df_parameters))

write_csv(df_parameters, file.path(artifacts_dir, "participant_parameters.csv"))
