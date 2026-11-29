#### GENERATE PARAMETERS ####
# reads:  nothing (settings from main.R)
# writes: artifacts/<run>/true_population.rds, true_z.rds, true_subject_session.rds
#
# true_population:      population values, under their model names.
# true_z:               standard-normal draws per subject (and per session).
# true_subject_session: sigma and utilities per subject and session (from pop + z).
# Agreement 1 (population form): every z ~ Normal(0, 1), as the .stan assumes.
# Utility 16 is None (tau). Choices are not simulated here — that is a later step.

for (run_index in seq_along(run_names)) {
  run_name   <- run_names[run_index]
  n_subjects <- as.integer(n_subjects_runs[[run_name]])
  run_dir    <- file.path(artifacts_dir, run_name)
  dir.create(run_dir, showWarnings = FALSE)

  # Locations: the 15 items drawn and centred; None fixed; shifted so that all 16 sum to zero
  u_location_draw <- rnorm(n_items, 0, u_sym_location_spread)
  u_location      <- c(u_location_draw - mean(u_location_draw) - u_tau_location / n_items,
                       u_tau_location)

  # Session effects: all 16 drawn, then centred so that they sum to zero
  u_session_effect_draw <- rnorm(n_utilities, 0, u_session_effect_spread)
  u_session_effect      <- u_session_effect_draw - mean(u_session_effect_draw)

  stopifnot(abs(sum(u_location)) < 1e-10,
            abs(sum(u_session_effect)) < 1e-10)

  true_population <- list(
    sigma_location_logscale       = sigma_location_logscale,
    sigma_scale_logscale          = sigma_scale_logscale,
    sigma_session_effect_logscale = sigma_session_effect_logscale,
    sigma_icc_consistency         = sigma_icc_consistency_runs[run_index],
    u_location                    = u_location,
    u_scale                       = u_scale,
    u_session_effect              = u_session_effect,
    u_sym_icc_consistency         = u_sym_icc_consistency_runs[run_index],
    u_tau_icc_consistency         = u_tau_icc_consistency_runs[run_index]
  )

  true_z <- list(
    sigma_subject_z = rnorm(n_subjects),                                                    # [i]
    sigma_error_z   = matrix(rnorm(n_subjects * n_sessions), n_subjects, n_sessions),       # [i, j]
    u_subject_z     = matrix(rnorm(n_subjects * n_utilities), n_subjects, n_utilities),     # [i, k]
    u_error_z       = array(rnorm(n_subjects * n_sessions * n_utilities),
                            dim = c(n_subjects, n_sessions, n_utilities))                   # [i, j, k]
  )

  # Subject × session parameters (same equations as generate_subject_session; trials discarded)
  sigma_subject_per_session <- matrix(NA_real_, n_subjects, n_sessions)
  u_subject_per_session     <- array(NA_real_, dim = c(n_subjects, n_sessions, n_utilities))

  for (i in 1:n_subjects) {
    for (j in 1:n_sessions) {
      individual <- list(
        sigma_subject_z = true_z$sigma_subject_z[i],
        sigma_error_z   = true_z$sigma_error_z[i, j],
        u_subject_z     = true_z$u_subject_z[i, ],
        u_error_z       = true_z$u_error_z[i, j, ])

      subject_session <- generate_subject_session(
        population            = true_population,
        individual            = individual,
        session_effect_coding = session_effect_coding[j],
        n_items               = n_items)

      sigma_subject_per_session[i, j] <- subject_session$sigma_subject_per_session
      u_subject_per_session[i, j, ]   <- subject_session$u_subject_per_session
    }
  }

  true_subject_session <- list(
    sigma_subject_per_session = sigma_subject_per_session,   # [i, j]
    u_subject_per_session     = u_subject_per_session        # [i, j, k]
  )

  saveRDS(true_population, file.path(run_dir, "true_population.rds"))
  saveRDS(true_z, file.path(run_dir, "true_z.rds"))
  saveRDS(true_subject_session, file.path(run_dir, "true_subject_session.rds"))
}
