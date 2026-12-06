#### ICC DIFFERENCE: CBCU SYMPTOM UTILITIES - PHQ-9 ITEMS ####
# reads: artifacts/draws_population.rds, analysis/phq9_items_icc/output/04_icc_draws.csv
# writes: output/15_icc_difference_phq9.csv, output/15_icc_difference_phq9.{pdf,png}
#
# Difference = ICC(CBCU symptom profile) - ICC(PHQ-9 item profile), draw by draw, for the
# consistency and the agreement ICC. The two models are fitted separately, so draw k of one
# is paired with draw k of the other (8000 each). This treats the two posteriors as
# independent: the correlation between the ICCs (same participants) is not modelled.

draws_matrix <- unclass(as_draws_matrix(readRDS(file.path(artifacts_dir, "draws_population.rds"))))
df_phq9_icc  <- read_csv(file.path(phq9_icc_output_dir, "04_icc_draws.csv"), show_col_types = FALSE)
stopifnot(nrow(draws_matrix) == nrow(df_phq9_icc))

pal <- c("Consistency" = "#0072B2", "Agreement" = "#E69F00")

df_icc <- tibble(
  icc_type = factor(rep(names(pal), each = nrow(draws_matrix)), levels = names(pal)),
  cbcu     = c(draws_matrix[, "u_sym_icc_consistency"], draws_matrix[, "u_sym_icc_agreement"]),
  phq9     = c(df_phq9_icc$icc_consistency,            df_phq9_icc$icc_agreement)
) |>
  mutate(difference = cbcu - phq9)

#### TABLE ####

df_difference_table <- df_icc |>
  group_by(icc_type) |>
  summarise(
    icc_cbcu_median = median(cbcu),
    icc_phq9_median = median(phq9),
    median          = median(difference),
    lower_95        = quantile(difference, 0.025),
    upper_95        = quantile(difference, 0.975),
    p_above_0       = mean(difference > 0),
    pd_percent      = max(mean(difference > 0), mean(difference < 0)) * 100,
    n_draws         = n(),
    .groups         = "drop"
  )
print(df_difference_table)
write_csv(df_difference_table, file.path(output_dir, "15_icc_difference_phq9.csv"))

#### POSTERIOR PLOT ####

difference_stats <- df_difference_table |>
  mutate(label = sprintf("%s: [median = %.2f, pd = %.2f%%]", icc_type, median, pd_percent))

# A difference of two ICCs lies in [-1, 1]: its full range, symmetric about 0
p <- ggplot(df_icc, aes(x = difference, y = 0, fill = icc_type, colour = icc_type)) +
  stat_slab(alpha = 0.50) +
  stat_pointinterval(.width = 0.90, point_size = 3) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.7) +
  geom_vline(data = difference_stats, aes(xintercept = median, colour = icc_type),
             linetype = "dashed", linewidth = 0.4, show.legend = FALSE) +
  geom_text(data = difference_stats, aes(x = median, y = Inf, label = label, colour = icc_type),
            hjust = -0.05, vjust = seq(1.4, by = 1.4, length.out = nrow(difference_stats)),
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
    legend.position.inside = c(1, 0.95),
    legend.justification   = c("right", "top"),
    legend.background      = element_blank(),
    legend.key             = element_blank()
  ) +
  labs(x = "ICC difference (CBCU symptom utilities - PHQ-9 items)", fill = NULL) +
  coord_cartesian(xlim = c(-1, 1), ylim = c(0, 1.3), clip = "off")

plot_name <- "15_icc_difference_phq9"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 10, height = 4, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 10, height = 4, dpi = 300, bg = "white")
