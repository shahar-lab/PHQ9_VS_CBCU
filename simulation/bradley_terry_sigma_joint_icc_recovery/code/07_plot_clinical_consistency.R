#### PLOT TRUE CLINICAL CONSISTENCY READ-OUTS ####
# reads:  artifacts/<run>/true_subject_session.rds, true_clinical.rds
# writes: output/PNG/07_clinical_consistency_<run>.png,
#         artifacts/<run>/figure_clinical_consistency.rds
#
# Row 1-2: consistency measures vs true sigma; Session 1/2 overlaid (colour).
# Discriminability panel kept with its own legend (contrast colours): max vs Q1 /
# median / Q3 / Q4, Q4 = second-highest item utility. Sessions as linetype.

pal_session <- c("Session 1" = "#4477AA", "Session 2" = "#EE6677")
pal_contrast <- c(
  "max vs Q1"     = "#228833",
  "max vs median" = "#66CCEE",
  "max vs Q3"     = "#4477AA",
  "max vs Q4"     = "#EE6677"    # Q4 = 2nd-highest item (not the max)
)

# ASSUMED[scatter craft]: same panel size as utility scatters in step 02
scatter_point_size <- 0.9
scatter_r_size     <- 2.2
scatter_base_size  <- 9
panel_w_in         <- 2.5
panel_h_in         <- 2.5

measure_specs <- tibble(
  measure = c(
    "u_subject_per_session_sd",
    "choice_prediction",
    "choice_prediction_symptoms",
    "choice_prediction_max"
  ),
  label = c(
    "utility SD",
    "choice prediction",
    "choice prediction (symptoms)",
    "mean P(max)"
  )
)

disc_specs <- tibble(
  measure = c("disc_max_q1", "disc_max_median", "disc_max_q3", "disc_max_q4"),
  label   = c("max vs Q1", "max vs median", "max vs Q3", "max vs Q4")
)

plot_measure_vs_sigma_sessions <- function(df, xlab, ylab) {
  df <- df[complete.cases(df$sigma, df$measure_value), ]
  x_breaks <- round(seq(min(df$sigma), max(df$sigma), length.out = 4), 2)
  y_breaks <- round(seq(min(df$measure_value), max(df$measure_value), length.out = 4), 2)

  r_by_session <- df |>
    group_by(session_label) |>
    summarise(r = cor(sigma, measure_value, method = "pearson"), .groups = "drop")
  r_label <- paste(
    sprintf("%s [r = %.2f]", r_by_session$session_label, r_by_session$r),
    collapse = "\n"
  )

  ggplot(df, aes(x = sigma, y = measure_value, colour = session_label)) +
    geom_point(alpha = 0.65, size = scatter_point_size) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = 0.6) +
    annotate("text", x = Inf, y = Inf, label = r_label,
             hjust = 1.05, vjust = 1.2, size = scatter_r_size, colour = "grey30",
             lineheight = 0.95) +
    scale_colour_manual(values = pal_session, name = NULL) +
    scale_x_continuous(breaks = x_breaks) +
    scale_y_continuous(breaks = y_breaks) +
    theme_minimal(base_size = scatter_base_size) +
    theme(panel.grid.minor = element_blank(),
          aspect.ratio = 1,
          legend.position = "top",
          plot.title = element_text(size = scatter_base_size, face = "bold"),
          axis.title = element_text(size = scatter_base_size - 1),
          plot.margin = margin(2, 2, 2, 2)) +
    labs(x = xlab, y = ylab)
}

plot_discriminability_vs_sigma <- function(df) {
  df <- df[complete.cases(df$sigma, df$measure_value), ]
  df$contrast <- factor(df$contrast, levels = disc_specs$label)
  x_breaks <- round(seq(min(df$sigma), max(df$sigma), length.out = 4), 2)
  y_breaks <- round(seq(min(df$measure_value), max(df$measure_value), length.out = 4), 2)

  r_by_contrast <- df |>
    group_by(contrast) |>
    summarise(r = cor(sigma, measure_value, method = "pearson"), .groups = "drop")
  r_label <- paste(
    sprintf("%s [r = %.2f]", r_by_contrast$contrast, r_by_contrast$r),
    collapse = "\n"
  )

  ggplot(df, aes(x = sigma, y = measure_value,
                 colour = contrast, linetype = session_label)) +
    geom_point(alpha = 0.45, size = scatter_point_size) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = 0.7) +
    annotate("text", x = Inf, y = Inf, label = r_label,
             hjust = 1.05, vjust = 1.15, size = scatter_r_size - 0.3, colour = "grey30",
             lineheight = 0.92) +
    scale_colour_manual(values = pal_contrast, name = "Contrast") +
    scale_linetype_manual(values = c("Session 1" = "solid", "Session 2" = "dashed"),
                          name = "Session") +
    scale_x_continuous(breaks = x_breaks) +
    scale_y_continuous(breaks = y_breaks) +
    theme_minimal(base_size = scatter_base_size) +
    theme(panel.grid.minor = element_blank(),
          aspect.ratio = 1,
          legend.position = "right",
          legend.box = "vertical",
          plot.title = element_text(size = scatter_base_size, face = "bold"),
          axis.title = element_text(size = scatter_base_size - 1),
          plot.margin = margin(2, 2, 2, 2)) +
    labs(x = "True sigma", y = "P(prefer max over ref)",
         title = "discriminability (profile)",
         subtitle = "Q4 = 2nd-highest item (not the max)")
}

for (run_index in seq_along(run_names)) {
  run_name             <- run_names[run_index]
  n_subjects           <- as.integer(n_subjects_runs[[run_name]])
  run_dir              <- file.path(artifacts_dir, run_name)
  true_subject_session <- readRDS(file.path(run_dir, "true_subject_session.rds"))
  true_clinical        <- readRDS(file.path(run_dir, "true_clinical.rds"))

  df_long <- tibble()
  for (j in 1:n_sessions) {
    for (m in seq_len(nrow(measure_specs))) {
      measure_name <- measure_specs$measure[m]
      df_long <- bind_rows(df_long, tibble(
        subject       = seq_len(n_subjects),
        session_label = paste("Session", j),
        measure       = measure_name,
        measure_label = measure_specs$label[m],
        sigma         = true_subject_session$sigma_subject_per_session[, j],
        measure_value = true_clinical[[measure_name]][, j]
      ))
    }
  }

  df_disc <- tibble()
  for (j in 1:n_sessions) {
    for (d in seq_len(nrow(disc_specs))) {
      df_disc <- bind_rows(df_disc, tibble(
        subject       = seq_len(n_subjects),
        session_label = paste("Session", j),
        contrast      = disc_specs$label[d],
        sigma         = true_subject_session$sigma_subject_per_session[, j],
        measure_value = true_clinical[[disc_specs$measure[d]]][, j]
      ))
    }
  }

  panels_main <- list()
  for (m in seq_len(nrow(measure_specs))) {
    df_panel <- df_long |> filter(measure == measure_specs$measure[m])
    panels_main[[m]] <- plot_measure_vs_sigma_sessions(
      df_panel, "True sigma", measure_specs$label[m]
    ) + labs(title = measure_specs$label[m])
  }
  # Keep session legends collected for the four sigma panels only — do not merge
  # with the discriminability colour scale (that was wiping the contrast legend).
  p_main <- wrap_plots(panels_main, ncol = 2, guides = "collect") &
    theme(legend.position = "top")

  p_disc <- plot_discriminability_vs_sigma(df_disc)

  p_consistency <- p_main / p_disc +
    plot_layout(heights = c(2, 1.15)) +
    plot_annotation(
      title = run_labels[run_index],
      subtitle = paste(
        "Clinical consistency vs true sigma;",
        "discriminability = P(prefer max over Q1 / median / Q3 / Q4), Q4 = 2nd-highest item"
      )
    )

  ggsave(file.path(output_png_dir, paste0("07_clinical_consistency_", run_names[run_index], ".png")),
         plot = p_consistency,
         width = 2 * panel_w_in + 1.2,
         height = 3 * panel_h_in + 0.8,
         dpi = 300, bg = "white")
  saveRDS(p_consistency, file.path(run_dir, "figure_clinical_consistency.rds"))
}
