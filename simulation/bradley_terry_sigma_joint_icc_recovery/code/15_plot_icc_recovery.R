#### FIGURE: ICC RECOVERY POINTS (PER RUN) ####
# reads:  artifacts/recovery.rds
# writes: output/PNG/15_icc_recovery_<run>.png, artifacts/15_icc_recovery.csv

recovery <- readRDS(file.path(artifacts_dir, "recovery.rds"))

icc_parameters <- tribble(
  ~parameter,              ~quantity,                 ~type,
  "sigma_icc_consistency", "sigma",                   "Consistency",
  "sigma_icc_agreement",   "sigma",                   "Agreement",
  "u_sym_icc_consistency", "Item profile (15 items)", "Consistency",
  "u_sym_icc_agreement",   "Item profile (15 items)", "Agreement",
  "u_tau_icc_consistency", "tau (None)",              "Consistency",
  "u_tau_icc_agreement",   "tau (None)",              "Agreement"
) |>
  mutate(quantity = factor(quantity, levels = unique(quantity)),
         type     = factor(type, levels = c("Consistency", "Agreement")))

icc_recovery_table <- recovery |>
  inner_join(icc_parameters, by = "parameter") |>
  mutate(run_label = run_labels[run]) |>
  select(run, run_label, quantity, type, parameter, true_value, median, lower, upper, covered) |>
  arrange(run, quantity, type)
print(icc_recovery_table, n = Inf, width = Inf)
write_csv(icc_recovery_table, file.path(artifacts_dir, "15_icc_recovery.csv"))

pal_quantity <- c("sigma" = "#4477AA", "Item profile (15 items)" = "#228833", "tau (None)" = "#EE6677")
plot_runs <- unique(icc_recovery_table$run)

for (run_name in plot_runs) {
  df <- icc_recovery_table |> filter(run == run_name)
  df_labels <- df |>
    group_by(type) |>
    summarise(label = sprintf("[coverage = %d/%d]", sum(covered), n()), .groups = "drop")

  p <- ggplot(df, aes(x = true_value, y = median, colour = quantity)) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.6) +
    geom_errorbar(aes(ymin = lower, ymax = upper), width = 0, linewidth = 0.8, alpha = 0.7) +
    geom_point(size = 2.5) +
    geom_text(data = df_labels, aes(x = 0.02, y = 0.98, label = label), inherit.aes = FALSE,
              hjust = 0, vjust = 1, size = 3.5, colour = "grey30") +
    facet_wrap(~ type) +
    scale_colour_manual(values = pal_quantity, name = NULL) +
    coord_equal(xlim = c(0, 1), ylim = c(0, 1)) +
    theme_minimal(base_size = 13) +
    theme(panel.grid.minor = element_blank(), legend.position = "top") +
    labs(x = "True ICC", y = "Posterior median ICC (95% interval)",
         title = run_labels[[run_name]])

  ggsave(file.path(output_png_dir, paste0("15_icc_recovery_", run_name, ".png")),
         plot = p, width = 9, height = 5, dpi = 300, bg = "white")
}
