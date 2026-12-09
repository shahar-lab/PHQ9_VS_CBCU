#### PREPARE OBSERVED TRIALS ####
# reads: data/processed/cbcu.csv, <fit job>/artifacts/subject_lookup.csv
# writes: artifacts/df_trials.rds, artifacts/df_participant_session.rds
#
# The simulated participant faces the same pairs, in the same order, as the real one.
# Subject indices are taken from the fit job's lookup, so that subject i here is
# subject i in u_subject_per_session[i, j, k].

df <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE)
df_subject_lookup <- read_csv(file.path(fit_artifacts_dir, "subject_lookup.csv"), show_col_types = FALSE)

# Choice coding as in the fit: 1 = A (left), 2 = B (right), 3 = None (skip)
df <- df |>
  mutate(
    choice_int = case_when(
      choice == "left"  ~ 1L,
      choice == "right" ~ 2L,
      choice == "skip"  ~ 3L
    ),
    session = match(time, session_names)
  ) |>
  left_join(df_subject_lookup, by = "prolific_id") |>
  arrange(subject, session, block, trial)

stopifnot(!anyNA(df$choice_int), !anyNA(df$session), !anyNA(df$subject))
stopifnot(n_distinct(df$prolific_id) == nrow(df_subject_lookup))

# One row per participant-session; ps is the index the statistics are stored under
df_participant_session <- df |>
  distinct(subject, session, prolific_id, time) |>
  arrange(subject, session) |>
  mutate(ps = row_number())

df_trials <- df |>
  left_join(df_participant_session |> select(subject, session, ps), by = c("subject", "session")) |>
  select(ps, subject, session, prolific_id, time, block, trial,
         item_left = item_number_left, item_right = item_number_right, choice_int)

message("Participants: ", nrow(df_subject_lookup),
        " | participant-sessions: ", nrow(df_participant_session),
        " | trials: ", nrow(df_trials))

saveRDS(df_trials, file.path(artifacts_dir, "df_trials.rds"))
saveRDS(df_participant_session, file.path(artifacts_dir, "df_participant_session.rds"))
