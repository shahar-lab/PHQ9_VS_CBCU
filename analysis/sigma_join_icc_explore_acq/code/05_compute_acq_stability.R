#### SESSION STABILITY OF THE PARTICIPANT ACQ ESTIMATES ####
# reads:  artifacts/04_participant_acq_index.csv
# writes: artifacts/05_acq_stability_pairs.rds, output/05_acq_stability.csv
#
# Ordinal fits only (primary model). For the participant intercept (ACQ index) and the participant
# slope on B_phq9 -- both posterior-median deviations from the population, from the separate time1
# and time2 fits -- the time1 vs time2 Pearson r and Spearman rho, each with a bootstrap 90% interval
# (participants resampled with replacement).

df_acq_index <- read_csv(file.path(artifacts_dir, "04_participant_acq_index.csv"), show_col_types = FALSE)

# One row per participant x estimate, time1 and time2 side by side; complete pairs only
df_pairs <- df_acq_index |>
  filter(model == "ord") |>
  pivot_longer(c(acq_intercept, acq_slope), names_to = "estimate", values_to = "value") |>
  pivot_wider(id_cols = c(prolific_id, estimate), names_from = time, values_from = value) |>
  filter(!is.na(time1), !is.na(time2))

message("Participants with both sessions: ",
        paste(sprintf("%s = %d", names(table(df_pairs$estimate)), table(df_pairs$estimate)), collapse = ", "))

bootstrap_correlation <- function(x, y, method) {
  # ASSUMED[number of resamples, no seed]: 2000 resamples; intervals vary slightly between runs
  boot_r <- replicate(n_bootstrap, {
    idx <- sample(seq_along(x), replace = TRUE)
    cor(x[idx], y[idx], method = method)
  })
  quantile(boot_r, probs = c((1 - stability_interval) / 2, 1 - (1 - stability_interval) / 2))
}

df_stability <- df_pairs |>
  group_by(estimate) |>
  group_modify(function(d, key) {
    methods <- c("pearson", "spearman")
    map_dfr(methods, function(m) {
      interval <- bootstrap_correlation(d$time1, d$time2, m)
      tibble(method = m, n = nrow(d), r = cor(d$time1, d$time2, method = m),
             ci_low = interval[[1]], ci_high = interval[[2]])
    })
  }) |>
  ungroup()

print(df_stability)

saveRDS(df_pairs, file.path(artifacts_dir, "05_acq_stability_pairs.rds"))
write_csv(df_stability, file.path(output_dir, "05_acq_stability.csv"))
