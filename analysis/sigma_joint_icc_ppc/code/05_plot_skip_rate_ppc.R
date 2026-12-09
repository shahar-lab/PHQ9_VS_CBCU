#### PLOT OBSERVED VS SIMULATED SKIP RATE ####
# reads: artifacts/df_ppc_skip.rds
# writes: output/05_ppc_skip_rate.{pdf,png}
#
# One point per participant-session: x = observed share of the 105 trials answered None,
# y = simulated median with its 90% predictive interval. Checks the None utility (tau).

df <- readRDS(file.path(artifacts_dir, "df_ppc_skip.rds"))

# Same scale on both axes: one range from the observed values and the interval ends, floored at 0
shared_limits <- c(0, max(c(df$observed, df$sim_upper)))
axis_breaks   <- round(seq(shared_limits[1], shared_limits[2], length.out = 4), 2)

pearson_r     <- cor(df$observed, df$sim_median, method = "pearson")
share_outside <- mean(df$outside)
panel_label   <- sprintf("[Pearson r = %.2f]\n[outside %.0f%%: %.0f%%]",
                         pearson_r, interval_width * 100, share_outside * 100)

p <- ggplot(df, aes(x = observed, y = sim_median, colour = time)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.6) +
  geom_linerange(aes(ymin = sim_lower, ymax = sim_upper), alpha = 0.3, linewidth = 0.4) +
  geom_point(alpha = 0.75, size = 2) +
  geom_smooth(aes(x = observed, y = sim_median), inherit.aes = FALSE,
              method = "lm", formula = y ~ x, se = FALSE, colour = "#000000", linewidth = 0.8) +
  # ASSUMED[label corner]: top-left, because the top-right corner is where the points meet the equality line
  annotate("text", x = -Inf, y = Inf, label = panel_label,
           hjust = -0.05, vjust = 1.4, size = 3.5, colour = "grey30") +
  scale_colour_manual(values = session_colours, name = NULL) +
  scale_x_continuous(breaks = axis_breaks) +
  scale_y_continuous(breaks = axis_breaks) +
  coord_equal(xlim = shared_limits, ylim = shared_limits, clip = "off") +
  labs(x = "Observed skip rate (share of trials answered None)",
       y = paste0("Simulated skip rate (median and ", interval_width * 100, "% interval, 1000 draws)")) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        legend.position  = "bottom")

plot_name <- "05_ppc_skip_rate"

ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 10, height = 8, dpi = 300, bg = "white")
