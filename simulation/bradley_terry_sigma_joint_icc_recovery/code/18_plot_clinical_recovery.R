#### FIGURE: CLINICAL READOUT RECOVERY (TRUE VS POSTERIOR) ####
# reads:  artifacts/recovery.rds
# writes: output/PNG/18_clinical_recovery_<run>.png,
#         artifacts/<run>/figure_clinical_recovery.rds
#
# Person-level clinical quantities: true (x) vs posterior median (y), one panel each.
# Item-level overall / pairwise / offer-rate are pooled across items in three extra panels.

recovery <- readRDS(file.path(artifacts_dir, "recovery.rds"))

plot_runs <- if (exists("fit_run_names")) fit_run_names else run_names
plot_runs <- plot_runs[plot_runs %in% unique(recovery$run)]

person_params <- c(
  "u_subject_per_session_sd", "choice_prediction", "choice_prediction_max",
  "choice_prediction_symptoms", "disc_max_q1", "disc_max_median", "disc_max_q3", "disc_max_q4",
  "u_tau_none_probability", "u_sym_above_tau_count"
)
item_params <- c("u_sym_overall_probability", "u_sym_pairwise_probability", "u_sym_offer_choice_rate")

panel_labels <- c(
  u_subject_per_session_sd   = "Utility SD",
  choice_prediction          = "P(chosen)",
  choice_prediction_max      = "P(max)",
  choice_prediction_symptoms = "P(chosen | A/B)",
  disc_max_q1                = "Disc max–Q1",
  disc_max_median            = "Disc max–median",
  disc_max_q3                = "Disc max–Q3",
  disc_max_q4                = "Disc max–Q4",
  u_tau_none_probability     = "P(None)",
  u_sym_above_tau_count      = "Above-tau count",
  u_sym_overall_probability  = "Overall (items pooled)",
  u_sym_pairwise_probability = "Pairwise (items pooled)",
  u_sym_offer_choice_rate    = "Offer choice rate (pooled)"
)

for (run_name in plot_runs) {
  df <- recovery |>
    filter(run == run_name, level == "individual",
           parameter %in% c(person_params, item_params)) |>
    mutate(panel = factor(panel_labels[parameter], levels = panel_labels[c(person_params, item_params)]))

  df_r <- df |>
    group_by(panel) |>
    summarise(
      r = {
        ok <- is.finite(true_value) & is.finite(median)
        if (sum(ok) > 2 && stats::sd(true_value[ok]) > 0) stats::cor(true_value[ok], median[ok]) else NA_real_
      },
      .groups = "drop"
    ) |>
    mutate(label = ifelse(is.na(r), "[r = —]", sprintf("[r = %.2f]", r)))

  p <- ggplot(df, aes(x = true_value, y = median)) +
    geom_blank(aes(x = median, y = true_value)) +
    geom_point(colour = "#4477AA", alpha = 0.2, size = 0.55) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = "#EE6677", linewidth = 0.55) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.45) +
    geom_text(data = df_r, aes(x = Inf, y = Inf, label = label),
              hjust = 1.05, vjust = 1.4, size = 2.3, colour = "grey30") +
    facet_wrap(~ panel, scales = "free", ncol = 4) +
    theme_minimal(base_size = 10) +
    theme(panel.grid.minor = element_blank(), aspect.ratio = 1) +
    labs(x = "True clinical value", y = "Posterior median",
         title = run_labels[[run_name]])

  saveRDS(p, file.path(artifacts_dir, run_name, "figure_clinical_recovery.rds"))
  ggsave(file.path(output_png_dir, paste0("18_clinical_recovery_", run_name, ".png")),
         plot = p, width = 11, height = 11, dpi = 300, bg = "white")
}
