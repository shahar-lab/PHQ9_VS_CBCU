#### PREPARE STAN DATA (ONE SESSION) ####
# reads: data/processed/cbcu.csv, sigma_joint_icc/artifacts/subject_lookup.csv, item_lookup.csv
# writes: artifacts/stan_data.rds, artifacts/subject_lookup.csv, artifacts/item_lookup.csv

df <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE)
# 38850 x 16 (185 people x 2 sessions x 105 trials)

# The chosen session only
df <- df |> filter(time == session_name)
# 19425 x 16 (185 people x 105 trials)

# Stan choice coding: 1 = A (left), 2 = B (right), 3 = None (skip)
df <- df |>
  mutate(
    choice_int = case_when(
      choice == "left"  ~ 1L,
      choice == "right" ~ 2L,
      choice == "skip"  ~ 3L
    )
  )
# 19425 x 17
stopifnot(!anyNA(df$choice_int))

# Subjects: the joint fit's participants, order and subject numbers, unchanged
df_subject_lookup <- read_csv(file.path(joint_artifacts_dir, "subject_lookup.csv"), show_col_types = FALSE)
# 185 x 2 (prolific_id, subject)
stopifnot(setequal(df_subject_lookup$prolific_id, unique(df$prolific_id)),
          all(df_subject_lookup$subject == seq_len(nrow(df_subject_lookup))))

df <- df |>
  left_join(df_subject_lookup, by = "prolific_id") |>
  arrange(subject, block, trial)
# 19425 x 18

# Item labels: a copy of the joint fit's (item_number is the index in the .stan)
df_item_lookup <- read_csv(file.path(joint_artifacts_dir, "item_lookup.csv"), show_col_types = FALSE)
# 15 x 3 (item_number, item_phq9, item_text)
stopifnot(nrow(df_item_lookup) == n_items, all(df_item_lookup$item_number == 1:n_items))

# Trials per participant (printed, not filtered)
df_trial_counts <- df |> count(prolific_id, name = "n_trials")
# 185 x 2
message("Session: ", session_name,
        " | participants: ", nrow(df_trial_counts),
        " | trials per participant: ", paste(sort(unique(df_trial_counts$n_trials)), collapse = ", "),
        " | total trials: ", nrow(df))

# What the .stan data block reads
stan_data <- list(
  n_subjects     = nrow(df_subject_lookup),
  n_items        = n_items,
  n_trials_total = nrow(df),
  subject        = df$subject,
  offer_A        = df$item_number_left,
  offer_B        = df$item_number_right,
  choice         = df$choice_int
)

write_csv(df_subject_lookup, file.path(artifacts_dir, "subject_lookup.csv"))
write_csv(df_item_lookup, file.path(artifacts_dir, "item_lookup.csv"))
saveRDS(stan_data, file.path(artifacts_dir, "stan_data.rds"))
