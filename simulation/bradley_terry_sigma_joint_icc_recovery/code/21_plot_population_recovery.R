#### POPULATION RECOVERY: FREE PARAMETERS AND DERIVED AGREEMENT ICCS ####
# reads:  artifacts/<run>/draws_population.rds, artifacts/recovery.rds
# writes: output/PNG/21_free_population_<run>.png, output/PNG/21_derived_population_<run>.png
#
# X axes are a fixed plausible range, not the posterior's own span.
# ICC 0.5–1. Log-sigma location 0.5–2.5, scale 0–1.5, session effect −0.5–0.5.
# Every u_location panel shares −2–2 (prior SD = 1).

recovery <- readRDS(file.path(artifacts_dir, "recovery.rds"))
icc_free <- c("sigma_icc_consistency", "u_sym_icc_consistency", "u_tau_icc_consistency")
icc_free_labels <- c(
  sigma_icc_consistency = "sigma ICC", u_sym_icc_consistency = "item ICC",
  u_tau_icc_consistency = "tau ICC"
)
derived_names <- c("sigma_icc_agreement", "u_sym_icc_agreement", "u_tau_icc_agreement")
derived_labels <- c(
  sigma_icc_agreement = "sigma agreement", u_sym_icc_agreement = "item agreement",
  u_tau_icc_agreement = "tau agreement"
)
u_levels <- c(sprintf("Item %d", 1:n_items), "None")

slab_fixed <- function(df, df_true, title, xlab, xmin, xmax, breaks) {
  ggplot(df, aes(x = value, y = 0)) +
    stat_slab(fill = "gray80", normalize = "panels") +
    stat_pointinterval(.width = 0.90, point_size = 1.4) +
    geom_vline(data = df_true, aes(xintercept = true_value),
               linetype = "dotted", colour = "blue", linewidth = 0.7) +
    facet_wrap(~ panel) +
    scale_x_continuous(breaks = breaks, expand = expansion(mult = 0.08)) +
    coord_cartesian(xlim = c(xmin, xmax), ylim = c(0, 1.15)) +
    theme_minimal(base_size = 11) +
    theme(panel.grid = element_blank(), axis.title.y = element_blank(),
          axis.text.y = element_blank(), axis.ticks.y = element_blank(),
          axis.text.x = element_text(size = 8),
          panel.spacing.x = grid::unit(28, "pt"),
          plot.margin = margin(4, 14, 4, 14),
          axis.line.x = element_line(colour = "grey30")) +
    labs(x = xlab, title = title)
}

one_param <- function(draws, true_run, parameter, label, xmin, xmax, breaks, title, xlab) {
  slab_fixed(
    tibble(panel = label, value = draws[[parameter]]),
    tibble(panel = label, true_value = true_run$true_value[true_run$variable == parameter]),
    title, xlab, xmin, xmax, breaks
  )
}

plot_runs <- if (exists("fit_run_names")) fit_run_names else run_names
plot_runs <- plot_runs[file.exists(file.path(artifacts_dir, plot_runs, "draws_population.rds"))]

for (run_name in plot_runs) {
  draws <- as_tibble(readRDS(file.path(artifacts_dir, run_name, "draws_population.rds")))
  true_run <- recovery |> filter(run == run_name)

  p_loc <- one_param(draws, true_run, "sigma_location_logscale", "sigma location",
                     0.5, 2.5, c(0.5, 1.5, 2.5), run_labels[[run_name]], "log sigma")
  p_scale <- one_param(draws, true_run, "sigma_scale_logscale", "sigma scale",
                       0, 1.5, c(0, 0.75, 1.5), NULL, "log sigma")
  p_shift <- one_param(draws, true_run, "sigma_session_effect_logscale", "sigma session effect",
                       -0.5, 0.5, c(-0.5, 0, 0.5), NULL, "log sigma")

  df_icc <- draws |>
    select(all_of(icc_free)) |>
    pivot_longer(everything(), names_to = "parameter", values_to = "value") |>
    mutate(panel = factor(icc_free_labels[parameter], levels = icc_free_labels))
  true_icc <- true_run |>
    filter(variable %in% icc_free) |>
    transmute(panel = factor(icc_free_labels[variable], levels = icc_free_labels), true_value)
  p_icc <- slab_fixed(df_icc, true_icc, NULL, "Consistency ICC (0.5 to 1)", 0.5, 1, c(0.5, 0.75, 1))

  u_cols <- sprintf("u_location[%d]", 1:n_utilities)
  df_u <- draws |>
    select(all_of(u_cols)) |>
    pivot_longer(everything(), names_to = "variable", values_to = "value") |>
    mutate(
      k = as.integer(str_extract(variable, "\\d+")),
      panel = factor(if_else(k == none_index, "None", sprintf("Item %d", k)), levels = u_levels)
    )
  true_u <- true_run |>
    filter(parameter == "u_location") |>
    mutate(
      k = as.integer(str_extract(variable, "\\d+")),
      panel = factor(if_else(k == none_index, "None", sprintf("Item %d", k)), levels = u_levels)
    )
  p_u <- slab_fixed(df_u, true_u, NULL, "u_location (−2 to 2)", -2, 2, c(-2, 0, 2))

  p_free <- (p_loc | p_scale | p_shift) / p_icc / p_u + plot_layout(heights = c(1.15, 1.15, 3.4))
  ggsave(file.path(output_png_dir, paste0("21_free_population_", run_name, ".png")),
         plot = p_free, width = 12, height = 13, dpi = 300, bg = "white")

  df_derived <- draws |>
    select(all_of(derived_names)) |>
    pivot_longer(everything(), names_to = "parameter", values_to = "value") |>
    mutate(panel = factor(derived_labels[parameter], levels = derived_labels))
  true_derived <- true_run |>
    filter(variable %in% derived_names) |>
    transmute(panel = factor(derived_labels[variable], levels = derived_labels), true_value)
  p_derived <- slab_fixed(df_derived, true_derived, run_labels[[run_name]],
                          "Agreement ICC (0.5 to 1)", 0.5, 1, c(0.5, 0.75, 1))
  ggsave(file.path(output_png_dir, paste0("21_derived_population_", run_name, ".png")),
         plot = p_derived, width = 10, height = 3.6, dpi = 300, bg = "white")
}
