#### PLOT SYMPTOMS RELATIVE TO TAU AGAINST PHQ-9 ####
# reads:  artifacts/08_symptom_count.rds, artifacts/08_symptom_items.rds, artifacts/08_rt_prediction.rds
# writes: output/09_symptoms_above_tau_vs_phq9.{pdf,png}
#
# 2 x 2 grid (researcher's request, 2026-12-03).
# A: number of the 15 symptoms above tau vs PHQ-9 sum; OLS line and Pearson r per session.
# B: PHQ-9 answer (0-3) to the item's parent question, items below vs above tau.
# C: the same answer against (u - tau) / sigma (before sigma); dashed line at tau (0).
# D: mean choice prediction (all options, step 02) vs mean RT; OLS line and Pearson r per session.

df_symptom_count <- readRDS(file.path(artifacts_dir, "08_symptom_count.rds"))
df_symptom_items <- readRDS(file.path(artifacts_dir, "08_symptom_items.rds")) |>
  # ASSUMED[overplotting]: sessions side by side within a group, plus jitter
  mutate(x_position = as.integer(above_tau) + if_else(time == "time1", -0.17, 0.17))
df_rt_prediction <- readRDS(file.path(artifacts_dir, "08_rt_prediction.rds"))

make_r_label <- function(df, x, y) {
  df_r <- df |> group_by(time) |> summarise(r = cor(.data[[x]], .data[[y]]), .groups = "drop")
  paste(sprintf("%s [r = %.2f]", df_r$time, df_r$r), collapse = "\n")
}

df_means <- df_symptom_items |>
  group_by(time, above_tau, x_position) |>
  summarise(mean_response = mean(phq9_response), n = n(), .groups = "drop")

p_count <- ggplot(df_symptom_count, aes(x = phq9_sum, y = n_above_tau, colour = time)) +
  geom_jitter(width = 0.2, height = 0.2, alpha = 0.75, size = 1) +   # integers on both axes
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = 0.5) +
  annotate("text", x = Inf, y = -Inf, label = make_r_label(df_symptom_count, "phq9_sum", "n_above_tau"),
           hjust = 1.05, vjust = -0.4, size = pt(8), colour = "grey30", family = "Arial", lineheight = 0.9) +
  scale_colour_manual(values = pal_session, name = NULL) +
  scale_x_continuous(breaks = seq(0, phq9_max, by = 9)) +
  scale_y_continuous(breaks = seq(0, n_items, by = 5)) +
  coord_cartesian(xlim = c(0, phq9_max), ylim = c(0, n_items + 3)) +   # zoom: OLS lines may pass 15
  theme_pub + theme(aspect.ratio = 1) +
  labs(x = "PHQ-9 sum score", y = "Symptoms above tau (of 15)")

# ASSUMED[summary marker]: session mean as a black-outlined point over the dots
p_likert <- ggplot(df_symptom_items, aes(x = x_position, y = phq9_response, colour = time)) +
  geom_jitter(width = 0.1, height = 0.25, alpha = 0.15, size = 0.5) +
  geom_point(data = df_means, aes(y = mean_response, fill = time), shape = 21,
             size = 2.5, colour = "black", stroke = 0.5) +
  scale_colour_manual(values = pal_session, name = NULL) +
  scale_fill_manual(values = pal_session, guide = "none") +
  guides(colour = "none") +   # session legend shown once, from A
  scale_x_continuous(breaks = 1:2, labels = levels(df_symptom_items$above_tau)) +
  scale_y_continuous(breaks = 0:3) +
  theme_pub + theme(aspect.ratio = 1, panel.grid.major.x = element_blank()) +
  labs(x = "Symptom utility relative to tau", y = "PHQ-9 response to that symptom")

p_continuous <- ggplot(df_symptom_items, aes(x = u_minus_tau_before_sigma, y = phq9_response, colour = time)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.4) +
  geom_jitter(width = 0, height = 0.25, alpha = 0.15, size = 0.5) +
  scale_colour_manual(values = pal_session, name = NULL) +
  guides(colour = "none") +
  scale_y_continuous(breaks = 0:3) +
  theme_pub + theme(aspect.ratio = 1, panel.grid.minor = element_blank()) +
  labs(x = "Symptom utility minus tau\n(before sigma: (u - tau) / sigma)",
       y = "PHQ-9 response to that symptom")

# ASSUMED[RT axis]: log scale with round ticks; per-person mean RT is right-skewed (0.8-19 s)
p_rt <- ggplot(df_rt_prediction, aes(x = mean_rt_s, y = cp_all, colour = time)) +
  geom_point(alpha = 0.75, size = 1) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = 0.5) +
  # ASSUMED[label position]: bottom-left, the empty corner; x = 0 is -Inf on the log axis
  annotate("text", x = 0, y = -Inf, label = make_r_label(df_rt_prediction, "mean_rt_s", "cp_all"),
           hjust = -0.05, vjust = -0.4, size = pt(8), colour = "grey30", family = "Arial", lineheight = 0.9) +
  scale_colour_manual(values = pal_session, name = NULL) +
  scale_x_log10(breaks = c(1, 2, 5, 10, 20)) +
  theme_pub + theme(aspect.ratio = 1) +
  labs(x = "Mean RT, s (log scale)", y = "Mean choice prediction\n(all options)")

p_final <- (p_count + p_likert + p_continuous + p_rt) +
  plot_layout(ncol = 2, guides = "collect") +
  plot_annotation(tag_levels = "A") &
  theme(legend.position = "bottom", legend.margin = margin(0, 0, 0, 0))

plot_name <- "09_symptoms_above_tau_vs_phq9"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = 140, height = 150,
       units = "mm", device = cairo_pdf, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = 140, height = 150,
       units = "mm", dpi = 300, bg = "white")
