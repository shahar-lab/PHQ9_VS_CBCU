#### BUILD TRUE VALUES TABLE (RECOVERY LOOKUP) ####
# reads:  artifacts/<run>/true_population.rds, true_subject_session.rds, true_reporting.rds, true_clinical.rds
# writes: artifacts/<run>/true_values.rds
#
# Not Stan data prep (that is step 04 → stan_data.rds). This builds the named true-value
# lookup for recovery: one row per quantity, Stan / clinical names
# (e.g. "sigma_subject_per_session[12,2]"), so recovery is one join on the variable name.

for (run_index in seq_along(run_names)) {
  run_name             <- run_names[run_index]
  n_subjects           <- as.integer(n_subjects_runs[[run_name]])
  run_dir              <- file.path(artifacts_dir, run_name)
  pop                  <- readRDS(file.path(run_dir, "true_population.rds"))
  true_subject_session <- readRDS(file.path(run_dir, "true_subject_session.rds"))
  true_reporting       <- readRDS(file.path(run_dir, "true_reporting.rds"))
  true_clinical        <- readRDS(file.path(run_dir, "true_clinical.rds"))

  # Population: single values
  df_population_single <- tibble(
    variable   = c("sigma_location_logscale", "sigma_scale_logscale", "sigma_session_effect_logscale",
                   "sigma_icc_consistency", "sigma_icc_agreement", "u_sym_icc_consistency", "u_sym_icc_agreement",
                   "u_tau_icc_consistency", "u_tau_icc_agreement"),
    true_value = c(pop$sigma_location_logscale, pop$sigma_scale_logscale, pop$sigma_session_effect_logscale,
                   pop$sigma_icc_consistency, true_reporting$sigma_icc_agreement, pop$u_sym_icc_consistency,
                   true_reporting$u_sym_icc_agreement, pop$u_tau_icc_consistency, true_reporting$u_tau_icc_agreement)
  )

  # Population: vectors / matrices
  df_population_vectors <- bind_rows(
    tibble(variable = sprintf("u_location[%d]", 1:n_utilities), true_value = pop$u_location),
    tibble(variable = sprintf("u_session_effect[%d]", 1:n_utilities), true_value = pop$u_session_effect),
    tibble(variable = sprintf("sigma_session[%d]", 1:n_sessions), true_value = true_reporting$sigma_session),
    tibble(variable = sprintf("u_tau_session[%d]", 1:n_sessions), true_value = true_reporting$u_tau_session),
    expand_grid(j = 1:n_sessions, k = 1:n_items) |>
      mutate(true_value = true_reporting$u_sym_session[cbind(j, k)],
             variable   = sprintf("u_sym_session[%d,%d]", j, k)) |>
      select(variable, true_value)
  )

  # Individual: per subject [i], and per subject × symptom [i, k]
  df_subject <- bind_rows(
    tibble(variable = sprintf("sigma_subject[%d]", 1:n_subjects), true_value = true_reporting$sigma_subject),
    tibble(variable = sprintf("u_tau_subject[%d]", 1:n_subjects), true_value = true_reporting$u_tau_subject),
    expand_grid(i = 1:n_subjects, k = 1:n_items) |>
      mutate(true_value = true_reporting$u_sym_subject[cbind(i, k)],
             variable   = sprintf("u_sym_subject[%d,%d]", i, k)) |>
      select(variable, true_value)
  )

  # Individual: per subject per session [i, j]
  df_subject_session <- expand_grid(i = 1:n_subjects, j = 1:n_sessions) |>
    mutate(sigma_subject_per_session  = true_subject_session$sigma_subject_per_session[cbind(i, j)],
           u_tau_subject_per_session  = true_reporting$u_tau_subject_per_session[cbind(i, j)],
           u_subject_per_session_sd   = true_clinical$u_subject_per_session_sd[cbind(i, j)],
           choice_prediction          = true_clinical$choice_prediction[cbind(i, j)],
           choice_prediction_max      = true_clinical$choice_prediction_max[cbind(i, j)],
           choice_prediction_symptoms = true_clinical$choice_prediction_symptoms[cbind(i, j)],
           disc_max_q1                = true_clinical$disc_max_q1[cbind(i, j)],
           disc_max_median            = true_clinical$disc_max_median[cbind(i, j)],
           disc_max_q3                = true_clinical$disc_max_q3[cbind(i, j)],
           disc_max_q4                = true_clinical$disc_max_q4[cbind(i, j)],
           u_tau_none_probability     = true_clinical$u_tau_none_probability[cbind(i, j)],
           u_sym_above_tau_count      = true_clinical$u_sym_above_tau_count[cbind(i, j)]) |>
    pivot_longer(-c(i, j), names_to = "parameter", values_to = "true_value") |>
    mutate(variable = sprintf("%s[%d,%d]", parameter, i, j)) |>
    select(variable, true_value)

  # Individual: per subject per session per symptom [i, j, k], symptoms 1-15 (None is u_tau above)
  df_utilities <- expand_grid(i = 1:n_subjects, j = 1:n_sessions, k = 1:n_items) |>
    mutate(u_subject_per_session      = true_subject_session$u_subject_per_session[cbind(i, j, k)],
           u_sym_overall_probability  = true_clinical$u_sym_overall_probability[cbind(i, j, k)],
           u_sym_pairwise_probability = true_clinical$u_sym_pairwise_probability[cbind(i, j, k)],
           u_sym_offer_choice_rate    = true_clinical$u_sym_offer_choice_rate[cbind(i, j, k)]) |>
    pivot_longer(-c(i, j, k), names_to = "parameter", values_to = "true_value") |>
    mutate(variable = sprintf("%s[%d,%d,%d]", parameter, i, j, k)) |>
    select(variable, true_value)

  true_values <- bind_rows(
    df_population_single  |> mutate(level = "population"),
    df_population_vectors |> mutate(level = "population"),
    df_subject            |> mutate(level = "individual"),
    df_subject_session    |> mutate(level = "individual"),
    df_utilities          |> mutate(level = "individual")
  )
  stopifnot(!anyDuplicated(true_values$variable))

  saveRDS(true_values, file.path(run_dir, "true_values.rds"))
}
