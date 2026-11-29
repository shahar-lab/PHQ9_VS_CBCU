#### INDIVIDUAL RECOVERY: SUBJECT-LEVEL SIGMA AND UTILITIES ####
# reads:  artifacts/recovery.rds
# writes: output/PNG/22_individual_subject_<run>.png
#
# True vs posterior median. One panel for sigma_subject, then one per utility
# (items 1–15 and None). Per-session quantities are not plotted.

recovery <- readRDS(file.path(artifacts_dir, "recovery.rds"))
panel_levels <- c("sigma", sprintf("Item %d", 1:n_items), "None")
plot_runs <- if (exists("fit_run_names")) fit_run_names else run_names
plot_runs <- plot_runs[plot_runs %in% unique(recovery$run)]

df <- recovery |>
  filter(parameter %in% c("sigma_subject", "u_sym_subject", "u_tau_subject"),
         run %in% plot_runs) |>
  mutate(
    k = case_when(
      parameter == "sigma_subject" ~ 0L,
      parameter == "u_tau_subject" ~ none_index,
      TRUE ~ as.integer(str_match(index, ",\\s*(\\d+)\\s*\\]")[, 2])
    ),
    panel = case_when(
      parameter == "sigma_subject" ~ "sigma",
      k == none_index ~ "None",
      TRUE ~ sprintf("Item %d", k)
    ),
    panel = factor(panel, levels = panel_levels)
  )

for (run_name in plot_runs) {
  df_run <- df |> filter(run == run_name)
  df_r <- df_run |>
    group_by(panel) |>
    summarise(label = sprintf("[r = %.2f]", cor(true_value, median)), .groups = "drop")

  p <- ggplot(df_run, aes(x = true_value, y = median)) +
    geom_blank(aes(x = median, y = true_value)) +
    geom_point(colour = "#4477AA", alpha = 0.3, size = 0.7) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = "#EE6677", linewidth = 0.6) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.5) +
    geom_text(data = df_r, aes(x = Inf, y = Inf, label = label),
              hjust = 1.05, vjust = 1.4, size = 2.4, colour = "grey30") +
    facet_wrap(~ panel, scales = "free", ncol = 4) +
    theme_minimal(base_size = 10) +
    theme(panel.grid.minor = element_blank(), aspect.ratio = 1) +
    labs(x = "True (subject)", y = "Posterior median", title = run_labels[[run_name]])

  ggsave(file.path(output_png_dir, paste0("22_individual_subject_", run_name, ".png")),
         plot = p, width = 10, height = 12, dpi = 300, bg = "white")
}
