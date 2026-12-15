#### PLOT RAW CHOICE SHARE VS INDIVIDUAL UTILITY ####
# reads: data/processed/cbcu.csv, artifacts/participant_parameters.csv, artifacts/item_lookup.csv,
#        artifacts/draws_population.rds
# writes: output/09_raw_vs_u.{pdf,png}
#
# As sigma_joint_icc step 09: checks that the hierarchical model follows each participant's own
# choices rather than pulling everyone to the population. x = share of offers in which the
# participant chose the item (14 offers per item per session); y = posterior median of u_std.
# A monotone rise with no flattening at the ends means little over-shrinkage.
# ASSUMED[y = u_std, before sigma]: the joint fit plotted u after sigma; this folder writes only
# u_std, the utility this model reports. rho is across participants, so it can differ from the
# joint fit's rho, where a participant's sigma also moved their dot.
# Panels are ordered by the median of u_location, lowest first, as in output/08.

df_cbcu                   <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE)
df_participant_parameters <- read_csv(file.path(artifacts_dir, "participant_parameters.csv"), show_col_types = FALSE)
df_item_lookup            <- read_csv(file.path(artifacts_dir, "item_lookup.csv"), show_col_types = FALSE)
draws_matrix              <- unclass(as_draws_matrix(readRDS(file.path(artifacts_dir, "draws_population.rds"))))

item_labels     <- str_wrap(paste0(df_item_lookup$item_phq9, " · ", df_item_lookup$item_text), width = 32)
location_median <- apply(draws_matrix[, paste0("u_location[", 1:n_items, "]")], 2, median)
labels_sorted   <- item_labels[order(location_median)]

# Each trial offers two items; an item is chosen when its side is the choice
df_offers <- bind_rows(
  df_cbcu |> transmute(prolific_id, time, k = item_number_left,  chosen = choice == "left"),
  df_cbcu |> transmute(prolific_id, time, k = item_number_right, chosen = choice == "right")
)

df_share_chosen <- df_offers |>
  group_by(prolific_id, time, k) |>
  summarise(share_chosen = mean(chosen), n_offered = n(), .groups = "drop")

df_u_median <- df_participant_parameters |>
  select(prolific_id, time, all_of(paste0("u_std_", 1:n_items))) |>
  pivot_longer(starts_with("u_std_"), names_to = "column", values_to = "u_std") |>
  mutate(k = as.integer(str_remove(column, "u_std_")))

df_raw_vs_u <- df_share_chosen |>
  inner_join(df_u_median, by = c("prolific_id", "time", "k")) |>
  mutate(panel = factor(item_labels[k], levels = labels_sorted))

stopifnot(nrow(df_raw_vs_u) == nrow(df_participant_parameters) * n_items)

df_correlation <- df_raw_vs_u |>
  group_by(panel) |>
  summarise(rho = cor(share_chosen, u_std, method = "spearman"), .groups = "drop") |>
  mutate(label = sprintf("[Spearman rho = %.2f]", rho))

p <- ggplot(df_raw_vs_u, aes(x = share_chosen, y = u_std, colour = time)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.4) +
  geom_point(alpha = 0.4, size = 1, position = position_jitter(width = 0.012, height = 0, seed = 1)) +
  geom_text(data = df_correlation, inherit.aes = FALSE, aes(x = 0, y = Inf, label = label),
            hjust = 0, vjust = 1.3, size = 2.4, colour = "grey40") +
  facet_wrap(~panel, ncol = 4) +
  scale_colour_manual(values = c(time1 = "#0072B2", time2 = "#E69F00"), name = NULL) +
  scale_x_continuous(limits = c(-0.02, 1.02), breaks = c(0, 0.5, 1)) +
  labs(x = "Share of offers in which the item was chosen",
       y = "Individual utility (posterior median of u_std, before sigma)") +
  theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(),
        strip.text       = element_text(size = 7.5, hjust = 0),
        panel.spacing    = unit(1.5, "lines"),
        legend.position  = "top")

# ASSUMED[4 x 4 facet grid, 10 x 10 in, as sigma_joint_icc; small horizontal jitter]
plot_name <- "09_raw_vs_u"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 10, height = 10, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 10, height = 10, dpi = 300, bg = "white")
