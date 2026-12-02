#### FIT THE JOINT MODEL ####
# reads: artifacts/stan_data.rds
# writes: artifacts/draws_population.rds, artifacts/summary_individual.rds,
#         artifacts/draws_individual.rds, artifacts/diagnostics.rds
#
# ASSUMED[fit object not saved]: it is several GB, as in the recovery study. The
# population draws, the per-subject-per-session summaries and draws, and the sampler
# diagnostics are kept instead; rerun this step to get the fit back.

stan_data <- readRDS(file.path(artifacts_dir, "stan_data.rds"))
model     <- cmdstan_model(model_path)

# init = 0.5: initial values uniform(-0.5, 0.5) on the unconstrained scale
fit <- model$sample(
  data            = stan_data,
  init            = 0.5,
  chains          = n_chains,
  parallel_chains = n_chains,
  iter_warmup     = n_warmup,
  iter_sampling   = n_sampling,
  refresh         = 200
)

# Population: free parameters plus the agreement ICCs from generated quantities
population_variables <- c(
  "sigma_location_logscale", "sigma_scale_logscale", "sigma_session_effect_logscale",
  "sigma_icc_consistency", "sigma_icc_agreement",
  "u_location", "u_session_effect",
  "u_sym_icc_consistency", "u_sym_icc_agreement",
  "u_tau_icc_consistency", "u_tau_icc_agreement"
)
draws_population <- fit$draws(population_variables, format = "draws_array")

# Individual: sigma[i, j] and the 16 utilities u[i, j, k] (k = 16 is None = tau),
# already multiplied by sigma, i.e. on the logit scale of the choice rule
summary_individual <- fit$summary(
  c("sigma_subject_per_session", "u_subject_per_session"),
  median   = median,
  sd       = sd,
  ~quantile(.x, probs = c(0.025, 0.975)),
  rhat     = rhat,
  ess_bulk = ess_bulk
)

# Individual draws, thinned evenly within each chain to n_draws_individual in total.
# Needed for intervals on anything computed from several individual quantities at once
# (u / sigma, win rates, distance from the population mean).
# ASSUMED[thinned to keep the file small (~50 MB) inside the OneDrive project folder]
draws_individual <- fit$draws(c("sigma_subject_per_session", "u_subject_per_session"), format = "draws_array") |>
  thin_draws(thin = n_chains * n_sampling / n_draws_individual)

diagnostics <- list(
  sampler                 = fit$diagnostic_summary(),
  max_rhat_individual     = max(summary_individual$rhat, na.rm = TRUE),
  min_ess_bulk_individual = min(summary_individual$ess_bulk, na.rm = TRUE),
  time_seconds            = fit$time()$total
)
print(diagnostics$sampler)

saveRDS(draws_population, file.path(artifacts_dir, "draws_population.rds"))
saveRDS(summary_individual, file.path(artifacts_dir, "summary_individual.rds"))
saveRDS(draws_individual, file.path(artifacts_dir, "draws_individual.rds"))
saveRDS(diagnostics, file.path(artifacts_dir, "diagnostics.rds"))

rm(fit)
gc()
