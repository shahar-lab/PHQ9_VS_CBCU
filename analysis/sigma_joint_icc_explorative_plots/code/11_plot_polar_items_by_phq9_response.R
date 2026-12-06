#### PLOT THE DIFFERENCE BETWEEN THE TWO POLES OF EACH BIPOLAR PHQ-9 QUESTION ####
# reads:  artifacts/10_polar_differences.rds
# writes: output/11_polar_items_by_phq9_response.{pdf,png}
#
# One panel per bipolar question (3 sleep, 5 appetite, 8 psychomotor).
# x = (u_a - u_b) / sigma per participant-session, dashed line at no difference;
# y = PHQ-9 answer (0-3). Both sessions pooled.
# If one rating hides two symptoms, high answers should spread away from 0.

df_polar_diff <- readRDS(file.path(artifacts_dir, "10_polar_differences.rds"))

# ASSUMED[summary marker]: mean per answer, black-outlined, as in figure 09B
df_diff_means <- df_polar_diff |>
  group_by(panel_label, phq9_response) |>
  summarise(mean_x = mean(u_diff_before_sigma), .groups = "drop")

p_diff <- ggplot(df_polar_diff, aes(x = u_diff_before_sigma, y = phq9_response)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.4) +
  geom_jitter(width = 0, height = 0.15, alpha = 0.3, size = 0.6, colour = "grey30") +
  geom_point(data = df_diff_means, aes(x = mean_x), shape = 21, size = 2.3,
             fill = "white", colour = "black", stroke = 0.5) +
  facet_wrap(~ panel_label, nrow = 1) +
  scale_y_continuous(breaks = 0:3, limits = c(-0.5, 3.5)) +
  theme_pub +
  theme(aspect.ratio = 1, strip.text = element_text(size = 8, hjust = 0),
        panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
        panel.spacing.x = unit(5, "mm")) +
  labs(x = "Difference between the poles\n(before sigma: (u_a - u_b) / sigma)",
       y = "PHQ-9 response (0-3)",
       caption = sprintf("Participants with %s mean choice prediction >= %.0f%% (n = %d), both sessions",
                         consistency_session, 100 * consistency_cutoff,
                         n_distinct(df_polar_diff$prolific_id)))

plot_name <- "11_polar_items_by_phq9_response"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_diff, width = 170, height = 90,
       units = "mm", device = cairo_pdf, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_diff, width = 170, height = 90,
       units = "mm", dpi = 300, bg = "white")
