#### FIGURE: POPULATION SIGMA (PER RUN) ####
# reads:  artifacts/<run>/draws_population.rds, artifacts/recovery.rds
# writes: output/PNG/13_population_sigma_<run>.png

recovery         <- readRDS(file.path(artifacts_dir, "recovery.rds"))
sigma_population <- c("sigma_location_logscale", "sigma_scale_logscale", "sigma_session_effect_logscale")
param_labels <- c(
  sigma_location_logscale       = "location",
  sigma_scale_logscale          = "scale",
  sigma_session_effect_logscale = "session effect"
)

plot_runs <- if (exists("fit_run_names")) fit_run_names else run_names
plot_runs <- plot_runs[file.exists(file.path(artifacts_dir, plot_runs, "draws_population.rds"))]

for (run_name in plot_runs) {
  draws_population <- readRDS(file.path(artifacts_dir, run_name, "draws_population.rds"))
  df_draws <- as_tibble(draws_population) |>
    select(all_of(sigma_population)) |>
    pivot_longer(everything(), names_to = "parameter", values_to = "value")
  df_true <- recovery |>
    filter(run == run_name, parameter %in% sigma_population) |>
    select(parameter, true_value)

  df_limits <- df_draws |>
    group_by(parameter) |>
    summarise(low = min(value), high = max(value), .groups = "drop") |>
    mutate(
      low_plot = case_when(
        parameter == "sigma_session_effect_logscale" ~ -max(abs(c(low, high))),
        parameter == "sigma_scale_logscale" ~ max(0, low - 0.2 * (high - low)),
        TRUE ~ low - 0.2 * (high - low)
      ),
      high_plot = if_else(parameter == "sigma_session_effect_logscale",
                          max(abs(c(low, high))), high + 0.2 * (high - low))
    ) |>
    select(parameter, low_plot, high_plot) |>
    pivot_longer(-parameter, values_to = "value")

  p <- ggplot(df_draws, aes(x = value, y = 0)) +
    stat_slab(fill = "gray80", normalize = "panels") +
    stat_pointinterval(.width = 0.90, point_size = 2) +
    geom_vline(data = df_true, aes(xintercept = true_value),
               linetype = "dotted", colour = "blue", linewidth = 0.8) +
    geom_vline(data = tibble(parameter = "sigma_session_effect_logscale"), aes(xintercept = 0),
               linetype = "dashed", colour = "grey40", linewidth = 0.5) +
    geom_blank(data = df_limits, aes(x = value)) +
    facet_wrap(~ parameter, scales = "free_x", labeller = labeller(parameter = param_labels)) +
    theme_minimal(base_size = 13) +
    theme(panel.grid = element_blank(), axis.title.y = element_blank(), axis.text.y = element_blank(),
          axis.ticks.y = element_blank(), axis.line.x = element_line(colour = "grey30")) +
    labs(x = "Posterior (log sigma scale)", title = run_labels[[run_name]]) +
    coord_cartesian(ylim = c(0, 1.1))

  ggsave(file.path(output_png_dir, paste0("13_population_sigma_", run_name, ".png")),
         plot = p, width = 10, height = 3.5, dpi = 300, bg = "white")
}
