#### PLOT PARAMETERS ####
# reads:  artifacts/<run>/true_population.rds, true_subject_session.rds
# writes: output/PNG/02_parameters_<run>.png,
#         output/PNG/02_parameters_sessions_<run>.png,
#         output/PNG/02_parameters_utilities_sessions_<run>.png,
#         artifacts/<run>/figure_parameters_densities.rds,
#         artifacts/<run>/figure_parameters_sessions.rds,
#         artifacts/<run>/figure_parameters_utilities_sessions.rds
#
# Densities: sigma and tau. Sessions: sigma and tau scatters.
# Utilities sessions: 16 small Session 1 vs Session 2 scatters (15 items + tau), 4 x 4.

pal_session <- c("Session 1" = "#4477AA", "Session 2" = "#EE6677")
pal_point   <- "#4477AA"
pal_line    <- "#EE6677"
n_density_draws <- 20000

# Default scatter size matches the utility panels (keep unless told otherwise)
scatter_point_size <- 0.9
scatter_r_size     <- 2.2
scatter_base_size  <- 9
panel_w_in         <- 2.5   # inches per panel (4 panels → 10" wide)
panel_h_in         <- 2.5

plot_session_scatter <- function(df, x_col, y_col, xlab, ylab,
                                 point_size = scatter_point_size,
                                 r_size = scatter_r_size,
                                 base_size = scatter_base_size) {
  df <- df[complete.cases(df[[x_col]], df[[y_col]]), ]
  shared_limits <- range(c(df[[x_col]], df[[y_col]]))
  axis_breaks   <- round(seq(shared_limits[1], shared_limits[2], length.out = 4), 2)
  pearson_r     <- cor(df[[x_col]], df[[y_col]], method = "pearson")

  ggplot(df, aes(x = .data[[x_col]], y = .data[[y_col]])) +
    geom_point(colour = pal_point, alpha = 0.7, size = point_size) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = pal_line, linewidth = 0.6) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.5) +
    annotate("text", x = Inf, y = Inf, label = sprintf("[r = %.2f]", pearson_r),
             hjust = 1.05, vjust = 1.4, size = r_size, colour = "grey30") +
    scale_x_continuous(breaks = axis_breaks) +
    scale_y_continuous(breaks = axis_breaks) +
    coord_equal(xlim = shared_limits, ylim = shared_limits, clip = "off") +
    theme_minimal(base_size = base_size) +
    theme(panel.grid.minor = element_blank(),
          plot.title = element_text(size = base_size, face = "bold"),
          axis.title = element_text(size = base_size - 1),
          plot.margin = margin(2, 2, 2, 2)) +
    labs(x = xlab, y = ylab)
}

for (run_index in seq_along(run_names)) {
  run_name             <- run_names[run_index]
  n_subjects           <- as.integer(n_subjects_runs[[run_name]])
  run_dir              <- file.path(artifacts_dir, run_name)
  pop                  <- readRDS(file.path(run_dir, "true_population.rds"))
  true_subject_session <- readRDS(file.path(run_dir, "true_subject_session.rds"))

  df_true <- expand_grid(subject = 1:n_subjects, session = 1:n_sessions) |>
    mutate(sigma = true_subject_session$sigma_subject_per_session[cbind(subject, session)],
           tau   = true_subject_session$u_subject_per_session[cbind(subject, session, none_index)],
           group = paste("Session", session))

  #### Densities: sigma and tau ####

  sigma_range    <- c(0, 1.1 * max(df_true$sigma))
  df_sigma_curve <- expand_grid(x = seq(0.01, sigma_range[2], length.out = 400), session = 1:n_sessions) |>
    mutate(density = dlnorm(x, meanlog = pop$sigma_location_logscale + pop$sigma_session_effect_logscale * session_effect_coding[session],
                            sdlog = pop$sigma_scale_logscale),
           height  = 0.9 * density / max(density),
           group   = paste("Session", session))

  panel_sigma <- ggplot(df_true, aes(x = sigma, fill = group)) +
    geom_dots(layout = "bin", binwidth = diff(sigma_range) / 40, overflow = "compress", alpha = 0.5, colour = NA) +
    geom_line(data = df_sigma_curve, aes(x = x, y = height, colour = group), linewidth = 0.8, inherit.aes = FALSE) +
    coord_cartesian(xlim = sigma_range) +
    labs(x = "True sigma (subject per session)")

  df_tau_draws <- tibble(session = rep(1:n_sessions, each = n_density_draws)) |>
    mutate(sigma        = exp(rnorm(n(), pop$sigma_location_logscale + pop$sigma_session_effect_logscale * session_effect_coding[session],
                                    pop$sigma_scale_logscale)),
           tau_unscaled = rnorm(n(), pop$u_location[none_index] +
                                     pop$u_session_effect[none_index] * session_effect_coding[session],
                                pop$u_scale),
           tau          = sigma * tau_unscaled)
  tau_limit <- max(abs(c(df_true$tau, quantile(df_tau_draws$tau, c(0.001, 0.999)))))
  tau_range <- c(-tau_limit, tau_limit)

  df_tau_curve <- tibble()
  for (j in 1:n_sessions) {
    tau_density  <- density(df_tau_draws$tau[df_tau_draws$session == j], from = tau_range[1], to = tau_range[2])
    df_tau_curve <- bind_rows(df_tau_curve, tibble(x = tau_density$x, density = tau_density$y, group = paste("Session", j)))
  }
  df_tau_curve <- df_tau_curve |> mutate(height = 0.9 * density / max(density))

  panel_tau <- ggplot(df_true, aes(x = tau, fill = group)) +
    geom_dots(layout = "bin", binwidth = diff(tau_range) / 40, overflow = "compress", alpha = 0.5, colour = NA) +
    geom_line(data = df_tau_curve, aes(x = x, y = height, colour = group), linewidth = 0.8, inherit.aes = FALSE) +
    coord_cartesian(xlim = tau_range) +
    labs(x = "True tau, None utility (subject per session)")

  p_densities <- (panel_sigma | panel_tau) +
    plot_layout(guides = "collect") +
    plot_annotation(tag_levels = "A", title = run_labels[run_index]) &
    scale_fill_manual(values = pal_session, name = NULL) &
    scale_colour_manual(values = pal_session, guide = "none") &
    theme_minimal(base_size = scatter_base_size) &
    theme(panel.grid.minor = element_blank(), legend.position = "top",
          axis.text.y = element_blank(),
          plot.tag = element_text(face = "bold", size = scatter_base_size + 1),
          plot.margin = margin(2, 2, 2, 2)) &
    labs(y = "Subjects (dots), population density (line)")

  ggsave(file.path(output_png_dir, paste0("02_parameters_", run_names[run_index], ".png")),
         plot = p_densities, width = 2 * panel_w_in, height = panel_h_in + 0.4,
         dpi = 300, bg = "white")
  saveRDS(p_densities, file.path(run_dir, "figure_parameters_densities.rds"))

  #### Session 1 vs session 2: sigma and tau ####

  df_sigma_sessions <- df_true |>
    select(subject, session, sigma) |>
    pivot_wider(names_from = session, values_from = sigma, names_prefix = "session_")
  df_tau_sessions <- df_true |>
    select(subject, session, tau) |>
    pivot_wider(names_from = session, values_from = tau, names_prefix = "session_")

  panel_sigma_sessions <- plot_session_scatter(df_sigma_sessions, "session_1", "session_2",
                                               "Session 1", "Session 2") +
    labs(title = "sigma")
  panel_tau_sessions <- plot_session_scatter(df_tau_sessions, "session_1", "session_2",
                                             "Session 1", "Session 2") +
    labs(title = "tau (None)")

  p_sessions <- (panel_sigma_sessions | panel_tau_sessions) +
    plot_annotation(tag_levels = "A",
                    title = run_labels[run_index],
                    subtitle = "Session 1 vs session 2 (identity dashed, OLS in red)") &
    theme(plot.tag = element_text(face = "bold", size = scatter_base_size + 1))

  ggsave(file.path(output_png_dir, paste0("02_parameters_sessions_", run_names[run_index], ".png")),
         plot = p_sessions, width = 2 * panel_w_in, height = panel_h_in + 0.5,
         dpi = 300, bg = "white")
  saveRDS(p_sessions, file.path(run_dir, "figure_parameters_sessions.rds"))

  #### Session 1 vs session 2: each utility (4 x 4) ####

  util_labels <- c(sprintf("item %d", 1:n_items), "tau (None)")
  util_panels <- vector("list", n_utilities)
  for (k in 1:n_utilities) {
    df_k <- tibble(
      session_1 = true_subject_session$u_subject_per_session[, 1L, k],
      session_2 = true_subject_session$u_subject_per_session[, 2L, k]
    )
    util_panels[[k]] <- plot_session_scatter(df_k, "session_1", "session_2",
                                             "Session 1", "Session 2") +
      labs(title = util_labels[k])
  }

  p_utilities <- wrap_plots(util_panels, ncol = 4) +
    plot_annotation(
      title = run_labels[run_index],
      subtitle = "Session 1 vs session 2 by utility (identity dashed, OLS in red)"
    )

  ggsave(file.path(output_png_dir, paste0("02_parameters_utilities_sessions_", run_names[run_index], ".png")),
         plot = p_utilities, width = 4 * panel_w_in, height = 4 * panel_h_in,
         dpi = 300, bg = "white")
  saveRDS(p_utilities, file.path(run_dir, "figure_parameters_utilities_sessions.rds"))
}
