#### FIT: PHQ-9 SUM PREDICTED BY TAU AND SIGMA ####
# reads:  analysis/sigma_joint_icc/artifacts/participant_parameters.csv
# writes: artifacts/df_phq9_regression.rds, artifacts/fit_phq9_regression.rds
#
# phq9_sum | trials(27) ~ tau_z + log_sigma_z + (1 | prolific_id), binomial (logit); no interaction.
# tau_z = z-scored tau / sigma (tau before sigma); log_sigma_z = z-scored log sigma.
# Both sessions (370 rows, 185 participants); z-scores over all rows.

df <- read_csv(fit_estimates_path, show_col_types = FALSE) |>
  filter(!is.na(phq9_sum)) |>
  mutate(tau_before_sigma = tau / sigma,
         log_sigma        = log(sigma),
         tau_z            = as.numeric(scale(tau_before_sigma)),
         log_sigma_z      = as.numeric(scale(log_sigma)),
         phq9_trials      = phq9_max) |>   # brms reads trials() from the data
  select(prolific_id, time, phq9_sum, phq9_trials, tau_before_sigma, log_sigma, tau_z, log_sigma_z)
stopifnot(all(df$phq9_sum >= 0 & df$phq9_sum <= phq9_max))
message("Regression rows: ", nrow(df), " | participants: ", n_distinct(df$prolific_id))

# Exactly the priors the researcher approved (2026-12-02), on the log-odds scale
regression_priors <- c(
  prior(normal(-1, 1.5), class = "Intercept"),   # logit(~0.27), near the sample mean PHQ of ~7/27
  prior(normal(0, 1),    class = "b"),           # tau_z, log_sigma_z
  prior(normal(0, 1),    class = "sd")           # participant intercept SD (half-normal: sd is bounded at 0)
)

fit <- brm(
  formula = phq9_sum | trials(phq9_trials) ~ tau_z + log_sigma_z + (1 | prolific_id),
  data    = df,
  family  = binomial(link = "logit"),
  prior   = regression_priors,
  chains  = regression_chains,
  iter    = regression_iter,
  warmup  = regression_warmup,
  seed    = regression_seed,
  backend = "cmdstanr",
  cores   = regression_chains
)

saveRDS(df, file.path(artifacts_dir, "df_phq9_regression.rds"))
saveRDS(fit, file.path(artifacts_dir, "fit_phq9_regression.rds"))
