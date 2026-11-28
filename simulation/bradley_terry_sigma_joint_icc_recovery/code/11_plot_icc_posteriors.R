#### FIGURE 2: ICC POSTERIORS (SIGMA, ITEM PROFILE, TAU) ####
# reads:  artifacts/<run>/draws_population.rds, artifacts/recovery.rds
# writes: output/11_icc_posteriors.{pdf,png}, artifacts/figure_2.rds
#
# Columns: ICC of sigma (log sigma), profile ICC of the 15 items (Hypothesis 1; agreement = eq. [2]),
# ICC of tau. Rows: runs. Consistency and agreement overlaid, each slab scaled to its own maximum,
# 90% interval; true values as dotted lines in the matching colour. ICCs on [0, 1].

recovery <- readRDS(file.path(artifacts_dir, "recovery.rds"))
pal_icc  <- c("Consistency" = "#228833", "Agreement" = "#EE6677")

icc_parameters <- tribble(
  ~parameter,              ~quantity,                ~type,
  "sigma_icc_consistency", "ICC of sigma",           "Consistency",
  "sigma_icc_agreement",   "ICC of sigma",           "Agreement",
  "u_sym_icc_consistency", "Profile ICC (15 items)", "Consistency",
  "u_sym_icc_agreement",   "Profile ICC (15 items)", "Agreement",
  "u_tau_icc_consistency", "ICC of tau",             "Consistency",
  "u_tau_icc_agreement",   "ICC of tau",             "Agreement"
) |>
  mutate(quantity = factor(quantity, levels = unique(quantity)),
         type     = factor(type, levels = names(pal_icc)))

df_draws <- tibble()
for (run_index in seq_along(run_names)) {
  draws_population <- readRDS(file.path(artifacts_dir, run_names[run_index], "draws_population.rds"))
  df_run <- as_tibble(draws_population) |>
    select(all_of(icc_parameters$parameter)) |>
    pivot_longer(everything(), names_to = "parameter", values_to = "value") |>
    mutate(run = run_names[run_index])
  df_draws <- bind_rows(df_draws, df_run)
}
df_draws <- df_draws |> left_join(icc_parameters, by = "parameter")

df_true <- recovery |>
  select(run, parameter, true_value) |>
  inner_join(icc_parameters, by = "parameter")

figure_2 <- ggplot(df_draws, aes(x = value, y = 0, fill = type, colour = type)) +
  stat_slab(alpha = 0.5, normalize = "groups") +
  stat_pointinterval(.width = 0.90, point_size = 2, position = position_dodge(width = 0.2)) +
  geom_vline(data = df_true, aes(xintercept = true_value, colour = type), linetype = "dotted", linewidth = 0.8) +
  facet_grid(run ~ quantity, labeller = labeller(run = setNames(str_wrap(run_labels, 22), names(run_labels)))) +
  scale_fill_manual(values = pal_icc, name = NULL) +
  scale_colour_manual(values = pal_icc, guide = "none") +
  scale_x_continuous(breaks = c(0, 0.25, 0.5, 0.75, 1), labels = c("0", "0.25", "0.5", "0.75", "1")) +
  coord_cartesian(xlim = c(0, 1), ylim = c(0, 1.1)) +
  theme_minimal(base_size = 13) +
  theme(panel.grid = element_blank(), axis.title.y = element_blank(), axis.text.y = element_blank(),
        axis.ticks.y = element_blank(), axis.line.x = element_line(colour = "grey30"),
        legend.position = "top", strip.text.y = element_text(angle = 0, hjust = 0)) +
  labs(x = "ICC")

saveRDS(figure_2, file.path(artifacts_dir, "figure_2.rds"))
plot_name <- "11_icc_posteriors"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = figure_2, width = 12, height = 7, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = figure_2, width = 12, height = 7, dpi = 300, bg = "white")
