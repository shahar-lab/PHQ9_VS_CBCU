#### PREPARE STAN DATA (BOTH SESSIONS, ONE LIST) ####
# reads: data/processed/cbcu.csv
# writes: artifacts/stan_data.rds, artifacts/subject_lookup.csv, artifacts/item_lookup.csv

df <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE)

# Stan choice coding: 1 = A (left), 2 = B (right), 3 = None (skip)
df <- df |>
  mutate(
    choice_int = case_when(
      choice == "left"  ~ 1L,
      choice == "right" ~ 2L,
      choice == "skip"  ~ 3L
    ),
    session = match(time, session_names)
  )
stopifnot(!anyNA(df$choice_int), !anyNA(df$session))

# One index per participant, the same in both sessions
df_subject_lookup <- df |>
  distinct(prolific_id) |>
  arrange(prolific_id) |>
  mutate(subject = row_number())

df <- df |>
  left_join(df_subject_lookup, by = "prolific_id") |>
  arrange(subject, session, block, trial)

# Item labels for the figures (item_number is the index in the .stan)
df_item_lookup <- bind_rows(
  df |> select(item_number = item_number_left,  item_phq9 = item_phq9_left,  item_text = item_text_left),
  df |> select(item_number = item_number_right, item_phq9 = item_phq9_right, item_text = item_text_right)
) |>
  distinct() |>
  arrange(item_number)
stopifnot(nrow(df_item_lookup) == n_items, all(df_item_lookup$item_number == 1:n_items))

# Sessions and trials per participant (printed, not filtered)
df_trial_counts <- df |> count(prolific_id, session, name = "n_trials")
message("Participants: ", nrow(df_subject_lookup),
        " | participant-sessions: ", nrow(df_trial_counts),
        " | trials per session: ", paste(sort(unique(df_trial_counts$n_trials)), collapse = ", "),
        " | total trials: ", nrow(df))

# What the .stan data block reads
stan_data <- list(
  n_subjects     = nrow(df_subject_lookup),
  n_sessions     = n_sessions,
  n_items        = n_items,
  n_trials_total = nrow(df),
  subject        = df$subject,
  session        = df$session,
  offer_A        = df$item_number_left,
  offer_B        = df$item_number_right,
  choice         = df$choice_int
)

write_csv(df_subject_lookup, file.path(artifacts_dir, "subject_lookup.csv"))
write_csv(df_item_lookup, file.path(artifacts_dir, "item_lookup.csv"))
saveRDS(stan_data, file.path(artifacts_dir, "stan_data.rds"))
