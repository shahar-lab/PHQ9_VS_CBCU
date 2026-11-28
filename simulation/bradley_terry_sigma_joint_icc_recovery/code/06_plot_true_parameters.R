#### PLOT TRUE PARAMETERS (DOT HISTOGRAMS, ONE FIGURE PER RUN) ####
# reads:  artifacts/<run>/true_population.rds, true_subject_session.rds, true_reporting.rds
# writes: output/06_true_parameters_<run>.{pdf,png}
#
# A: true sigma per subject and session (dots), with the lognormal population density per session.
# B: true tau (None utility) per subject and session, with its population density per session from
#    Monte Carlo draws: tau = sigma x tau_unscaled, with tau_unscaled ~ Normal(location + session effect, 1).
# Each density line is scaled to the height of the dot stacks, so both are visible.

pal_session     <- c("Session 1" = "#4477AA", "Session 2" = "#EE6677")
n_density_draws <- 20000   # Monte Carlo draws per session for the tau density

for (run_index in seq_along(run_names)) {
  run_dir              <- file.path(artifacts_dir, run_names[run_index])
  pop                  <- readRDS(file.path(run_dir, "true_population.rds"))
  true_subject_session <- readRDS(file.path(run_dir, "true_subject_session.rds"))
  true_reporting       <- readRDS(file.path(run_dir, "true_reporting.rds"))

  df_true <- expand_grid(subject = 1:n_subjects, session = 1:n_sessions) |>
    mutate(sigma = true_subject_session$sigma_subject_per_session[cbind(subject, session)],
           tau   = true_reporting$u_tau_subject_per_session[cbind(subject, session)],
           group = paste("Session", session))

  # A: sigma, lognormal(location + session effect, scale) per session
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

  # B: tau, Monte Carlo density per session
  df_tau_draws <- tibble(session = rep(1:n_sessions, each = n_density_draws)) |>
    mutate(sigma            = exp(rnorm(n(), pop$sigma_location_logscale + pop$sigma_session_effect_logscale * session_effect_coding[session],
                                        pop$sigma_scale_logscale)),
           tau_unscaled     = rnorm(n(), pop$u_location[none_index] +
                                         pop$u_session_effect[none_index] * session_effect_coding[session],
                                    pop$u_scale),
           tau              = sigma * tau_unscaled)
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

  p_true <- (panel_sigma | panel_tau) +
    plot_layout(guides = "collect") +
    plot_annotation(tag_levels = "A", title = run_labels[run_index]) &
    scale_fill_manual(values = pal_session, name = NULL) &
    scale_colour_manual(values = pal_session, guide = "none") &
    theme_minimal(base_size = 13) &
    theme(panel.grid.minor = element_blank(), legend.position = "top", axis.text.y = element_blank(),
          plot.tag = element_text(face = "bold", size = 14)) &
    labs(y = "Subjects (dots), population density (line)")

  plot_name <- paste0("06_true_parameters_", run_names[run_index])
  ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_true, width = 10, height = 5, bg = "white")
  ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_true, width = 10, height = 5, dpi = 300, bg = "white")
}
