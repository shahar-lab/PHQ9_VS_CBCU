#### PLOT TRUE CLINICAL UTILITY AND BURDEN READ-OUTS ####
# reads:  artifacts/<run>/true_subject_session.rds, true_clinical.rds
# writes: output/PNG/08_clinical_utilities_sessions_<run>.png,
#         output/PNG/08_clinical_burden_sessions_<run>.png,
#         artifacts/<run>/figure_clinical_utilities_sessions.rds,
#         artifacts/<run>/figure_clinical_burden_sessions.rds
#
# Item grid: one row per item, four Session-1-vs-Session-2 panels —
#   true utility | pairwise probability | overall probability | offer-conditional choice rate.
# Person-level burden (separate figure): None probability and above-tau count, Session 1 vs 2.

pal_point <- "#4477AA"
pal_line  <- "#EE6677"

# ASSUMED[scatter craft / size]: slightly smaller than step-02 panels so a 15 x 4 grid fits
scatter_point_size <- 0.7
scatter_r_size     <- 1.8
scatter_base_size  <- 8
panel_w_in         <- 1.8
panel_h_in         <- 1.8

plot_session_scatter <- function(df, x_col, y_col, xlab, ylab) {
  df <- df[complete.cases(df[[x_col]], df[[y_col]]), ]
  shared_limits <- range(c(df[[x_col]], df[[y_col]]))
  axis_breaks   <- round(seq(shared_limits[1], shared_limits[2], length.out = 4), 2)
  pearson_r     <- cor(df[[x_col]], df[[y_col]], method = "pearson")

  ggplot(df, aes(x = .data[[x_col]], y = .data[[y_col]])) +
    geom_point(colour = pal_point, alpha = 0.65, size = scatter_point_size) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = pal_line, linewidth = 0.5) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.4) +
    annotate("text", x = Inf, y = Inf, label = sprintf("[r = %.2f]", pearson_r),
             hjust = 1.05, vjust = 1.4, size = scatter_r_size, colour = "grey30") +
    scale_x_continuous(breaks = axis_breaks) +
    scale_y_continuous(breaks = axis_breaks) +
    coord_equal(xlim = shared_limits, ylim = shared_limits, clip = "off") +
    theme_minimal(base_size = scatter_base_size) +
    theme(panel.grid.minor = element_blank(),
          plot.title = element_text(size = scatter_base_size, face = "bold"),
          axis.title = element_text(size = scatter_base_size - 1),
          plot.margin = margin(1, 1, 1, 1)) +
    labs(x = xlab, y = ylab)
}

column_specs <- tibble(
  kind  = c("utility", "pairwise", "overall", "offer_rate"),
  title = c("true utility", "pairwise probability", "overall probability", "offer choice rate")
)

for (run_index in seq_along(run_names)) {
  run_name             <- run_names[run_index]
  n_subjects           <- as.integer(n_subjects_runs[[run_name]])
  run_dir              <- file.path(artifacts_dir, run_name)
  true_subject_session <- readRDS(file.path(run_dir, "true_subject_session.rds"))
  true_clinical        <- readRDS(file.path(run_dir, "true_clinical.rds"))

  old_pngs <- list.files(
    output_png_dir,
    pattern = paste0("^08_clinical_.*_", run_names[run_index], "\\.png$"),
    full.names = TRUE
  )
  if (length(old_pngs) > 0) file.remove(old_pngs)
  old_rds <- list.files(
    run_dir,
    pattern = "^figure_clinical_(utilities|burden).*\\.rds$",
    full.names = TRUE
  )
  if (length(old_rds) > 0) file.remove(old_rds)

  #### Item grid: 15 rows x 4 columns ####

  item_panels <- vector("list", n_items * nrow(column_specs))
  panel_i <- 0L
  for (k in 1:n_items) {
    for (c in seq_len(nrow(column_specs))) {
      panel_i <- panel_i + 1L
      kind <- column_specs$kind[c]
      df_k <- switch(
        kind,
        utility = tibble(
          session_1 = true_subject_session$u_subject_per_session[, 1L, k],
          session_2 = true_subject_session$u_subject_per_session[, 2L, k]
        ),
        pairwise = tibble(
          session_1 = true_clinical$u_sym_pairwise_probability[, 1L, k],
          session_2 = true_clinical$u_sym_pairwise_probability[, 2L, k]
        ),
        overall = tibble(
          session_1 = true_clinical$u_sym_overall_probability[, 1L, k],
          session_2 = true_clinical$u_sym_overall_probability[, 2L, k]
        ),
        offer_rate = tibble(
          session_1 = true_clinical$u_sym_offer_choice_rate[, 1L, k],
          session_2 = true_clinical$u_sym_offer_choice_rate[, 2L, k]
        )
      )
      title_k <- if (c == 1L) sprintf("item %d · %s", k, column_specs$title[c]) else column_specs$title[c]
      item_panels[[panel_i]] <- plot_session_scatter(
        df_k, "session_1", "session_2", "Session 1", "Session 2"
      ) + labs(title = title_k)
    }
  }

  p_utilities <- wrap_plots(item_panels, ncol = nrow(column_specs)) +
    plot_annotation(
      title = run_labels[run_index],
      subtitle = paste(
        "Per item: Session 1 vs Session 2 of true utility, pairwise probability,",
        "overall probability, and empirical offer-conditional choice rate"
      )
    )

  ggsave(file.path(output_png_dir, paste0("08_clinical_utilities_sessions_", run_names[run_index], ".png")),
         plot = p_utilities,
         width = nrow(column_specs) * panel_w_in,
         height = n_items * panel_h_in + 0.6,
         dpi = 300, bg = "white")
  saveRDS(p_utilities, file.path(run_dir, "figure_clinical_utilities_sessions.rds"))

  #### Person-level burden (separate figure) ####

  df_none <- tibble(
    session_1 = true_clinical$u_tau_none_probability[, 1L],
    session_2 = true_clinical$u_tau_none_probability[, 2L]
  )
  df_above <- tibble(
    session_1 = true_clinical$u_sym_above_tau_count[, 1L],
    session_2 = true_clinical$u_sym_above_tau_count[, 2L]
  )

  panel_none  <- plot_session_scatter(df_none, "session_1", "session_2", "Session 1", "Session 2") +
    labs(title = "None probability (lower = more burden)")
  panel_above <- plot_session_scatter(df_above, "session_1", "session_2", "Session 1", "Session 2") +
    labs(title = "Symptoms above None (count)")

  p_burden <- (panel_none | panel_above) +
    plot_annotation(
      title = run_labels[run_index],
      subtitle = "Person-level burden: Session 1 vs Session 2"
    )

  ggsave(file.path(output_png_dir, paste0("08_clinical_burden_sessions_", run_names[run_index], ".png")),
         plot = p_burden,
         width = 2 * 2.5, height = 2.5 + 0.5,
         dpi = 300, bg = "white")
  saveRDS(p_burden, file.path(run_dir, "figure_clinical_burden_sessions.rds"))
}
