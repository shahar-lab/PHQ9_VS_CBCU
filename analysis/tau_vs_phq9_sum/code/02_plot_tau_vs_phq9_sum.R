#### PLOT TAU AGAINST PHQ-9 SUM ####
# reads: artifacts/df_tau_phq9.rds · writes: output/02_tau_vs_phq9_sum.{pdf,png}
#
# A: tau / sigma (before sigma) vs PHQ-9 sum; B: tau (after sigma) vs PHQ-9 sum.
# One dot per participant-session, OLS line and Pearson r per session.

df <- readRDS(file.path(artifacts_dir, "df_tau_phq9.rds"))

plot_tau_vs_phq9 <- function(df, measure, y_label) {
  df_r <- df |>
    group_by(time) |>
    summarise(r = cor(phq9_sum, .data[[measure]], method = "pearson"), .groups = "drop")
  r_label  <- paste(sprintf("%s [Pearson r = %.2f]", df_r$time, df_r$r), collapse = "\n")
  headroom <- expansion(mult = c(0.05, 0.2))   # room above the data for the r label

  ggplot(df, aes(x = phq9_sum, y = .data[[measure]], colour = time)) +
    geom_point(alpha = 0.75, size = 1) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = 0.5) +
    annotate("text", x = Inf, y = Inf, label = r_label, hjust = 1.05, vjust = 1.3,
             size = pt(8), colour = "grey30", family = "Arial", lineheight = 0.9) +
    scale_colour_manual(values = pal_session, name = NULL) +
    scale_x_continuous(breaks = seq(0, phq9_max, by = 9), limits = c(0, phq9_max)) +
    scale_y_continuous(n.breaks = 5, expand = headroom) +   # ASSUMED[y axis]: data range, ~5 ticks
    theme_pub + theme(aspect.ratio = 1) +
    labs(x = "PHQ-9 sum score", y = y_label)
}

p_tau_before <- plot_tau_vs_phq9(df, "tau_before_sigma", "Tau / sigma (before sigma)")
p_tau_after  <- plot_tau_vs_phq9(df, "tau", "Tau (after sigma)")

# One session legend for the figure, under the panels
p_final <- (p_tau_before | p_tau_after) +
  plot_layout(guides = "collect") +
  plot_annotation(tag_levels = "A") &
  theme(legend.position = "bottom", legend.margin = margin(0, 0, 0, 0))

plot_name <- "02_tau_vs_phq9_sum"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = 120,
       height = 68, units = "mm", device = cairo_pdf, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = 120,
       height = 68, units = "mm", dpi = 600, bg = "white")   # 600 dpi for the presentation slide
