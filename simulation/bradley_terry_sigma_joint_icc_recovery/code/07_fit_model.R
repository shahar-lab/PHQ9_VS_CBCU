#### FIT MODEL (ONE JOINT FIT PER RUN) ####
# reads:  artifacts/<run>/stan_data.rds, simulated_data.rds
# writes: artifacts/<run>/draws_population.rds (draws of every population quantity, incl. all ICCs),
#         artifacts/<run>/summary_individual.rds (median, SD, 95% interval, R-hat, ESS of every individual quantity),
#         artifacts/<run>/diagnostics.rds (divergences, tree depth, E-BFMI, R-hat, ESS, run time)
#
# The fit object itself is not saved (several GB); its draws are summarised here instead.
# Clinical read-outs are not in the .stan GQ: they are computed here from each draw of
# u_subject_per_session via compute_clinical_readouts_draws() in the model .R.

model <- cmdstan_model(file.path(models_dir, fitted_model, paste0(fitted_model, ".stan")))

population_variables <- c("sigma_location_logscale", "sigma_scale_logscale", "sigma_session_effect_logscale",
                          "sigma_session", "sigma_icc_consistency", "sigma_icc_agreement",
                          "u_location", "u_session_effect",
                          "u_sym_icc_consistency", "u_sym_icc_agreement", "u_tau_icc_consistency", "u_tau_icc_agreement",
                          "u_sym_session", "u_tau_session")

# Individual quantities still produced by Stan (TP / slim GQ).
# u_sym_subject_per_session / u_tau_subject_per_session are slices of u_subject_per_session (added below in R).
# Clinical names are added after that.
individual_variables_stan <- c("sigma_subject_per_session", "u_subject_per_session",
                               "sigma_subject", "u_sym_subject", "u_tau_subject")

for (run_index in seq_along(run_names)) {
  run_dir      <- file.path(artifacts_dir, run_names[run_index])
  stan_data    <- readRDS(file.path(run_dir, "stan_data.rds"))
  df_simulated <- readRDS(file.path(run_dir, "simulated_data.rds"))

  # init = 0.5: initial values uniform(-0.5, 0.5) on the unconstrained scale
  fit <- model$sample(
    data            = stan_data,
    init            = 0.5,
    chains          = n_chains,
    parallel_chains = n_chains,
    iter_warmup     = n_warmup,
    iter_sampling   = n_sampling,
    refresh         = 250
  )

  draws_population <- fit$draws(population_variables, format = "draws_df")

  # ~quantile(...) gives the 2.5% and 97.5% columns
  summary_individual_stan <- fit$summary(individual_variables_stan,
                                         median   = median,
                                         sd       = sd,
                                         ~quantile(.x, probs = c(0.025, 0.975)),
                                         rhat     = posterior::rhat,
                                         ess_bulk = posterior::ess_bulk)

  # None utility per subject per session = u_subject_per_session[i, j, none_index]
  summary_u_tau_subject_per_session <- summary_individual_stan |>
    filter(str_detect(variable, paste0("^u_subject_per_session\\[\\d+,\\d+,", none_index, "\\]$"))) |>
    mutate(variable = str_replace(variable,
                                  paste0("^u_subject_per_session\\[(\\d+),(\\d+),", none_index, "\\]$"),
                                  "u_tau_subject_per_session[\\1,\\2]"))

  #### Clinical read-outs from posterior draws of u_subject_per_session ####
  draws_u <- fit$draws("u_subject_per_session", format = "draws_df")
  meta_u  <- draws_u |> select(.chain, .iteration, .draw)
  u_cols  <- setdiff(names(draws_u), c(".chain", ".iteration", ".draw"))

  u_index <- str_match(u_cols, "\\[(\\d+),(\\d+),(\\d+)\\]")
  u_i <- as.integer(u_index[, 2])
  u_j <- as.integer(u_index[, 3])
  u_k <- as.integer(u_index[, 4])
  n_draws <- nrow(draws_u)

  u_array <- array(NA_real_, dim = c(n_draws, n_subjects, n_sessions, n_utilities))
  u_mat   <- as.matrix(draws_u[, u_cols])
  for (col in seq_along(u_cols)) {
    u_array[, u_i[col], u_j[col], u_k[col]] <- u_mat[, col]
  }
  rm(draws_u, u_mat)
  gc()

  clinical_matrix <- compute_clinical_readouts_draws(u_array, df_simulated, n_items)
  rm(u_array)
  gc()

  draws_clinical <- bind_cols(meta_u, as.data.frame(clinical_matrix)) |>
    posterior::as_draws_df()
  rm(clinical_matrix, meta_u)
  gc()

  summary_clinical <- summarise_draws(draws_clinical,
                                      median   = median,
                                      sd       = sd,
                                      ~quantile(.x, probs = c(0.025, 0.975)),
                                      rhat     = posterior::rhat,
                                      ess_bulk = posterior::ess_bulk)
  rm(draws_clinical)
  gc()

  summary_individual <- bind_rows(summary_individual_stan, summary_u_tau_subject_per_session, summary_clinical)

  summary_population <- summarise_draws(draws_population,
                                        rhat     = posterior::rhat,
                                        ess_bulk = posterior::ess_bulk,
                                        ess_tail = posterior::ess_tail)

  diagnostics <- list(
    sampler                     = fit$diagnostic_summary(),
    summary_population          = summary_population,
    max_rhat_individual         = max(summary_individual$rhat, na.rm = TRUE),
    min_ess_bulk_individual     = min(summary_individual$ess_bulk, na.rm = TRUE),
    time_seconds                = fit$time()$total
  )

  print(run_names[run_index])
  print(diagnostics$sampler)
  print(summary_population, n = 10)

  saveRDS(draws_population, file.path(run_dir, "draws_population.rds"))
  saveRDS(summary_individual, file.path(run_dir, "summary_individual.rds"))
  saveRDS(diagnostics, file.path(run_dir, "diagnostics.rds"))

  rm(fit, draws_population, summary_individual, summary_individual_stan, summary_clinical)
  gc()
}
