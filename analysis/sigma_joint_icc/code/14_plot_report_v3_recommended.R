#### CLINICAL REPORT, VERSION 3: PRIORITY, DISTANCE FROM TYPICAL, PHQ-9 ####
# reads: artifacts/clinical_report.rds, data/processed/demographics.csv (age, gender)
# writes: output/14_clinical_report_v3_recommended.{pdf,png}
#
# Rows in three groups, top to bottom (PI, 2026-12-02), each sorted by distance from typical:
#   red   = above None and more than report_distance_cutoff_sd above the population mean
#   blue  = above None, similar to or below the population mean
#   white = below None (not chosen over nothing)
# A: win rate against the person's other 14 symptoms, bars filled by the PHQ-9 answer.
# B: distance from the population mean at the report session, in population SDs.

clinical_report <- readRDS(file.path(artifacts_dir, "clinical_report.rds"))
person          <- clinical_report$person
group_levels    <- c("high", "typical", "below_none")   # top to bottom
group_labels    <- c(high       = sprintf("Above 'None', more than +%.1f SD above typical", person$distance_cutoff),
                     typical    = "Above 'None', similar to or below typical",
                     below_none = "Below 'None'")

# Age and gender of the report participant, for the subtitle (one demographics row per participant)
person_demographics <- read_csv(file.path(data_path, "demographics.csv"), show_col_types = FALSE) |>
  filter(prolific_id == report_participant)
if (nrow(person_demographics) != 1) stop("Expected one demographics row for ", report_participant)

row_order   <- clinical_report$symptoms |> arrange(match(group, group_levels), desc(distance_sd)) |> pull(label)
df_symptoms <- clinical_report$symptoms |>
  mutate(label = factor(as.character(label), levels = rev(as.character(row_order))),   # first level = bottom row
         group = factor(group, levels = group_levels))

# Thin lines between the groups (rows are counted from the bottom)
group_breaks <- cumsum(rev(table(df_symptoms$group)))[1:2] + 0.5
theme_report <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor   = element_blank(),
        panel.grid.major.y = element_blank(),
        plot.title         = element_text(face = "bold", size = 13))

# A: priority within the person, coloured by the PHQ-9 answer
phq_colours <- c("0" = "#F2F2F2", "1" = "#FDD49E", "2" = "#FC8D59", "3" = "#B30000")
p_priority <- ggplot(df_symptoms, aes(y = label)) +
  geom_hline(yintercept = group_breaks, colour = "grey70", linewidth = 0.3) +
  geom_col(aes(x = win_rate, fill = factor(phq_answer, levels = 0:3)),
           width = 0.7, colour = "grey60", linewidth = 0.2) +
  geom_vline(xintercept = 0.5, linetype = "dashed", colour = "grey50") +
  scale_fill_manual(values = phq_colours, drop = FALSE,
                    name = "PHQ-9 answer\n(0 = not at all,\n3 = nearly every day)") +
  scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25), labels = scales::percent) +
  labs(x = "Priority for this person: win rate against\ntheir other 14 symptoms (head to head, 'None' left out)",
       y = NULL, title = "A  Which symptoms matter most to this person") +
  theme_report

# B: distance from the typical participant, symmetric axis around 0; white dots = below None
# ASSUMED[axis at least -3 to +3 SD, widened to the next whole SD if the person is further out]
distance_limit <- max(3, ceiling(max(abs(df_symptoms$distance_sd))))
p_distance <- ggplot(df_symptoms, aes(y = label)) +
  geom_hline(yintercept = group_breaks, colour = "grey70", linewidth = 0.3) +
  geom_vline(xintercept = 0, colour = "grey40") +
  geom_segment(aes(x = 0, xend = distance_sd, yend = label), colour = "grey75") +
  geom_point(aes(x = distance_sd, fill = group), shape = 21, size = 3.2, colour = "grey30", stroke = 0.5) +
  scale_fill_manual(values = c(high = "#D55E00", typical = "#0072B2", below_none = "white"),
                    labels = group_labels, drop = FALSE, name = "CBCU group") +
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
    subtitle = sprintf(paste("Example participant (%s, age %s), %s · PHQ-9 = %d · top 3 CBCU symptoms: %s ·",
                             "%d of %d symptoms chosen over 'None' · choice consistency at the %dth percentile"),
                       person_demographics$gender, person_demographics$age,
                       person$session_label, person$phq9_sum, paste(person$top3, collapse = ", "),
                       person$n_above_none, n_items, person$sigma_percentile),
    theme    = theme(plot.title = element_text(face = "bold", size = 15), plot.subtitle = element_text(size = 9.5)))

# ASSUMED[canvas 15 x 6.5 in, wider than before to fit the second legend]
plot_name <- "14_clinical_report_v3_recommended"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 15, height = 6.5, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 15, height = 6.5, dpi = 300, bg = "white")
