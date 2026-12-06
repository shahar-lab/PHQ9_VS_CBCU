#### PLOT CHOICE AUC AND CHOICE PREDICTION AGAINST ESTIMATED SIGMA ####
# reads:  artifacts/choice_measures_by_participant_session.csv
# writes: output/03_choice_measures_vs_sigma.{pdf,png}
#
# Rows: all options; None vs symptom; A vs B given a symptom was chosen.
# Columns: choice AUC | mean choice prediction. One point per participant per session,
# time1/time2 coloured, loess per session on log-x. Publication size, fonts in pt at print size.

df_measures <- read_csv(file.path(artifacts_dir, "choice_measures_by_participant_session.csv"),
                        show_col_types = FALSE)

panel_specs <- tribble(
  ~measure,      ~y_label,
  "auc_all",     "Choice AUC\nall options",
  "cp_all",      "Mean choice prediction\nall options",
  "auc_none",    "Choice AUC\nNone vs symptom",
  "cp_none",     "Mean choice prediction\nNone vs symptom",
  "auc_symptom", "Choice AUC\nA vs B (symptom chosen)",
  "cp_symptom",  "Mean choice prediction\nA vs B (symptom chosen)"
)

x_breaks <- c(0.5, 1, 2, 5, 10, 20)   # round ticks, log scale, natural-sigma labels

plot_measure_vs_sigma <- function(df, measure, y_label) {
  df <- df[complete.cases(df$sigma, df[[measure]]), ]
  df_r <- df |>
    group_by(time) |>
    summarise(r = cor(sigma, .data[[measure]], method = "pearson"), .groups = "drop")
  r_label <- paste(sprintf("%s [r = %.2f]", df_r$time, df_r$r), collapse = "\n")

  ggplot(df, aes(x = sigma, y = .data[[measure]], colour = time)) +
    geom_point(alpha = 0.75, size = 1.2) +
    geom_smooth(method = "loess", formula = y ~ x, se = FALSE, linewidth = 0.5) +
    # ASSUMED[label position]: Pearson r bottom-right, the empty corner (points crowd the top)
    annotate("text", x = max(df$sigma), y = -Inf, label = r_label, hjust = 1, vjust = -0.4,
             size = pt(8), colour = "grey30", family = "Arial", lineheight = 0.9) +
    scale_colour_manual(values = pal_session, name = NULL) +
    scale_x_log10(breaks = x_breaks) +
    scale_y_continuous(n.breaks = 5) +
    theme_pub +
    theme(aspect.ratio = 1) +
    labs(x = "Estimated sigma (log scale)", y = y_label)
}

panels <- list()
for (m in seq_len(nrow(panel_specs))) {
  panels[[m]] <- plot_measure_vs_sigma(df_measures, panel_specs$measure[m], panel_specs$y_label[m])
}

p_final <- wrap_plots(panels, ncol = 2, byrow = TRUE) +
  plot_layout(guides = "collect") +
  plot_annotation(tag_levels = "A") &
  theme(legend.position = "bottom", legend.margin = margin(0, 0, 0, 0))

plot_name <- "03_choice_measures_vs_sigma"
width_mm  <- 120
height_mm <- 172
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = width_mm,
       height = height_mm, units = "mm", device = cairo_pdf, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = width_mm,
       height = height_mm, units = "mm", dpi = 300, bg = "white")
