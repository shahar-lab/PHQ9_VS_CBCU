#### PLOT SIGMA POPULATION POSTERIORS ####
# reads: artifacts/draws_population.rds · writes: output/06_sigma_population.{pdf,png}
#
# As sigma_joint_icc step 05, without the session-effect panel (one session per fit).
# Two panels, each with its own x-axis case (plot-posterior rules):
#   location of log sigma  - other: the draws' range widened 20% at each end
#   scale of log sigma     - bounded below: from 0 to 20% of the range past the largest draw

draws_population <- readRDS(file.path(artifacts_dir, "draws_population.rds"))
draws_matrix     <- unclass(as_draws_matrix(draws_population))

plot_single_posterior <- function(draws, x_label, x_limits) {
  med_val <- median(draws)
  label   <- sprintf("[median = %.2f]", med_val)

  ggplot(tibble(theta = draws), aes(x = theta, y = 0)) +
    stat_slab(fill = "gray80") +
    stat_pointinterval(.width = 0.90, point_size = 3) +
    geom_vline(xintercept = med_val, linetype = "dashed", colour = "grey65", linewidth = 0.4) +
    annotate("text", x = med_val, y = Inf, label = label,
             hjust = -0.05, vjust = 1.4, size = 3.2, colour = "grey40") +
    theme_minimal(base_size = 13) +
    theme(
      panel.grid   = element_blank(),
      axis.title.y = element_blank(),
      axis.text.y  = element_blank(),
      axis.ticks.y = element_blank(),
      axis.line.y  = element_blank(),
      axis.line.x  = element_line(colour = "grey30")
    ) +
    labs(x = x_label) +
    coord_cartesian(xlim = x_limits, ylim = c(0, 1.3), clip = "off")
}

draws_location <- draws_matrix[, "sigma_location_logscale"]
draws_scale    <- draws_matrix[, "sigma_scale_logscale"]

range_location <- range(draws_location)
range_scale    <- range(draws_scale)

panel_location <- plot_single_posterior(
  draws_location, "Location of log sigma (sigma_location_logscale)",
  c(range_location[1] - 0.20 * diff(range_location), range_location[2] + 0.20 * diff(range_location)))
panel_scale <- plot_single_posterior(
  draws_scale, "SD of log sigma across subjects (sigma_scale_logscale)",
  c(0, range_scale[2] + 0.20 * diff(range_scale)))

p_final <- (panel_location / panel_scale) +
  plot_annotation(title = paste0("Session ", session_name, " (fitted alone)"), tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

# ASSUMED[canvas 10 x 7 for two stacked posterior panels; session named in the title]
plot_name <- "06_sigma_population"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = 10, height = 7, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = 10, height = 7, dpi = 300, bg = "white")
