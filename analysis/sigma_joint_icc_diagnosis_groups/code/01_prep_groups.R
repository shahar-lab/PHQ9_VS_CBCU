#### DIAGNOSIS GROUPS ####
# reads:  data/processed/demographics.csv, analysis/sigma_joint_icc/artifacts/subject_lookup.csv
# writes: artifacts/df_groups.rds
#
# One row per participant in the fit, with the subject index the draws use and the diagnosis group.
# depression_diagnosis asks about a current or past diagnosis. Answers outside group_levels
# ("Prefer not to say") are left out.

df_demographics   <- read_csv(file.path(data_path, "demographics.csv"), show_col_types = FALSE)
df_subject_lookup <- read_csv(subject_lookup_path, show_col_types = FALSE)

df_groups <- df_subject_lookup |>
  left_join(select(df_demographics, prolific_id, depression_diagnosis), by = "prolific_id") |>
  rename(diagnosis = depression_diagnosis)

# Every participant in the fit must have one demographics row with an answer
stopifnot(!anyDuplicated(df_groups$prolific_id), !anyNA(df_groups$diagnosis))

n_left_out <- sum(!df_groups$diagnosis %in% group_levels)

df_groups <- df_groups |>
  filter(diagnosis %in% group_levels) |>
  mutate(diagnosis = factor(diagnosis, levels = group_levels))

cat("Participants per group:\n")
print(count(df_groups, diagnosis))
cat("Left out (diagnosis not in", paste(group_levels, collapse = " / "), "):", n_left_out, "\n")

saveRDS(df_groups, file.path(artifacts_dir, "df_groups.rds"))
