#### PLOT UTILITY POPULATION POSTERIORS (16 PANELS EACH) ####
# reads: artifacts/draws_population.rds, artifacts/item_lookup.csv
# writes: output/08_u_location.{pdf,png}, output/08_u_session_effect.{pdf,png}
#
# As sigma_joint_icc step 06. Utilities before sigma (u_std), k = 1-15 symptoms, k = 16 None (tau).
# Both are sum-to-zero, so 0 is the average utility: x symmetric about 0 with a zero
# line, shared by all 16 panels. pd is shown for the session effect only.
# Panels are ordered by the median of u_location, lowest first (read left to right, top to
# bottom); both figures use this order so the panels line up.

draws_population <- readRDS(file.path(artifacts_dir, "draws_population.rds"))
draws_matrix     <- unclass(as_draws_matrix(draws_population))
df_item_lookup   <- read_csv(file.path(artifacts_dir, "item_lookup.csv"), show_col_types = FALSE)

utility_labels <- c(
  str_wrap(paste0(df_item_lookup$item_phq9, " · ", df_item_lookup$item_text), width = 32),
  "None (tau)"
)

location_median <- apply(draws_matrix[, paste0("u_location[", 1:n_utilities, "]")], 2, median)
labels_sorted   <- utility_labels[order(location_median)]

u_parameters <- c(
  u_location       = "Population utility location (before sigma)",
  u_session_effect = "Session effect on utility, time2 - time1 (before sigma)"
)

for (parameter in names(u_parameters)) {
  is_effect <- parameter == "u_session_effect"

  df_u <- as_tibble(draws_matrix[, paste0(parameter, "[", 1:n_utilities, "]")]) |>
    pivot_longer(everything(), names_to = "variable", values_to = "theta") |>
    mutate(k     = as.integer(str_extract(variable, "\\d+")),
           panel = factor(utility_labels[k], levels = labels_sorted))

  u_stats <- df_u |>
    group_by(panel) |>
    summarise(med = median(theta),
              pd  = max(mean(theta > 0), mean(theta < 0)) * 100,
              .groups = "drop") |>
    mutate(label = if (is_effect) sprintf("[median = %.2f, pd = %.1f%%]", med, pd)
                   else sprintf("[median = %.2f]", med))

  max_abs <- max(abs(range(df_u$theta)))

  p <- ggplot(df_u, aes(x = theta, y = 0)) +
    stat_slab(fill = "gray80", normalize = "panels") +
    stat_pointinterval(.width = 0.90, point_size = 1.5) +
    geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.5) +
    geom_vline(data = u_stats, aes(xintercept = med),
               linetype = "dashed", colour = "grey65", linewidth = 0.3) +
    geom_text(data = u_stats, aes(x = -max_abs, y = Inf, label = label),
              hjust = 0, vjust = 1.3, size = 2.4, colour = "grey40") +
    facet_wrap(~panel, ncol = 4) +
    theme_minimal(base_size = 10) +
    theme(
      panel.grid    = element_blank(),
      axis.title.y  = element_blank(),
      axis.text.y   = element_blank(),
      axis.ticks.y  = element_blank(),
      axis.line.y   = element_blank(),
      axis.line.x   = element_line(colour = "grey30"),
      strip.text    = element_text(size = 7.5, hjust = 0),
      panel.spacing = unit(1.5, "lines")
    ) +
    labs(x = u_parameters[[parameter]]) +
    coord_cartesian(xlim = c(-max_abs, max_abs), ylim = c(0, 1.3), clip = "off")

  # ASSUMED[4 x 4 facet grid, 10 x 10 in, as sigma_joint_icc; median label at the left edge]
  plot_name <- paste0("08_", parameter)
  ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 10, height = 10, bg = "white")
  ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 10, height = 10, dpi = 300, bg = "white")
}
