#### GENERATE DATA (ONE DATASET PER RUN) ####
# reads:  artifacts/<run>/true_population.rds, true_z.rds
#         (true_subject_session.rds already from step 01; recomputed here with the trials)
# writes: artifacts/<run>/true_subject_session.rds, simulated_data.rds, stan_data.rds
#
# generate_subject_session() (the model .R) is called once per subject per session.
# Sigma and utilities match step 01 (deterministic given pop + z); choices are new.

for (run_index in seq_along(run_names)) {
  run_name        <- run_names[run_index]
  n_subjects      <- as.integer(n_subjects_runs[[run_name]])
  run_dir         <- file.path(artifacts_dir, run_name)
  true_population <- readRDS(file.path(run_dir, "true_population.rds"))
  true_z          <- readRDS(file.path(run_dir, "true_z.rds"))
  stopifnot(length(true_z$sigma_subject_z) == n_subjects)

  sigma_subject_per_session <- matrix(NA, n_subjects, n_sessions)
  u_subject_per_session     <- array(NA, dim = c(n_subjects, n_sessions, n_utilities))
  df_simulated              <- tibble()

  for (i in 1:n_subjects) {
    for (j in 1:n_sessions) {
      individual <- list(
        sigma_subject_z = true_z$sigma_subject_z[i],      # shared by both sessions
        sigma_error_z   = true_z$sigma_error_z[i, j],     # this session only
        u_subject_z     = true_z$u_subject_z[i, ],        # shared by both sessions
        u_error_z       = true_z$u_error_z[i, j, ])       # this session only

      subject_session <- generate_subject_session(
        population            = true_population,
        individual            = individual,
        session_effect_coding = session_effect_coding[j],
        n_items               = n_items)

      sigma_subject_per_session[i, j] <- subject_session$sigma_subject_per_session
      u_subject_per_session[i, j, ]   <- subject_session$u_subject_per_session
      df_simulated <- bind_rows(df_simulated, mutate(subject_session$trials, subject = i, session = j, .before = 1))
    }
  }
  stopifnot(nrow(df_simulated) == n_subjects * n_sessions * n_trials)

  true_subject_session <- list(
    sigma_subject_per_session = sigma_subject_per_session,   # [i, j]
    u_subject_per_session     = u_subject_per_session        # [i, j, k]
  )

  # What the .stan data block reads
  stan_data <- list(
    n_subjects     = n_subjects,
    n_sessions     = n_sessions,
    n_items        = n_items,
    n_trials_total = nrow(df_simulated),
    subject        = df_simulated$subject,
    session        = df_simulated$session,
    offer_A        = df_simulated$offer_A,
    offer_B        = df_simulated$offer_B,
    choice         = df_simulated$choice
  )

  # Check: share of None choices, and of symptom choices for the higher-utility item
  df_check <- df_simulated |>
    summarise(share_none        = mean(choice == 3),
              share_higher_item = mean((choice == 1 & u_A > u_B) | (choice == 2 & u_B > u_A)) / mean(choice != 3)) |>
    mutate(run = run_name, .before = 1)
  print(df_check)

  saveRDS(true_subject_session, file.path(run_dir, "true_subject_session.rds"))
  saveRDS(df_simulated, file.path(run_dir, "simulated_data.rds"))
  saveRDS(stan_data, file.path(run_dir, "stan_data.rds"))
}
