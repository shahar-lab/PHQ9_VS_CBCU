#### FIGURE 1: POPULATION LOCATION AND SCALE ####
# reads:  artifacts/<run>/draws_population.rds, artifacts/recovery.rds
# writes: output/10_population_location.{pdf,png}, artifacts/figure_1.rds
#
# A: posterior of sigma_location_logscale, sigma_scale_logscale and sigma_session_effect_logscale per run, true value
#    as a dotted blue line. Location and scale: the draws' range +-20% (scale from 0 at most);
#    session effect: symmetric about 0.
# B: the 16 utility locations and 16 session effects: true vs posterior median, 95% interval.

recovery          <- readRDS(file.path(artifacts_dir, "recovery.rds"))
sigma_population  <- c("sigma_location_logscale", "sigma_scale_logscale", "sigma_session_effect_logscale")

df_sigma_draws <- tibble()
for (run_index in seq_along(run_names)) {
  draws_population <- readRDS(file.path(artifacts_dir, run_names[run_index], "draws_population.rds"))
  df_run <- as_tibble(draws_population) |>
    select(all_of(sigma_population)) |>
    pivot_longer(everything(), names_to = "parameter", values_to = "value") |>
    mutate(run = run_names[run_index])
  df_sigma_draws <- bind_rows(df_sigma_draws, df_run)
}
df_sigma_true <- recovery |> filter(parameter %in% sigma_population) |> select(run, parameter, true_value)

# x range per parameter (shared across runs), drawn with geom_blank
df_limits <- df_sigma_draws |>
  group_by(parameter) |>
  summarise(low = min(value), high = max(value)) |>
  mutate(low_plot  = case_when(parameter == "sigma_session_effect_logscale" ~ -max(abs(c(low, high))),
                               parameter == "sigma_scale_logscale"          ~ max(0, low - 0.2 * (high - low)),
                               TRUE                                         ~ low - 0.2 * (high - low)),
         high_plot = if_else(parameter == "sigma_session_effect_logscale", max(abs(c(low, high))), high + 0.2 * (high - low))) |>
  select(parameter, low_plot, high_plot) |>
  pivot_longer(-parameter, values_to = "value") |>
  expand_grid(run = run_names)

panel_a <- ggplot(df_sigma_draws, aes(x = value, y = 0)) +
  stat_slab(fill = "gray80", normalize = "panels") +
  stat_pointinterval(.width = 0.90, point_size = 2) +
  geom_vline(data = df_sigma_true, aes(xintercept = true_value), linetype = "dotted", colour = "blue", linewidth = 0.8) +
  geom_vline(data = tibble(parameter = "sigma_session_effect_logscale"), aes(xintercept = 0),
             linetype = "dashed", colour = "grey40", linewidth = 0.5) +
  geom_blank(data = df_limits, aes(x = value)) +
  facet_grid(run ~ parameter, scales = "free_x",
             labeller = labeller(run = setNames(str_wrap(run_labels, 22), names(run_labels)))) +
  theme_minimal(base_size = 13) +
  theme(panel.grid = element_blank(), axis.title.y = element_blank(), axis.text.y = element_blank(),
        axis.ticks.y = element_blank(), axis.line.x = element_line(colour = "grey30"),
        strip.text.y = element_text(angle = 0, hjust = 0), panel.spacing.x = unit(1.2, "lines")) +
  labs(x = "Posterior (log sigma scale)") +
  coord_cartesian(ylim = c(0, 1.1))

# B: utility locations and session effects
df_utilities <- recovery |>
  filter(parameter %in% c("u_location", "u_session_effect")) |>
  mutate(type = if_else(parameter == "u_location", "Location", "Session effect"))
utility_limits <- range(c(df_utilities$true_value, df_utilities$lower, df_utilities$upper))

panel_b <- ggplot(df_utilities, aes(x = true_value, y = median, colour = type)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.6) +
  geom_errorbar(aes(ymin = lower, ymax = upper), width = 0, alpha = 0.5) +
  geom_point(alpha = 0.75, size = 2) +
  facet_wrap(~ run, labeller = labeller(run = setNames(sprintf("Run %d", seq_along(run_names)), run_names))) +
  scale_colour_manual(values = c("Location" = "#4477AA", "Session effect" = "#EE6677"), name = "Utilities (16)") +
  coord_equal(xlim = utility_limits, ylim = utility_limits) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), legend.position = "top") +
  labs(x = "True value", y = "Posterior median (95% interval)")

figure_1 <- panel_a / panel_b + plot_layout(heights = c(1.3, 1)) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

saveRDS(figure_1, file.path(artifacts_dir, "figure_1.rds"))
plot_name <- "10_population_location"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = figure_1, width = 10, height = 10, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = figure_1, width = 10, height = 10, dpi = 300, bg = "white")
