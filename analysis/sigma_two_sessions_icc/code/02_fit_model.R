#### FIT THE JOINT MODEL (SIGMA ONLY IN THE SOFTMAX) ####
# reads: artifacts/stan_data.rds
# writes: artifacts/draws_population.rds, artifacts/summary_individual.rds,
#         artifacts/draws_individual.rds, artifacts/diagnostics.rds
#
# ASSUMED[fit object not saved]: as in sigma_joint_icc (it is several GB).

stan_data <- readRDS(file.path(artifacts_dir, "stan_data.rds"))
model     <- cmdstan_model(model_path)

# init = 0.5: initial values uniform(-0.5, 0.5) on the unconstrained scale.
# No seed, as in sigma_joint_icc/code/02_fit_model.R.
fit <- model$sample(
  data            = stan_data,
  init            = 0.5,
  chains          = n_chains,
  parallel_chains = n_chains,
  iter_warmup     = n_warmup,
  iter_sampling   = n_sampling,
  refresh         = 200
)

# Population: free parameters plus the agreement ICCs (same list as sigma_joint_icc)
population_variables <- c(
  "sigma_location_logscale", "sigma_scale_logscale", "sigma_session_effect_logscale",
  "sigma_icc_consistency", "sigma_icc_agreement",
  "u_location", "u_session_effect",
  "u_sym_icc_consistency", "u_sym_icc_agreement",
  "u_tau_icc_consistency", "u_tau_icc_agreement"
)
draws_population <- fit$draws(population_variables, format = "draws_array")
# 2000 iterations x 4 chains x 41 variables

# Individual: sigma_subject_per_session[i, j] and u_std_subject_per_session[i, j, k] (before sigma;
# k = 16 is None), and the session-midpoint sigma_subject[i], u_std_sym_subject[i, 1:15], u_std_tau_subject[i]
individual_variables <- c("sigma_subject_per_session", "u_std_subject_per_session",
                          "sigma_subject", "u_std_sym_subject", "u_std_tau_subject")
summary_individual   <- fit$summary(individual_variables,
                                    "median", "sd", "quantile2", "rhat", "ess_bulk", "ess_tail")
# 9435 x 8 (370 sigma + 5920 u_std per session; 185 sigma + 2775 u_std_sym + 185 u_std_tau)

# Individual draws, thinned evenly within each chain to n_draws_individual in total
draws_individual <- fit$draws(individual_variables, format = "draws_array") |>
  thin_draws(thin = n_chains * n_sampling / n_draws_individual)
# 250 iterations x 4 chains x 9435 variables

diagnostics <- list(
  sampler                 = fit$diagnostic_summary(),
  max_rhat_individual     = max(summary_individual$rhat, na.rm = TRUE),
  min_ess_bulk_individual = min(summary_individual$ess_bulk, na.rm = TRUE),
  min_ess_tail_individual = min(summary_individual$ess_tail, na.rm = TRUE),
  time_seconds            = fit$time()$total
)
print(diagnostics$sampler)

saveRDS(draws_population, file.path(artifacts_dir, "draws_population.rds"))
saveRDS(summary_individual, file.path(artifacts_dir, "summary_individual.rds"))
saveRDS(draws_individual, file.path(artifacts_dir, "draws_individual.rds"))
saveRDS(diagnostics, file.path(artifacts_dir, "diagnostics.rds"))

rm(fit)
gc()
