#### POSTERIOR SUMMARY AND PARTICIPANT ACQUIESCENCE INDEX ####
# reads:  artifacts/fit_{ord,lin}_{time1,time2}.rds
# writes: output/04_posterior_summary.csv, artifacts/04_participant_acq_index.csv
#
# Per fit, for b_, sd_, cor_ and sigma: posterior median, 90% HDI, probability of direction (pd).
# Bayes R2: gaussian fits use bayes_R2(). ASSUMED[bayes_R2 is not defined for ordinal families]:
# cumulative fits report a latent-scale R2, var(eta) / (var(eta) + pi^2 / 3), per draw.
# ASSUMED[spec does not define the index]: the ACQ index is the participant's random intercept
# (posterior median); positive = higher PHQ-9 answers than their CBCU burden predicts.

summarise_draws_vector <- function(x) {
  interval <- median_hdci(x, .width = hdi_width)   # single continuous highest-density interval
  tibble(median = median(x), hdi_low = interval$ymin, hdi_high = interval$ymax,
         pd = max(mean(x > 0), mean(x < 0)))
}

latent_r2_draws <- function(fit) {
  eta       <- posterior_linpred(fit)   # draws x observations, includes participant effects
  var_eta   <- apply(eta, 1, var)
  var_eta / (var_eta + pi^2 / 3)
}

summarise_one_fit <- function(name, model) {
  fit   <- readRDS(file.path(artifacts_dir, paste0(name, ".rds")))
  draws <- as_draws_df(fit)
  keep  <- variables(draws)[grepl("^(b_|sd_|cor_|sigma$)", variables(draws))]

  df_params <- map_dfr(keep, \(v) summarise_draws_vector(draws[[v]]) |> mutate(parameter = v, .before = 1))

  r2_draws  <- if (model == "lin") as.vector(bayes_R2(fit, summary = FALSE)) else latent_r2_draws(fit)
  df_r2     <- summarise_draws_vector(r2_draws) |>
    mutate(parameter = if_else(model == "lin", "bayes_R2", "bayes_R2_latent"), .before = 1)

  bind_rows(df_params, df_r2) |> mutate(fit_name = name, .before = 1)
}

df_summary <- map2_dfr(fit_specs$fit_name, fit_specs$model, summarise_one_fit)
write_csv(df_summary, file.path(output_dir, "04_posterior_summary.csv"))
print(df_summary, n = Inf)

# Participant ACQ index: median of the participant's intercept and slope deviations
df_acq_index <- pmap_dfr(fit_specs, function(model, time, fit_name) {
  fit <- readRDS(file.path(artifacts_dir, paste0(fit_name, ".rds")))
  re  <- ranef(fit, robust = TRUE)$prolific_id   # robust = posterior median
  tibble(model         = model,
         time          = time,
         prolific_id   = dimnames(re)[[1]],
         acq_intercept = re[, "Estimate", "Intercept"],
         acq_slope     = re[, "Estimate", "B_phq9"])
})
write_csv(df_acq_index, file.path(artifacts_dir, "04_participant_acq_index.csv"))
