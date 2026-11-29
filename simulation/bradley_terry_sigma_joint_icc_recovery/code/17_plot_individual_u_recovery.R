#### FIGURE: INDIVIDUAL UTILITY RECOVERY (ONE PANEL PER u) ####
# reads:  artifacts/recovery.rds
# writes: output/PNG/17_individual_u_recovery_<run>.png,
#         artifacts/16_individual_recovery.csv, artifacts/16_consistency_measures.csv,
#         artifacts/<run>/figure_individual_u_recovery.rds
#
# True vs posterior median for u_subject_per_session, one panel per utility (15 items + None).
# Also writes the individual / consistency summary tables (same as the old step 16).

recovery            <- readRDS(file.path(artifacts_dir, "recovery.rds"))
recovery_individual <- recovery |> filter(level == "individual")

plot_runs <- if (exists("fit_run_names")) fit_run_names else run_names
plot_runs <- plot_runs[plot_runs %in% unique(recovery$run)]

individual_table <- recovery_individual |>
  group_by(run, parameter) |>
  summarise(
    pearson_r = {
      ok <- is.finite(true_value) & is.finite(median)
      if (sum(ok) > 2 && stats::sd(true_value[ok]) > 0) stats::cor(true_value[ok], median[ok]) else NA_real_
    },
    mean_bias           = mean(median - true_value, na.rm = TRUE),
    ols_slope           = {
      ok <- is.finite(true_value) & is.finite(median)
      if (sum(ok) > 2) coef(lm(median[ok] ~ true_value[ok]))[2] else NA_real_
    },
    median_posterior_sd = median(sd, na.rm = TRUE),
    coverage_95         = mean(covered, na.rm = TRUE),
    .groups = "drop"
  )
print(individual_table, n = Inf, width = Inf)
write_csv(individual_table, file.path(artifacts_dir, "16_individual_recovery.csv"))

df_true_sigma <- recovery_individual |>
  filter(parameter == "sigma_subject_per_session") |>
  select(run, index, true_sigma = true_value)
consistency_table <- recovery_individual |>
  filter(parameter %in% c("sigma_subject_per_session", "u_subject_per_session_sd",
                          "choice_prediction", "choice_prediction_symptoms")) |>
  inner_join(df_true_sigma, by = c("run", "index")) |>
  group_by(run, parameter) |>
  summarise(
    r_true_sigma_vs_true_measure = {
      ok <- is.finite(true_sigma) & is.finite(true_value)
      if (sum(ok) > 2) cor(true_sigma[ok], true_value[ok]) else NA_real_
    },
    r_true_sigma_vs_recovered_measure = {
      ok <- is.finite(true_sigma) & is.finite(median)
      if (sum(ok) > 2) cor(true_sigma[ok], median[ok]) else NA_real_
    },
    .groups = "drop"
  )
print(consistency_table, n = Inf, width = Inf)
write_csv(consistency_table, file.path(artifacts_dir, "16_consistency_measures.csv"))

df_u <- recovery_individual |>
  filter(parameter == "u_subject_per_session", run %in% plot_runs) |>
  mutate(
    k = as.integer(str_match(index, ",\\s*(\\d+)\\s*\\]")[, 2]),
    utility = if_else(k == none_index, "None", sprintf("Item %d", k)),
    utility = factor(utility, levels = c(sprintf("Item %d", 1:n_items), "None"))
  )

for (run_name in plot_runs) {
  df_run <- df_u |> filter(run == run_name)
  df_r <- df_run |>
    group_by(utility) |>
    summarise(r = cor(true_value, median), .groups = "drop") |>
    mutate(label = sprintf("[r = %.2f]", r))

  p <- ggplot(df_run, aes(x = true_value, y = median)) +
    geom_blank(aes(x = median, y = true_value)) +
    geom_point(colour = "#4477AA", alpha = 0.25, size = 0.7) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = "#EE6677", linewidth = 0.6) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.5) +
    geom_text(data = df_r, aes(x = Inf, y = Inf, label = label),
              hjust = 1.05, vjust = 1.4, size = 2.4, colour = "grey30") +
    facet_wrap(~ utility, scales = "free", ncol = 4) +
    theme_minimal(base_size = 10) +
    theme(panel.grid.minor = element_blank(), aspect.ratio = 1) +
    labs(x = "True u (subject × session)", y = "Posterior median",
         title = run_labels[[run_name]])

  saveRDS(p, file.path(artifacts_dir, run_name, "figure_individual_u_recovery.rds"))
  ggsave(file.path(output_png_dir, paste0("17_individual_u_recovery_", run_name, ".png")),
         plot = p, width = 10, height = 10, dpi = 300, bg = "white")
}
