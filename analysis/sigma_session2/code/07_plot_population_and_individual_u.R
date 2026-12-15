#### PLOT POPULATION POSTERIOR AND INDIVIDUAL UTILITIES TOGETHER ####
# reads: artifacts/item_lookup.csv; participant_parameters.csv and draws_population.rds of BOTH
#        one-session fits (session_artifacts_dirs, set in main.R)
# writes: output/07_population_and_individual_u.{pdf,png} (this session),
#         output/07_population_and_individual_u_both_sessions.{pdf,png} (time1 left, time2 right)
#
# Per utility row, above the line: dots = individual utilities (posterior median of u_std, before
# sigma, one per participant); black half-eye = posterior of u_location (slab, median, 90% CI).
# x symmetric about 0. Single-session figure: rows by this session's median u_location.
# ASSUMED[both-sessions figure: rows ordered by time1's median u_location and one shared x axis,
# so the two panels line up row by row]

df_item_lookup  <- read_csv(file.path(artifacts_dir, "item_lookup.csv"), show_col_types = FALSE)
utility_labels  <- c(paste0(df_item_lookup$item_phq9, " · ", str_trunc(df_item_lookup$item_text, 45)),
                     "None (tau)")
utility_columns <- c(paste0("u_std_", 1:n_items), "tau_std")
location_names  <- paste0("u_location[", 1:n_utilities, "]")
session_colours <- c(time1 = "#0072B2", time2 = "#E69F00")

has_fit <- file.exists(file.path(session_artifacts_dirs, "draws_population.rds"))
if (!all(has_fit)) stop("No fit yet for: ", paste(names(session_artifacts_dirs)[!has_fit], collapse = ", "))

# Per session: individual medians and u_location draws, both long, k = utility index
session_u <- list()
for (session in names(session_artifacts_dirs)) {
  session_dir  <- session_artifacts_dirs[[session]]
  draws_matrix <- unclass(as_draws_matrix(readRDS(file.path(session_dir, "draws_population.rds"))))
  session_u[[session]] <- list(
    individual = read_csv(file.path(session_dir, "participant_parameters.csv"), show_col_types = FALSE) |>
      pivot_longer(all_of(utility_columns), names_to = "column", values_to = "u_std") |>
      mutate(k = match(column, utility_columns)),
    location   = as_tibble(draws_matrix[, location_names]) |>
      pivot_longer(everything(), names_to = "variable", values_to = "theta") |>
      mutate(k = as.integer(str_extract(variable, "\\d+"))),
    labels_sorted = utility_labels[order(apply(draws_matrix[, location_names], 2, median))]
  )
}

plot_u_rows <- function(session, labels_sorted, max_abs) {
  df_individual <- session_u[[session]]$individual |> mutate(label = factor(utility_labels[k], levels = labels_sorted))
  df_location   <- session_u[[session]]$location   |> mutate(label = factor(utility_labels[k], levels = labels_sorted))
  ggplot() +
    geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.5) +
    stat_dots(data = df_individual, aes(x = u_std, y = label), side = "top", scale = 0.9,
              binwidth = unit(c(1, Inf), "mm"), overflow = "compress",
              fill = session_colours[[session]], colour = session_colours[[session]], alpha = 0.6) +
    stat_slab(data = df_location, aes(x = theta, y = label), side = "top", scale = 0.6,
              fill = "grey10", alpha = 0.45) +
    stat_pointinterval(data = df_location, aes(x = theta, y = label),
                       .width = 0.90, point_size = 1.8, colour = "black") +
    coord_cartesian(xlim = c(-max_abs, max_abs)) +
    labs(title = paste0("Session ", session, " (fitted alone)"),
         x = "Utility before sigma: dots = individuals (median u_std), black = u_location (90% CI)", y = NULL) +
    theme_minimal(base_size = 11) +
    theme(panel.grid.minor   = element_blank(),
          panel.grid.major.x = element_blank(),
          axis.line.x        = element_line(colour = "grey30"),
          axis.title.x       = element_text(size = 9))
}

# This session alone
max_abs_session <- max(abs(session_u[[session_name]]$individual$u_std))
p_session <- plot_u_rows(session_name, session_u[[session_name]]$labels_sorted, max_abs_session)

# Both sessions side by side: shared row order (time1) and x axis; item labels on the left only
max_abs_both <- max(abs(c(session_u$time1$individual$u_std, session_u$time2$individual$u_std)))
p_both <- plot_u_rows("time1", session_u$time1$labels_sorted, max_abs_both) +
  (plot_u_rows("time2", session_u$time1$labels_sorted, max_abs_both) + theme(axis.text.y = element_blank()))

# ASSUMED[canvas 10 x 12 in for one session, 18 x 12 in for both; dots 60%, slab 45% opacity]
plot_name <- "07_population_and_individual_u"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_session, width = 10, height = 12, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_session, width = 10, height = 12, dpi = 300, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, "_both_sessions.pdf")), plot = p_both, width = 18, height = 12, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, "_both_sessions.png")), plot = p_both, width = 18, height = 12, dpi = 300, bg = "white")
