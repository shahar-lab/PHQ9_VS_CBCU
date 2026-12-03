#### PLOT TAU AND SIGMA AGAINST PHQ-9 SUM, AND THEIR REGRESSION COEFFICIENTS ####
# reads:  artifacts/df_phq9_regression.rds, artifacts/fit_phq9_regression.rds
# writes: output/07_tau_sigma_by_phq9_sum.{pdf,png}
#
# A: tau / sigma vs PHQ-9 sum; B: sigma vs PHQ-9 sum (log y); OLS line and Pearson r per session.
# C: posterior of the two regression coefficients (step 05), log-odds per 1 SD, one baseline.

df_regression <- readRDS(file.path(artifacts_dir, "df_phq9_regression.rds")) |>
  mutate(sigma = exp(log_sigma))
fit <- readRDS(file.path(artifacts_dir, "fit_phq9_regression.rds"))

plot_measure_vs_phq9 <- function(df, measure, y_label, log_y = FALSE) {
  df_r <- df |>
    group_by(time) |>
    summarise(r = cor(phq9_sum, .data[[measure]], method = "pearson"), .groups = "drop")
  r_label <- paste(sprintf("%s [r = %.2f]", df_r$time, df_r$r), collapse = "\n")
  headroom <- expansion(mult = c(0.05, 0.2))   # room above the data for the r label

  p <- ggplot(df, aes(x = phq9_sum, y = .data[[measure]], colour = time)) +
    geom_point(alpha = 0.75, size = 1) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = 0.5) +
    annotate("text", x = Inf, y = Inf, label = r_label, hjust = 1.05, vjust = 1.3,
             size = pt(8), colour = "grey30", family = "Arial", lineheight = 0.9) +
    scale_colour_manual(values = pal_session, name = NULL) +
    scale_x_continuous(breaks = seq(0, phq9_max, by = 9), limits = c(0, phq9_max)) +
    theme_pub + theme(aspect.ratio = 1) +
    labs(x = "PHQ-9 sum score", y = y_label)
  # ASSUMED[sigma axis]: log scale with round ticks, as in figure 03
  if (log_y) p + scale_y_log10(breaks = c(0.5, 1, 2, 5, 10, 20), expand = headroom)
  else       p + scale_y_continuous(n.breaks = 5, expand = headroom)
}

p_tau   <- plot_measure_vs_phq9(df_regression, "tau_before_sigma", "Tau / sigma")
p_sigma <- plot_measure_vs_phq9(df_regression, "sigma", "Estimated sigma (log scale)", log_y = TRUE)

# C: coefficient posteriors, one shared baseline (lab posterior style); 66% and 95% intervals
coef_labels <- c("b_tau_z" = "tau", "b_log_sigma_z" = "log sigma")
pal_coef    <- setNames(c("#228833", "#CCBB44"), coef_labels)
df_coef <- as_draws_df(fit, variable = names(coef_labels)) |>
  as_tibble() |>
  select(all_of(names(coef_labels))) |>
  pivot_longer(everything(), names_to = "parameter", values_to = "theta") |>
  mutate(coefficient = factor(coef_labels[parameter], levels = coef_labels))
max_abs <- max(abs(range(df_coef$theta)))

p_coef <- ggplot(df_coef, aes(x = theta, y = 0, fill = coefficient, colour = coefficient)) +
  stat_slab(alpha = 0.5, colour = NA) +
  stat_pointinterval(.width = c(0.66, 0.95), point_size = 1.5, show.legend = FALSE,
                     position = position_dodge(width = 0.15)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.4) +
  scale_fill_manual(values = pal_coef, name = NULL,
                    guide = guide_legend(override.aes = list(alpha = 0.7))) +
  scale_colour_manual(values = pal_coef, guide = "none") +
  coord_cartesian(xlim = c(-max_abs, max_abs), ylim = c(-0.12, 1.6)) +   # headroom for the legend
  theme_pub +
  theme(panel.grid = element_blank(), aspect.ratio = 1,
        axis.title.y = element_blank(), axis.text.y = element_blank(),
        axis.line.x = element_line(colour = "grey30"),
        legend.position = "inside", legend.position.inside = c(1, 1),
        legend.justification = c("right", "top"), legend.key.size = unit(3, "mm"),
        legend.background = element_rect(fill = "white", colour = NA)) +
  labs(x = "Coefficient (log-odds per 1 SD)")

# Session legend once, under A; B none; C keeps its coefficient legend inside the panel
p_tau   <- p_tau   + theme(legend.position = "bottom", legend.margin = margin(0, 0, 0, 0))
p_sigma <- p_sigma + theme(legend.position = "none")

p_final <- (p_tau | p_sigma | p_coef) +
  plot_annotation(tag_levels = "A")

plot_name <- "07_tau_sigma_by_phq9_sum"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = 170,
       height = 75, units = "mm", device = cairo_pdf, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = 170,
       height = 75, units = "mm", dpi = 300, bg = "white")
