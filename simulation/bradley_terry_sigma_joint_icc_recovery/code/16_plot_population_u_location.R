#### FIGURE: POPULATION u_location RECOVERY (PER RUN) ####
# reads:  artifacts/recovery.rds
# writes: output/PNG/16_population_u_location_<run>.png

recovery <- readRDS(file.path(artifacts_dir, "recovery.rds"))
plot_runs <- if (exists("fit_run_names")) fit_run_names else run_names
plot_runs <- plot_runs[plot_runs %in% unique(recovery$run)]

for (run_name in plot_runs) {
  df_u <- recovery |>
    filter(run == run_name, parameter == "u_location") |>
    mutate(
      k = as.integer(str_extract(variable, "(?<=\\[)\\d+")),
      utility = if_else(k == none_index, "None", sprintf("Item %d", k)),
      utility = factor(utility, levels = c(sprintf("Item %d", 1:n_items), "None"))
    )
  lims <- range(c(df_u$true_value, df_u$lower, df_u$upper), na.rm = TRUE)

  p <- ggplot(df_u, aes(x = true_value, y = median)) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.5) +
    geom_errorbar(aes(ymin = lower, ymax = upper), width = 0, alpha = 0.7, colour = "#4477AA") +
    geom_point(size = 2, colour = "#4477AA") +
    facet_wrap(~ utility, ncol = 4) +
    coord_equal(xlim = lims, ylim = lims) +
    theme_minimal(base_size = 11) +
    theme(panel.grid.minor = element_blank()) +
    labs(x = "True u_location", y = "Posterior median (95% CI)",
         title = run_labels[[run_name]])

  ggsave(file.path(output_png_dir, paste0("16_population_u_location_", run_name, ".png")),
         plot = p, width = 10, height = 10, dpi = 300, bg = "white")
}
