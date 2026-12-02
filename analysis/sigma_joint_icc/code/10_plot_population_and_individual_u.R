#### PLOT POPULATION POSTERIOR AND INDIVIDUAL UTILITIES TOGETHER ####
# reads: artifacts/participant_parameters.csv, artifacts/item_lookup.csv, artifacts/draws_population.rds
# writes: output/10_population_and_individual_u.{pdf,png}
#
# Combines output/06_u_location and output/08_individual_u on one before-sigma axis.
# Per utility row: coloured dots = individual utilities (median u / median sigma, one per
# participant-session; time1 above, time2 below); black slab + point + 90% interval = the
# posterior of u_location. The population posterior is narrow and the individuals spread
# widely around it. Rows are ordered by the median of u_location, lowest at the bottom.

df_participant_parameters <- read_csv(file.path(artifacts_dir, "participant_parameters.csv"), show_col_types = FALSE)
df_item_lookup            <- read_csv(file.path(artifacts_dir, "item_lookup.csv"), show_col_types = FALSE)
draws_matrix              <- unclass(as_draws_matrix(readRDS(file.path(artifacts_dir, "draws_population.rds"))))

utility_labels  <- c(paste0(df_item_lookup$item_phq9, " · ", str_trunc(df_item_lookup$item_text, 45)),
                     "None (tau)")
utility_columns <- c(paste0("u_", 1:n_items), "tau")
location_names  <- paste0("u_location[", 1:n_utilities, "]")

location_median <- apply(draws_matrix[, location_names], 2, median)
labels_sorted   <- utility_labels[order(location_median)]   # first level = bottom row

df_individual_u <- df_participant_parameters |>
  select(prolific_id, time, sigma, all_of(utility_columns)) |>
  pivot_longer(all_of(utility_columns), names_to = "column", values_to = "u") |>
  mutate(k        = match(column, utility_columns),
         u_before = u / sigma,
         label    = factor(utility_labels[k], levels = labels_sorted))

df_location_draws <- as_tibble(draws_matrix[, location_names]) |>
  pivot_longer(everything(), names_to = "variable", values_to = "theta") |>
  mutate(k     = as.integer(str_extract(variable, "\\d+")),
         label = factor(utility_labels[k], levels = labels_sorted))

max_abs <- max(abs(df_individual_u$u_before))

p <- ggplot() +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.5) +
  stat_dots(data = df_individual_u,
            aes(x = u_before, y = label, fill = time, colour = time,
                side = ifelse(time == session_names[1], "top", "bottom")),
            scale = 0.45, binwidth = unit(c(1, Inf), "mm"), overflow = "compress", alpha = 0.6) +
  stat_slab(data = df_location_draws, aes(x = theta, y = label),
            side = "both", scale = 0.4, fill = "grey10", alpha = 0.45) +
  stat_pointinterval(data = df_location_draws, aes(x = theta, y = label),
                     .width = 0.90, point_size = 1.8, colour = "black") +
  scale_fill_manual(values = c(time1 = "#0072B2", time2 = "#E69F00"), name = NULL) +
  scale_colour_manual(values = c(time1 = "#0072B2", time2 = "#E69F00"), name = NULL) +
  coord_cartesian(xlim = c(-max_abs, max_abs)) +
  labs(x = "Utility before sigma: dots = individuals (median u / median sigma), black = posterior of u_location (90% CI)",
       y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor   = element_blank(),
        panel.grid.major.x = element_blank(),
        axis.line.x        = element_line(colour = "grey30"),
        axis.title.x       = element_text(size = 9.5),
        legend.position    = "top")

# ASSUMED[canvas 10 x 12 in; dots at 60% and posterior slab at 45% opacity so both stay visible]
plot_name <- "10_population_and_individual_u"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 10, height = 12, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 10, height = 12, dpi = 300, bg = "white")
