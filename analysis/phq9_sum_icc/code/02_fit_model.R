#### FIT THE PHQ-9 SUM ICC MODEL ####
# reads: artifacts/df_phq9_sum.rds · writes: artifacts/fit_phq9_sum_icc.rds
#
#   phq9_sum_pj = b_0 + beta * c_j + a_p + e_pj
#   c_j  = -0.5 (time1) / +0.5 (time2)           fixed session effect
#   a_p  ~ Normal(0, sd_participant^2)            stable between-person differences
#   e_pj ~ Normal(0, sigma^2)                     residual (participant x session)

df <- readRDS(file.path(artifacts_dir, "df_phq9_sum.rds"))

# PHQ-9 sum scale (0-27), set from the scale, not the data: intercept on the scale midpoint,
# as in the earlier sum-score fit (analysis/beta_tau_halfnormal_stz/code/fit_icc_phq9_without_ms.R).
# brms bounds sd and sigma at 0, so normal(0, 7) on them is a half-normal.
priors_phq9_sum_icc <- c(
  set_prior("normal(13.5, 7)", class = "Intercept"),                    # b_0
  set_prior("normal(0, 3)", class = "b", coef = "session"),             # beta (time2 - time1)
  set_prior("normal(0, 7)", class = "sd", group = "participant"),       # sd_participant
  set_prior("normal(0, 7)", class = "sigma")                            # sigma (residual)
)

fit <- brm(
  phq9_sum ~ 1 + session + (1 | participant),
  data    = df,
  family  = gaussian(),
  prior   = priors_phq9_sum_icc,
  chains  = n_chains,
  cores   = n_chains,
  iter    = n_iter,
  warmup  = n_warmup,
  control = list(adapt_delta = adapt_delta),
  seed    = fit_seed,
  backend = "cmdstanr"
)

saveRDS(fit, file.path(artifacts_dir, "fit_phq9_sum_icc.rds"))
