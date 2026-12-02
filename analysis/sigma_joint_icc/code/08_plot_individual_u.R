#### PLOT INDIVIDUAL UTILITY PROFILES (BEFORE SIGMA) ####
# reads: artifacts/participant_parameters.csv, artifacts/item_lookup.csv, artifacts/draws_population.rds
# writes: output/08_individual_u.{pdf,png}
#
# One row per utility (15 symptoms + None). Each dot is one participant in one session:
# the posterior median of u divided by the posterior median of sigma. This approximates the
# before-sigma utility (the exact median of u / sigma is not saved), so the dots sit on the
# same scale as output/06_u_location. Black tick = population location (median of u_location).
# Dots far from the tick are participants the model lets differ from the population.
# Rows are ordered by the median of u_location: lowest at the bottom, highest at the top.

df_participant_parameters <- read_csv(file.path(artifacts_dir, "participant_parameters.csv"), show_col_types = FALSE)
df_item_lookup            <- read_csv(file.path(artifacts_dir, "item_lookup.csv"), show_col_types = FALSE)
draws_population          <- readRDS(file.path(artifacts_dir, "draws_population.rds"))
draws_matrix              <- unclass(as_draws_matrix(draws_population))

utility_labels <- c(paste0(df_item_lookup$item_phq9, " · ", str_trunc(df_item_lookup$item_text, 45)),
                    "None (tau)")
utility_columns <- c(paste0("u_", 1:n_items), "tau")

location_median <- apply(draws_matrix[, paste0("u_location[", 1:n_utilities, "]")], 2, median)
labels_sorted   <- utility_labels[order(location_median)]   # first level = bottom row

df_individual_u <- df_participant_parameters |>
  select(prolific_id, time, sigma, all_of(utility_columns)) |>
  pivot_longer(all_of(utility_columns), names_to = "column", values_to = "u") |>
  mutate(k        = match(column, utility_columns),
         u_before = u / sigma,
         label    = factor(utility_labels[k], levels = labels_sorted))

df_location <- tibble(k = 1:n_utilities, location = location_median) |>
  mutate(label = factor(utility_labels[k], levels = labels_sorted),
         y     = as.integer(label))

max_abs <- max(abs(df_individual_u$u_before))

# time1 dots stack upward, time2 dots downward, so the two sessions can be compared per item
p <- ggplot(df_individual_u, aes(x = u_before, y = label, fill = time, colour = time)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.5) +
  stat_dots(aes(side = ifelse(time == session_names[1], "top", "bottom")),
            scale = 0.45, binwidth = unit(c(1, Inf), "mm"), overflow = "compress") +
  geom_segment(data = df_location, inherit.aes = FALSE,
               aes(x = location, xend = location, y = y - 0.42, yend = y + 0.42),
               colour = "black", linewidth = 0.9) +
  scale_fill_manual(values = c(time1 = "#0072B2", time2 = "#E69F00"), name = NULL) +
  scale_colour_manual(values = c(time1 = "#0072B2", time2 = "#E69F00"), name = NULL) +
  coord_cartesian(xlim = c(-max_abs, max_abs)) +
  labs(x = "Individual utility before sigma (median u / median sigma); black tick = population location",
       y = NULL) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor   = element_blank(),
        panel.grid.major.x = element_blank(),
        axis.line.x        = element_line(colour = "grey30"),
        legend.position    = "top")

# ASSUMED[canvas 10 x 12 in; one dot per participant-session, time1 above and time2 below each row]
plot_name <- "08_individual_u"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 10, height = 12, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 10, height = 12, dpi = 300, bg = "white")
