#### CLINICAL REPORT, VERSION 1: CHOICE PROBABILITIES ####
# reads: artifacts/clinical_report.rds
# writes: output/12_clinical_report_v1_probabilities.{pdf,png}
#
# A: P(symptom chosen over None). B: win rate against the person's other 14 symptoms.
# Both on 0-100%; dashed line at 50%. Rows ordered by the person's utility, highest on top.
# Limitation: A sits near 100% for every symptom when the person never chose None.

clinical_report <- readRDS(file.path(artifacts_dir, "clinical_report.rds"))
df_symptoms     <- clinical_report$symptoms
person          <- clinical_report$person

theme_report <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor   = element_blank(),
        panel.grid.major.y = element_blank(),
        plot.title         = element_text(face = "bold", size = 13))

# One lollipop panel on the 0-100% axis
plot_lollipop <- function(x_column, x_label, title) {
  ggplot(df_symptoms, aes(y = label)) +
    geom_vline(xintercept = 0.5, linetype = "dashed", colour = "grey50") +
    geom_segment(aes(x = 0, xend = .data[[x_column]], yend = label), colour = "grey75") +
    geom_point(aes(x = .data[[x_column]]), size = 3, colour = "#0072B2") +
    scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25), labels = scales::percent) +
    labs(x = x_label, y = NULL, title = title) +
    theme_report
}

p_over_none <- plot_lollipop("p_over_none", "P(choose this symptom over 'None')",
                             "A  Is the symptom more bothersome than nothing?")
p_win_rate  <- plot_lollipop("win_rate",
                             "Win rate against the person's other 14 symptoms\n(head to head, 'None' left out)",
                             "B  How does it rank among this person's symptoms?") +
  theme(axis.text.y = element_blank())

p <- (p_over_none | p_win_rate) + plot_annotation(
  title    = "CBCU symptom report: version 1, choice probabilities",
  subtitle = sprintf(paste("Example participant, %s · PHQ-9 = %d · symptoms above 'None': %d of %d ·",
                           "chose 'None' on %d of %d trials · model predicts the choice made with %.0f%% probability on average"),
                     person$session_label, person$phq9_sum, person$n_above_none, n_items,
                     person$n_none, person$n_trials, person$predictability * 100),
  theme    = theme(plot.title = element_text(face = "bold", size = 15), plot.subtitle = element_text(size = 9.5)))

# ASSUMED[canvas 13 x 6.5 in]
plot_name <- "12_clinical_report_v1_probabilities"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 13, height = 6.5, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 13, height = 6.5, dpi = 300, bg = "white")
