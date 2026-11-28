#### FIGURE 4: INDIVIDUAL RECOVERY, AND THE CONSISTENCY MEASURES ####
# reads:  artifacts/recovery.rds
# writes: output/13_individual_recovery.{pdf,png}, output/13_individual_recovery.csv,
#         output/13_consistency_measures.csv, artifacts/figure_4.rds
#
# Figure: one point per subject per session for sigma, tau and the 15 item utilities (pooled).
# True (x) vs posterior median (y), OLS line, identity line, Pearson r; x and y share each panel's range.
# Individual table: every individual quantity: Pearson r, bias, OLS slope, median posterior SD, 95% coverage.
# Consistency table: Pearson r of the true sigma (subject per session) with each consistency measure,
# true and recovered, so the measures can be compared as stand-ins for sigma.

recovery            <- readRDS(file.path(artifacts_dir, "recovery.rds"))
recovery_individual <- recovery |> filter(level == "individual")

individual_table <- recovery_individual |>
  group_by(run, parameter) |>
  summarise(pearson_r           = cor(true_value, median),
            mean_bias           = mean(median - true_value),
            ols_slope           = coef(lm(median ~ true_value))[2],
            median_posterior_sd = median(sd),
            coverage_95         = mean(covered),
            .groups = "drop")

# Correlation of sigma and tau errors per run (a trade-off between the two would show here)
error_correlation <- recovery_individual |>
  filter(parameter %in% c("sigma_subject_per_session", "u_tau_subject_per_session")) |>
  mutate(error = median - true_value) |>
  select(run, index, parameter, error) |>
  pivot_wider(names_from = parameter, values_from = error) |>
  group_by(run) |>
  summarise(r_error_sigma_tau = cor(sigma_subject_per_session, u_tau_subject_per_session))
individual_table <- individual_table |> left_join(error_correlation, by = "run")
print(individual_table, n = Inf, width = Inf)
write_csv(individual_table, file.path(output_dir, "13_individual_recovery.csv"))

# Consistency measures vs the true sigma of the same subject and session
df_true_sigma <- recovery_individual |>
  filter(parameter == "sigma_subject_per_session") |>
  select(run, index, true_sigma = true_value)
consistency_table <- recovery_individual |>
  filter(parameter %in% c("sigma_subject_per_session", "u_subject_per_session_sd",
                          "choice_prediction", "choice_prediction_symptoms")) |>
  inner_join(df_true_sigma, by = c("run", "index")) |>
  group_by(run, parameter) |>
  summarise(r_true_sigma_vs_true_measure      = cor(true_sigma, true_value),
            r_true_sigma_vs_recovered_measure = cor(true_sigma, median),
            .groups = "drop")
print(consistency_table, n = Inf, width = Inf)
write_csv(consistency_table, file.path(output_dir, "13_consistency_measures.csv"))

# Figure: sigma, tau, item utilities
figure_labels <- c("sigma_subject_per_session" = "sigma", "u_tau_subject_per_session" = "tau",
                   "u_subject_per_session" = "Item utilities")
df_figure <- recovery_individual |>
  filter(parameter %in% names(figure_labels)) |>
  mutate(panel = factor(figure_labels[parameter], levels = figure_labels))
df_labels <- individual_table |>
  filter(parameter %in% names(figure_labels)) |>
  mutate(panel = factor(figure_labels[parameter], levels = figure_labels),
         label = sprintf("[Pearson r = %.2f]", pearson_r))

figure_4 <- ggplot(df_figure, aes(x = true_value, y = median)) +
  geom_blank(aes(x = median, y = true_value)) +   # same range on x and y in every panel
  geom_point(colour = "#4477AA", alpha = 0.3, size = 1) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = "#EE6677", linewidth = 0.8) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.6) +
  geom_text(data = df_labels, aes(x = Inf, y = Inf, label = label),
            hjust = 1.05, vjust = 1.4, size = 3.2, colour = "grey30") +
  facet_wrap(run ~ panel, scales = "free", ncol = 3,
             labeller = labeller(run = setNames(sprintf("Run %d", seq_along(run_names)), run_names),
                                 .multi_line = FALSE)) +   # full run labels are in the caption
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), aspect.ratio = 1) +
  labs(x = "True value (subject per session)", y = "Posterior median")

saveRDS(figure_4, file.path(artifacts_dir, "figure_4.rds"))
plot_name <- "13_individual_recovery"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = figure_4, width = 10, height = 10, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = figure_4, width = 10, height = 10, dpi = 300, bg = "white")
