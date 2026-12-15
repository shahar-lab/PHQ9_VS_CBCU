#### PLOT SIGMA POPULATION POSTERIORS ####
# reads: artifacts/draws_population.rds · writes: output/07_sigma_population.{pdf,png}
#
# As sigma_joint_icc step 05. Three panels, each with its own x-axis case (plot-posterior rules):
#   location of log sigma  - other: the draws' range widened 20% at each end
#   scale of log sigma     - bounded below: from 0 to 20% of the range past the largest draw
#   session effect         - effect: symmetric about 0, zero line, pd

draws_population <- readRDS(file.path(artifacts_dir, "draws_population.rds"))
draws_matrix     <- unclass(as_draws_matrix(draws_population))

plot_single_posterior <- function(draws, x_label, x_limits, is_effect) {
  med_val <- median(draws)
  label   <- sprintf("[median = %.2f]", med_val)
  if (is_effect) {
    pd_val <- max(mean(draws > 0), mean(draws < 0)) * 100
    label  <- sprintf("[median = %.2f, pd = %.2f%%]", med_val, pd_val)
  }

  p <- ggplot(tibble(theta = draws), aes(x = theta, y = 0)) +
    stat_slab(fill = "gray80") +
    stat_pointinterval(.width = 0.90, point_size = 3)
  if (is_effect) {
    p <- p + geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.7)
  }
  p +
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
draws_session  <- draws_matrix[, "sigma_session_effect_logscale"]

range_location <- range(draws_location)
range_scale    <- range(draws_scale)
max_abs        <- max(abs(range(draws_session)))

panel_location <- plot_single_posterior(
  draws_location, "Location of log sigma (sigma_location_logscale)",
  c(range_location[1] - 0.20 * diff(range_location), range_location[2] + 0.20 * diff(range_location)),
  is_effect = FALSE)
panel_scale <- plot_single_posterior(
  draws_scale, "SD of log sigma across subjects and sessions (sigma_scale_logscale)",
  c(0, range_scale[2] + 0.20 * diff(range_scale)),
  is_effect = FALSE)
panel_session <- plot_single_posterior(
  draws_session, "Session effect on log sigma, time2 - time1 (sigma_session_effect_logscale)",
  c(-max_abs, max_abs),
  is_effect = TRUE)

p_final <- (panel_location / panel_scale / panel_session) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

# ASSUMED[canvas 10 x 10 for three stacked posterior panels, as sigma_joint_icc]
plot_name <- "07_sigma_population"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = 10, height = 10, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = 10, height = 10, dpi = 300, bg = "white")
