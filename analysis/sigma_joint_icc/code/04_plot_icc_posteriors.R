#### PLOT ICC POSTERIORS ####
# reads: artifacts/draws_population.rds · writes: output/04_icc_posteriors.{pdf,png}
#
# One panel per measure (None, the 15 symptom utilities, sigma); each overlays the
# consistency ICC (parameter) and the agreement ICC (derived). Bounded: x axis 0-1.
# Panel order follows the reliability table in the presentation (researcher's request, 2026-12-10).

draws_population <- readRDS(file.path(artifacts_dir, "draws_population.rds"))
draws_matrix     <- unclass(as_draws_matrix(draws_population))

icc_measures <- c(
  u_tau = "None utility (tau)",
  u_sym = "Symptom utilities (15 items, shared ICC)",
  sigma = "Choice consistency (sigma)"
)
pal <- c("Consistency" = "#0072B2", "Agreement" = "#E69F00")

icc_panels <- list()
for (measure in names(icc_measures)) {
  df_icc <- tibble(
    Consistency = draws_matrix[, paste0(measure, "_icc_consistency")],
    Agreement   = draws_matrix[, paste0(measure, "_icc_agreement")]
  ) |>
    pivot_longer(everything(), names_to = "icc_type", values_to = "icc") |>
    mutate(icc_type = factor(icc_type, levels = names(pal)))

  icc_stats <- df_icc |>
    group_by(icc_type) |>
    summarise(med = median(icc), .groups = "drop") |>
    mutate(label = sprintf("%s: [median = %.2f]", icc_type, med),
           # labels go left of the median line when it sits near 1, so they stay inside the panel
           label_hjust = if_else(med > 0.6, 1.05, -0.05))

  icc_panels[[measure]] <- ggplot(df_icc, aes(x = icc, y = 0, fill = icc_type, colour = icc_type)) +
    stat_slab(alpha = 0.50) +
    stat_pointinterval(.width = 0.90, point_size = 3) +
    geom_vline(data = icc_stats, aes(xintercept = med, colour = icc_type),
               linetype = "dashed", linewidth = 0.4, show.legend = FALSE) +
    geom_text(data = icc_stats, aes(x = med, y = Inf, label = label, colour = icc_type, hjust = label_hjust),
              vjust = seq(1.4, by = 1.4, length.out = nrow(icc_stats)),
              size = 3.2, show.legend = FALSE) +
    scale_fill_manual(values = pal, guide = guide_legend(override.aes = list(alpha = 0.7))) +
    scale_colour_manual(values = pal, guide = "none") +
    theme_minimal(base_size = 13) +
    theme(
      panel.grid             = element_blank(),
      axis.title.y           = element_blank(),
      axis.text.y            = element_blank(),
      axis.ticks.y           = element_blank(),
      axis.line.y            = element_blank(),
      axis.line.x            = element_line(colour = "grey30"),
      legend.position        = "inside",
      legend.position.inside = c(0, 0.95),
      legend.justification   = c("left", "top"),
      legend.background      = element_blank(),
      legend.key             = element_blank()
    ) +
    labs(x = paste0("ICC: ", icc_measures[[measure]]), fill = NULL) +
    coord_cartesian(xlim = c(0, 1), ylim = c(0, 1.3), clip = "off")
}

p_final <- wrap_plots(icc_panels, ncol = 1) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

# ASSUMED[canvas 10 x 10 for three stacked posterior panels]
plot_name <- "04_icc_posteriors"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = 10, height = 10, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = 10, height = 10, dpi = 300, bg = "white")
