#### PLOT OBSERVED VS SIMULATED SYMPTOM CHOICE SHARE ####
# reads: artifacts/df_ppc_share.rds, <fit job>/artifacts/item_lookup.csv, <fit job>/artifacts/draws_population.rds
# writes: output/04_ppc_item_share.{pdf,png}
#
# One point per participant-session: x = observed share of the item's 14 offers in which it
# was chosen, y = simulated median with its 90% predictive interval. Points on the dashed
# line are reproduced exactly. Panels ordered by the median of u_location, as in analysis/sigma_joint_icc.

df_ppc_share   <- readRDS(file.path(artifacts_dir, "df_ppc_share.rds"))
df_item_lookup <- read_csv(file.path(fit_artifacts_dir, "item_lookup.csv"), show_col_types = FALSE)
draws_matrix   <- unclass(as_draws_matrix(readRDS(file.path(fit_artifacts_dir, "draws_population.rds"))))

item_labels     <- str_wrap(paste0(df_item_lookup$item_phq9, " · ", df_item_lookup$item_text), width = 30)
location_median <- apply(draws_matrix[, paste0("u_location[", 1:n_items, "]")], 2, median)
labels_sorted   <- item_labels[order(location_median)]

df <- df_ppc_share |>
  mutate(panel = factor(item_labels[k], levels = labels_sorted))

df_labels <- df |>
  group_by(panel) |>
  summarise(r = cor(observed, sim_median, method = "pearson"),
            share_outside = mean(outside), .groups = "drop") |>
  mutate(label = sprintf("[Pearson r = %.2f]\n[outside %.0f%%: %.0f%%]",
                         r, interval_width * 100, share_outside * 100))

# Observed shares fall on steps of 1/14; a small horizontal jitter (same seed for the
# points and their intervals) separates participants with the same observed value
jitter <- position_jitter(width = 0.012, height = 0, seed = 1)

p <- ggplot(df, aes(x = observed, y = sim_median, colour = time)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.6) +
  geom_linerange(aes(ymin = sim_lower, ymax = sim_upper), position = jitter, alpha = 0.2, linewidth = 0.3) +
  geom_point(position = jitter, alpha = 0.75, size = 0.8) +
  geom_smooth(aes(x = observed, y = sim_median), inherit.aes = FALSE,
              method = "lm", formula = y ~ x, se = FALSE, colour = "#000000", linewidth = 0.6) +
  # ASSUMED[label corner]: top-left, because the top-right corner is where the points meet the equality line
  geom_text(data = df_labels, inherit.aes = FALSE, aes(x = 0, y = 1, label = label),
            hjust = 0, vjust = 1, size = 2.2, colour = "grey30", lineheight = 0.9) +
  facet_wrap(~panel, ncol = 5) +
  scale_colour_manual(values = session_colours, name = NULL) +
  scale_x_continuous(breaks = c(0, 0.5, 1)) +
  scale_y_continuous(breaks = c(0, 0.5, 1)) +
  coord_equal(xlim = c(0, 1), ylim = c(0, 1), clip = "off") +
  labs(x = "Observed share of offers in which the symptom was chosen",
       y = paste0("Simulated share (median and ", interval_width * 100, "% interval, 1000 draws)")) +
  theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(),
        strip.text       = element_text(size = 7, hjust = 0),
        panel.spacing    = unit(1, "lines"),
        legend.position  = "bottom")

plot_name <- "04_ppc_item_share"

ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 10, height = 8, dpi = 300, bg = "white")
