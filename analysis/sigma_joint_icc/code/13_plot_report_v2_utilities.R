#### CLINICAL REPORT, VERSION 2: UTILITIES ####
# reads: artifacts/clinical_report.rds
# writes: output/13_clinical_report_v2_utilities.{pdf,png}
#
# The person's 15 symptom utilities on the logit scale of the choice rule (after sigma).
# Blue dot = this person; grey tick = typical participant (median over all participants at the
# report session); vertical line = None (tau). Rows ordered by utility, highest on top.

clinical_report <- readRDS(file.path(artifacts_dir, "clinical_report.rds"))
df_symptoms     <- clinical_report$symptoms
person          <- clinical_report$person

p <- ggplot(df_symptoms, aes(y = label)) +
  geom_vline(xintercept = person$tau, colour = "grey20", linewidth = 0.8) +
  annotate("text", x = person$tau, y = levels(df_symptoms$label)[1],
           label = "'None' (tau): symptoms to the right are chosen over 'None'",
           hjust = -0.02, vjust = 2.2, size = 3.1) +
  geom_point(aes(x = sample_median), shape = 124, size = 5, colour = "grey55") +
  geom_point(aes(x = u), size = 3, colour = "#0072B2") +
  labs(x        = "Symptom utility (logit scale of the choice rule; higher = chosen more)",
       y        = NULL,
       title    = "CBCU symptom report: version 2, utilities",
       subtitle = sprintf("Example participant, %s · PHQ-9 = %d · choice consistency sigma = %.1f (%dth percentile)",
                          person$session_label, person$phq9_sum, person$sigma, person$sigma_percentile),
       caption  = sprintf("Blue dot = this person.  Grey line = typical participant (median of the %d participants at %s).",
                          person$n_participants, person$session_label)) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor   = element_blank(),
        panel.grid.major.y = element_blank(),
        plot.title         = element_text(face = "bold", size = 15),
        plot.subtitle      = element_text(size = 9.5))

# ASSUMED[canvas 11 x 6.5 in]
plot_name <- "13_clinical_report_v2_utilities"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 11, height = 6.5, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 11, height = 6.5, dpi = 300, bg = "white")
