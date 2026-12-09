#### PLOT THE GROUP DIFFERENCES ####
# reads:  artifacts/df_group_draws.rds
# writes: output/04_diagnosis_differences.{pdf,png}
#
# Lab effect posterior (plot-posterior.md), one panel per parameter (rows) and session (columns): the posterior
# of mean(Yes) - mean(No), slab + 90% interval, dashed zero line, [median, pd]. Each row's x range is symmetric
# about 0 and shared by both sessions, so the two sessions can be compared by eye.
# ASSUMED[canvas 10 x 12 in: the posterior plot's 4 in height per row, three rows]

df_group_draws <- readRDS(file.path(artifacts_dir, "df_group_draws.rds"))

plot_difference <- function(param, session, max_abs) {
  draws_diff <- df_group_draws$difference[df_group_draws$parameter == param & df_group_draws$session == session]
  med_val    <- median(draws_diff)
  pd_val     <- max(mean(draws_diff > 0), mean(draws_diff < 0)) * 100

  ggplot(data.frame(theta = draws_diff), aes(x = theta, y = 0)) +
    stat_slab(fill = "gray80") +
    stat_pointinterval(.width = ci_width, point_size = 3) +
    geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.7) +
    geom_vline(xintercept = med_val, linetype = "dashed", colour = "grey65", linewidth = 0.4) +
    annotate("text", x = med_val, y = Inf,
             label = sprintf("[median = %.2f, pd = %.2f%%]", med_val, pd_val),
             hjust = -0.05, vjust = 1.4, size = 3.2, colour = "grey40") +
    theme_minimal(base_size = 13) +
    theme(panel.grid   = element_blank(),
          axis.title.y = element_blank(),
          axis.text.y  = element_blank(),
          axis.ticks.y = element_blank(),
          axis.line.y  = element_blank(),
          axis.line.x  = element_line(colour = "grey30"),
          plot.title   = element_text(size = 12)) +
    labs(title = paste0(session_labels[session], " · ", parameter_labels[param]),
         x     = paste0("Difference in group means (diagnosis ", group_levels[1], " − ", group_levels[2], ")")) +
    coord_cartesian(xlim = c(-max_abs, max_abs), ylim = c(0, 1.3), clip = "off")
}

panels <- list()
for (param in names(parameter_labels)) {
  max_abs <- max(abs(df_group_draws$difference[df_group_draws$parameter == param]))  # shared by both sessions
  for (session in sessions) {
    panels[[paste(param, session)]] <- plot_difference(param, session, max_abs)
  }
}

p_final <- wrap_plots(panels, ncol = length(sessions)) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

plot_name <- "04_diagnosis_differences"

ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = 10, height = 12, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = 10, height = 12, dpi = 300, bg = "white")
