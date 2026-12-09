#### PLOT ICC POSTERIORS ####
# reads: output/04_icc_draws.csv · writes: output/05_icc_posteriors.{pdf,png}
#
# Consistency and agreement ICC overlaid, colours as in analysis/sigma_joint_icc 04 and
# analysis/phq9_items_icc 05. Bounded: x axis 0-1.
# ASSUMED[labels left of the median, legend top left]: the ICC sits near 0.9, so labels to the
# right of the median would run past x = 1.

df_icc_draws <- read_csv(file.path(output_dir, "04_icc_draws.csv"), show_col_types = FALSE)

pal <- c("Consistency" = "#0072B2", "Agreement" = "#E69F00")

df_icc <- df_icc_draws |>
  select(Consistency = icc_consistency, Agreement = icc_agreement) |>
  pivot_longer(everything(), names_to = "icc_type", values_to = "icc") |>
  mutate(icc_type = factor(icc_type, levels = names(pal)))

icc_stats <- df_icc |>
  group_by(icc_type) |>
  summarise(med = median(icc), .groups = "drop") |>
  mutate(label = sprintf("%s: [median = %.2f]", icc_type, med))

p <- ggplot(df_icc, aes(x = icc, y = 0, fill = icc_type, colour = icc_type)) +
  stat_slab(alpha = 0.50) +
  stat_pointinterval(.width = 0.90, point_size = 3) +
  geom_vline(data = icc_stats, aes(xintercept = med, colour = icc_type),
             linetype = "dashed", linewidth = 0.4, show.legend = FALSE) +
  geom_text(data = icc_stats, aes(x = med, y = Inf, label = label, colour = icc_type),
            hjust = 1.05, vjust = seq(1.4, by = 1.4, length.out = nrow(icc_stats)),
            size = 3.2, show.legend = FALSE) +
  scale_fill_manual(values = pal, guide = guide_legend(override.aes = list(alpha = 0.7))) +
  scale_colour_manual(values = pal, guide = "none") +
  theme_minimal(base_size = 13) +
  theme(
    panel.grid             = element_blank(),
    axis.title.y           = element_blank(),
    axis.text.y            = element_blank(),
    axis.ticks.y           = element_blank(),
    axis.line.y            = element_blank(),
    axis.line.x            = element_line(colour = "grey30"),
    legend.position        = "inside",
    legend.position.inside = c(0, 0.95),
    legend.justification   = c("left", "top"),
    legend.background      = element_blank(),
    legend.key             = element_blank()
  ) +
  labs(x = "ICC: PHQ-9 sum score", fill = NULL) +
  coord_cartesian(xlim = c(0, 1), ylim = c(0, 1.3), clip = "off")

plot_name <- "05_icc_posteriors"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 10, height = 4, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 10, height = 4, dpi = 300, bg = "white")
