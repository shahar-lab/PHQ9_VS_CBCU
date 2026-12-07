#### PLOT ITEM UTILITY (BEFORE SIGMA) BY PHQ-9 RESPONSE ####
# reads:  analysis/sigma_joint_icc/artifacts/participant_parameters.csv,
#         analysis/sigma_joint_icc/artifacts/item_lookup.csv
# writes: output/04_utility_by_phq9_response.{pdf,png}
#
# 15 panels, one per CBCU item. x = the participant's PHQ-9 answer to the parent question
# (items 2a and 2b both take phq9_2, etc.); y = utility before sigma, approximated as
# median u / median sigma. One dot per participant per session, time1/time2 coloured.

df_estimates <- read_csv(fit_estimates_path, show_col_types = FALSE)
df_items     <- read_csv(file.path(dirname(fit_estimates_path), "item_lookup.csv"), show_col_types = FALSE) |>
  mutate(phq9_question = as.integer(str_extract(item_phq9, "^\\d+")),
         panel_label   = str_wrap(sprintf("%s. %s", item_phq9, item_text), width = 32))

# One row per participant x session x item: utility before sigma and the PHQ-9 answer
df_long <- df_estimates |>
  pivot_longer(all_of(paste0("u_", 1:n_items)), names_to = "item_number",
               names_prefix = "u_", values_to = "u") |>
  mutate(item_number = as.integer(item_number),
         u_before_sigma = u / sigma) |>
  left_join(df_items, by = "item_number") |>
  mutate(phq9_response = case_when(phq9_question == 1 ~ phq9_1, phq9_question == 2 ~ phq9_2,
                                   phq9_question == 3 ~ phq9_3, phq9_question == 4 ~ phq9_4,
                                   phq9_question == 5 ~ phq9_5, phq9_question == 6 ~ phq9_6,
                                   phq9_question == 7 ~ phq9_7, phq9_question == 8 ~ phq9_8,
                                   phq9_question == 9 ~ phq9_9)) |>
  filter(!is.na(phq9_response)) |>
  mutate(panel_label = factor(panel_label, levels = df_items$panel_label),
         # ASSUMED[overplotting]: sessions side by side within a category, plus small jitter
         x_position  = phq9_response + if_else(time == "time1", -0.17, 0.17))

message("Points per panel: ", nrow(df_long) / n_items,
        " (participant-sessions with a PHQ-9 answer)")

p <- ggplot(df_long, aes(x = x_position, y = u_before_sigma, colour = time)) +
  geom_jitter(width = 0.1, height = 0, alpha = 0.6, size = 0.8) +
  facet_wrap(~ panel_label, ncol = 3) +
  scale_colour_manual(values = pal_session, name = NULL) +
  scale_x_continuous(breaks = 0:3, limits = c(-0.5, 3.5)) +
  theme_pub +
  theme(strip.text = element_text(size = 8, hjust = 0), legend.position = "bottom") +
  labs(x = paste0("PHQ-9 response\n0 = not at all, 1 = several days, ",
                  "2 = more than half the days, 3 = nearly every day"),
       y = "Utility before sigma (u / sigma)")

plot_name <- "04_utility_by_phq9_response"
width_mm  <- 170
height_mm <- 215
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = width_mm,
       height = height_mm, units = "mm", device = cairo_pdf, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = width_mm,
       height = height_mm, units = "mm", dpi = 300, bg = "white")
