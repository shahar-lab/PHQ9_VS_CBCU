#### FIGURE: ICC POSTERIORS (PER RUN) ####
# reads:  artifacts/<run>/draws_population.rds, artifacts/recovery.rds
# writes: output/PNG/14_icc_posteriors_<run>.png

recovery <- readRDS(file.path(artifacts_dir, "recovery.rds"))
pal_icc  <- c("Consistency" = "#228833", "Agreement" = "#EE6677")

icc_parameters <- tribble(
  ~parameter,              ~quantity,                ~type,
  "sigma_icc_consistency", "ICC of sigma",           "Consistency",
  "sigma_icc_agreement",   "ICC of sigma",           "Agreement",
  "u_sym_icc_consistency", "Profile ICC (15 items)", "Consistency",
  "u_sym_icc_agreement",   "Profile ICC (15 items)", "Agreement",
  "u_tau_icc_consistency", "ICC of tau",             "Consistency",
  "u_tau_icc_agreement",   "ICC of tau",             "Agreement"
) |>
  mutate(quantity = factor(quantity, levels = unique(quantity)),
         type     = factor(type, levels = names(pal_icc)))

plot_runs <- if (exists("fit_run_names")) fit_run_names else run_names
plot_runs <- plot_runs[file.exists(file.path(artifacts_dir, plot_runs, "draws_population.rds"))]

for (run_name in plot_runs) {
  draws_population <- readRDS(file.path(artifacts_dir, run_name, "draws_population.rds"))
  df_draws <- as_tibble(draws_population) |>
    select(all_of(icc_parameters$parameter)) |>
    pivot_longer(everything(), names_to = "parameter", values_to = "value") |>
    left_join(icc_parameters, by = "parameter")
  df_true <- recovery |>
    filter(run == run_name) |>
    select(parameter, true_value) |>
    inner_join(icc_parameters, by = "parameter")

  p <- ggplot(df_draws, aes(x = value, y = 0, fill = type, colour = type)) +
    stat_slab(alpha = 0.5, normalize = "groups") +
    stat_pointinterval(.width = 0.90, point_size = 2, position = position_dodge(width = 0.2)) +
    geom_vline(data = df_true, aes(xintercept = true_value, colour = type),
               linetype = "dotted", linewidth = 0.8) +
    facet_wrap(~ quantity, nrow = 1) +
    scale_fill_manual(values = pal_icc, name = NULL) +
    scale_colour_manual(values = pal_icc, guide = "none") +
    scale_x_continuous(breaks = c(0, 0.25, 0.5, 0.75, 1),
                       labels = c("0", "0.25", "0.5", "0.75", "1")) +
    coord_cartesian(xlim = c(0, 1), ylim = c(0, 1.1)) +
    theme_minimal(base_size = 13) +
    theme(panel.grid = element_blank(), axis.title.y = element_blank(), axis.text.y = element_blank(),
          axis.ticks.y = element_blank(), axis.line.x = element_line(colour = "grey30"),
          legend.position = "top") +
    labs(x = "ICC", title = run_labels[[run_name]])

  ggsave(file.path(output_png_dir, paste0("14_icc_posteriors_", run_name, ".png")),
         plot = p, width = 11, height = 3.8, dpi = 300, bg = "white")
}
