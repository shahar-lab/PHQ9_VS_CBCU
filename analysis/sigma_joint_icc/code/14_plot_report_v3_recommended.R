#### CLINICAL REPORT, VERSION 3: PRIORITY, DISTANCE FROM TYPICAL, PHQ-9 ####
# reads: artifacts/clinical_report.rds
# writes: output/14_clinical_report_v3_recommended.{pdf,png}
#
# A: win rate against the person's other 14 symptoms, bars filled by the PHQ-9 answer for
#    that item. B: distance from the population mean at the report session, in population SDs
#    (orange = chosen more than typical, blue = less). Rows ordered by utility, highest on top.

clinical_report <- readRDS(file.path(artifacts_dir, "clinical_report.rds"))
df_symptoms     <- clinical_report$symptoms
person          <- clinical_report$person

theme_report <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor   = element_blank(),
        panel.grid.major.y = element_blank(),
        plot.title         = element_text(face = "bold", size = 13))

# A: priority within the person, coloured by the PHQ-9 answer
phq_colours <- c("0" = "#F2F2F2", "1" = "#FDD49E", "2" = "#FC8D59", "3" = "#B30000")
p_priority <- ggplot(df_symptoms, aes(y = label)) +
  geom_col(aes(x = win_rate, fill = factor(phq_answer, levels = 0:3)),
           width = 0.7, colour = "grey60", linewidth = 0.2) +
  geom_vline(xintercept = 0.5, linetype = "dashed", colour = "grey50") +
  scale_fill_manual(values = phq_colours, drop = FALSE,
                    name = "PHQ-9 answer\n(0 = not at all,\n3 = nearly every day)") +
  scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25), labels = scales::percent) +
  labs(x = "Priority for this person: win rate against\ntheir other 14 symptoms (head to head, 'None' left out)",
       y = NULL, title = "A  Which symptoms matter most to this person") +
  theme_report

# B: distance from the typical participant, symmetric axis around 0
# ASSUMED[axis at least -3 to +3 SD, widened to the next whole SD if the person is further out]
distance_limit <- max(3, ceiling(max(abs(df_symptoms$distance_sd))))
p_distance <- ggplot(df_symptoms, aes(y = label)) +
  geom_vline(xintercept = 0, colour = "grey40") +
  geom_segment(aes(x = 0, xend = distance_sd, yend = label), colour = "grey75") +
  geom_point(aes(x = distance_sd, colour = distance_sd > 0), size = 3, show.legend = FALSE) +
  scale_colour_manual(values = c(`TRUE` = "#D55E00", `FALSE` = "#0072B2")) +
  scale_x_continuous(limits = c(-distance_limit, distance_limit), breaks = -distance_limit:distance_limit,
                     labels = \(x) ifelse(x > 0, paste0("+", x), as.character(x))) +
  labs(x = sprintf("Distance from the typical participant (population mean, %s), in SDs\n<- chosen less than typical          chosen more than typical ->",
                   person$session_label),
       y = NULL, title = "B  How far from the typical participant") +
  theme_report +
  theme(axis.text.y = element_blank())

p <- (p_priority | p_distance) +
  plot_layout(widths = c(1.15, 1), guides = "collect") +
  plot_annotation(
    title    = "CBCU symptom report: version 3 (recommended)",
    subtitle = sprintf(paste("Example participant, %s · PHQ-9 = %d · top 3 CBCU symptoms: %s ·",
                             "%d of %d symptoms chosen over 'None' · choice consistency at the %dth percentile"),
                       person$session_label, person$phq9_sum, paste(person$top3, collapse = ", "),
                       person$n_above_none, n_items, person$sigma_percentile),
    theme    = theme(plot.title = element_text(face = "bold", size = 15), plot.subtitle = element_text(size = 9.5)))

# ASSUMED[canvas 14 x 6.5 in]
plot_name <- "14_clinical_report_v3_recommended"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 14, height = 6.5, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 14, height = 6.5, dpi = 300, bg = "white")
