#### PLOT TEST-RETEST OF THE PARTICIPANT ACQ ESTIMATES ####
# reads:  artifacts/05_acq_stability_pairs.rds, output/05_acq_stability.csv
# writes: output/06_acq_stability.{pdf,png}
#
# Same-scale test-retest scatter (figures/scatter.md): x = time1, y = time2, one dot per participant,
# coord_equal with shared limits and ticks, dashed identity line, OLS line, Pearson r top-right.
# A: participant intercept (ACQ index); B: participant slope on B_phq9. Ordinal fits.

df_pairs     <- readRDS(file.path(artifacts_dir, "05_acq_stability_pairs.rds"))
df_stability <- read_csv(file.path(output_dir, "05_acq_stability.csv"), show_col_types = FALSE)

axis_labels <- c(acq_intercept = "Participant intercept (ACQ index)",
                 acq_slope     = "Participant slope on CBCU burden")

plot_test_retest <- function(which_estimate) {
  d         <- filter(df_pairs, estimate == which_estimate)
  pearson_r <- df_stability |> filter(estimate == which_estimate, method == "pearson") |> pull(r)

  shared_limits <- range(c(d$time1, d$time2))
  axis_breaks   <- pretty(shared_limits, n = 5)   # round values (whole numbers where the range allows)
  axis_breaks   <- axis_breaks[axis_breaks >= shared_limits[1] & axis_breaks <= shared_limits[2]]

  ggplot(d, aes(x = time1, y = time2)) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.6) +
    geom_point(colour = "#4477AA", alpha = 0.75, size = 2) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = "#EE6677", linewidth = 0.8) +
    annotate("text", x = Inf, y = Inf, label = sprintf("[Pearson r = %.2f]", pearson_r),
             hjust = 1.05, vjust = 1.4, size = 3.5, colour = "grey30") +
    scale_x_continuous(breaks = axis_breaks) +
    scale_y_continuous(breaks = axis_breaks) +
    coord_equal(xlim = shared_limits, ylim = shared_limits, clip = "off") +
    theme_minimal(base_size = 13) +
    theme(panel.grid.minor = element_blank()) +
    labs(x = paste0(axis_labels[[which_estimate]], ", time1"),
         y = paste0(axis_labels[[which_estimate]], ", time2"))
}

p_final <- (plot_test_retest("acq_intercept") | plot_test_retest("acq_slope")) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

# ASSUMED[canvas]: 10 x 5.5 in for two square panels side by side (lab default is 10 x 8)
plot_name <- "06_acq_stability"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final,
       width = 10, height = 5.5, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final,
       width = 10, height = 5.5, dpi = 300, bg = "white")
