#### COMPUTE TRUE REPORTING QUANTITIES ####
# reads:  artifacts/<run>/true_population.rds, true_z.rds, true_subject_session.rds
# writes: artifacts/<run>/true_reporting.rds
#
# The cheap reporting quantities of the .stan generated quantities (agreement ICCs, session/subject
# locations, tau indexes), computed from the true values. Clinical read-outs are step 06 (R, not GQ).

for (run_index in seq_along(run_names)) {
  run_name             <- run_names[run_index]
  n_subjects           <- as.integer(n_subjects_runs[[run_name]])
  run_dir              <- file.path(artifacts_dir, run_name)
  pop                  <- readRDS(file.path(run_dir, "true_population.rds"))
  true_z               <- readRDS(file.path(run_dir, "true_z.rds"))
  true_subject_session <- readRDS(file.path(run_dir, "true_subject_session.rds"))

  # sigma per session [j] and per subject [i]
  sigma_session       <- exp(
                             pop$sigma_location_logscale                                                           # fixed: intercept
                           + pop$sigma_session_effect_logscale * session_effect_coding )                           # fixed: session
  sigma_subject       <- exp(
                             pop$sigma_location_logscale                                                           # fixed: intercept
                           + pop$sigma_scale_logscale * sqrt(pop$sigma_icc_consistency) * true_z$sigma_subject_z ) # random: subject
  sigma_icc_agreement <- pop$sigma_icc_consistency * pop$sigma_scale_logscale^2 /
    (pop$sigma_scale_logscale^2 + pop$sigma_session_effect_logscale^2 / 2)

  # utilities: agreement ICCs (items: eq. [2]; None: utility 16)
  u_sym_icc_agreement <- pop$u_sym_icc_consistency / (1 + mean(pop$u_session_effect[1:n_items]^2) / 2)
  u_tau_icc_agreement <- pop$u_tau_icc_consistency / (1 + pop$u_session_effect[none_index]^2 / 2)

  # utilities per session [j, k] and per subject [i, k]
  u_icc_consistency_per_utility <- c(rep(pop$u_sym_icc_consistency, n_items), pop$u_tau_icc_consistency)
  sum_to_zero_rescale           <- sqrt(n_utilities / (n_utilities - 1))
  u_session <- matrix(NA, n_sessions, n_utilities)
  u_subject <- matrix(NA, n_subjects, n_utilities)
  for (j in 1:n_sessions) {
    u_session[j, ] <- sigma_session[j] * (
                          pop$u_location                                                                           # fixed: intercept
                        + pop$u_session_effect * session_effect_coding[j] )                                        # fixed: session
  }
  for (i in 1:n_subjects) {
    u_subject_weighted_z <- sqrt(u_icc_consistency_per_utility) * true_z$u_subject_z[i, ]   # subject z, weighted by sqrt(ICC)
    u_subject[i, ]      <- sigma_subject[i] * (
                               pop$u_location                                                                      # fixed: intercept
                             + pop$u_scale * sum_to_zero_rescale *
                               (u_subject_weighted_z - mean(u_subject_weighted_z)) )                               # random: subject, centred
  }

  true_reporting <- list(
    sigma_session = sigma_session, sigma_subject = sigma_subject,
    sigma_icc_agreement = sigma_icc_agreement, u_sym_icc_agreement = u_sym_icc_agreement, u_tau_icc_agreement = u_tau_icc_agreement,
    u_session = u_session, u_subject = u_subject,
    u_sym_session = u_session[, 1:n_items, drop = FALSE],
    u_tau_session = u_session[, none_index],
    u_sym_subject = u_subject[, 1:n_items, drop = FALSE],
    u_tau_subject = u_subject[, none_index],
    u_sym_subject_per_session = true_subject_session$u_subject_per_session[, , 1:n_items],
    u_tau_subject_per_session = true_subject_session$u_subject_per_session[, , none_index]
  )
  saveRDS(true_reporting, file.path(run_dir, "true_reporting.rds"))
}
