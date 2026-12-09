#### REPORT PAGE 1: TWO-PANEL SYMPTOM PROFILE ####
# reads:  nothing (defines a function used by step 20)
# writes: nothing
#
# A = compared with the other participants (z of the burden within the report_session sample; orange above
# average, blue below); B = personal burden, (U - tau) / sigma (violet; suicidality items in the reserved critical
# red with a [Safety] tag). Rows: noticeable symptoms (above None) first, then the rest, as two row-groups
# separated by a gap; within each, sorted by A. Not-noticeable rows are grey. Panel B shares A's rows.
# Dot and stem = posterior median; the 90% HDI (step 07; researcher 2026-12-08) is a soft rounded band in the
# row's colour behind the stem, so the lollipop profile stays the main shape. In A a band that runs past the
# fixed +-z_limit axis ends there with a small chevron. Plain-language titles; the formulas are on page 5.
# 2026-12-08 (researcher): titles without the letters A and B (they read as the article "a"); B's 0 is
# labelled "No burden", the "None" choice.
# Faint row guides join each label to its dots (design review, 2026-12-08).

# blank = TRUE (generic template for the "How to read" page): rows in item order, one section, no marks.
make_report_panels <- function(df_items_one, blank = FALSE) {
  section_levels <- c("Noticeable", "Not noticeable")
  df_plot <- df_items_one |>
    mutate(active = active | blank) |>
    arrange(active, if (blank) -item_number else burden_z) |>   # factor order runs bottom to top
    mutate(label   = symptom_short_labels[item_number],
           label   = if_else(safety_item, paste(label, "[Safety]"), label),
           label   = factor(label, levels = label),
           section = factor(if_else(active, section_levels[1], section_levels[2]), levels = section_levels),
           colour_norm   = case_when(!active ~ "absent", burden_z > 0 ~ "above", .default = "below"),
           colour_burden = case_when(!active ~ "absent", safety_item ~ "safety", .default = "burden"),
           burden_z_shown = pmin(pmax(burden_z, -z_limit), z_limit),
           z_lower_shown  = pmin(pmax(z_lower, -z_limit), z_limit),
           z_upper_shown  = pmin(pmax(z_upper, -z_limit), z_limit))
  df_marks <- if (blank) df_plot[0, ] else df_plot           # the data layers draw from df_marks
  df_overflow <- bind_rows(
    filter(df_marks, z_upper > z_limit) |> mutate(x = z_limit + 0.14, chevron = "›"),
    filter(df_marks, z_lower < -z_limit) |> mutate(x = -z_limit - 0.14, chevron = "‹"))

  theme_panels <- theme_pub +
    theme(panel.grid.major.y = element_line(colour = "#efefef", linewidth = 0.3),
          panel.grid.major.x = element_line(colour = pal_report[["rule"]], linewidth = 0.3),
          panel.spacing.y    = unit(5, "mm"),
          strip.text.y       = element_blank(),
          strip.text.x       = element_blank(),
          axis.text.x        = element_text(size = 9.5, colour = pal_report[["ink_secondary"]]),
          axis.title.x       = element_text(size = 9.5, colour = pal_report[["ink_secondary"]]),
          plot.title.position = "panel",
          plot.title         = element_text(size = type_pt[["section"]], face = "bold", colour = pal_report[["ink"]]),
          plot.subtitle      = element_text(size = 9, colour = pal_report[["ink_secondary"]]))   # fits the panel width
  facets <- facet_grid(section ~ ., scales = "free_y", space = "free_y")
  hdi_band <- function(lower, upper, colour) {
    geom_segment(data = df_marks, aes(x = {{ lower }}, xend = {{ upper }}, yend = label, colour = {{ colour }}),
                 linewidth = 4.6, alpha = 0.2, lineend = "round")
  }

  panel_norm <- ggplot(df_plot, aes(y = label)) +
    geom_blank() +
    geom_vline(xintercept = 0, colour = pal_report[["ink_secondary"]], linewidth = 0.5) +
    hdi_band(z_lower_shown, z_upper_shown, colour_norm) +
    geom_segment(data = df_marks, aes(x = 0, xend = burden_z_shown, yend = label, colour = colour_norm), linewidth = 1) +
    geom_point(data = df_marks, aes(x = burden_z_shown, colour = colour_norm), size = 3.2) +
    geom_text(data = df_overflow, aes(x = x, label = chevron, colour = colour_norm), size = pt(15), fontface = "bold", family = "Arial") +
    scale_colour_manual(values = c(above = pal_report[["above"]], below = pal_report[["below"]],
                                   absent = pal_report[["absent"]]), guide = "none") +
    scale_x_continuous(limits = c(-z_limit - 0.25, z_limit + 0.25), breaks = -z_limit:z_limit, expand = c(0, 0)) +
    facets + theme_panels +
    theme(axis.text.y = element_text(size = type_pt[["body"]], hjust = 0, colour = pal_report[["ink"]]),
          plot.margin = margin(1, 9, 1, 2, "mm")) +
    labs(title = "Compared with other participants", subtitle = "How far from the average participant, in SDs",
         x = "← lower than average   |   higher than average →", y = NULL)

  panel_burden <- ggplot(df_plot, aes(y = label)) +
    geom_blank() +
    geom_vline(xintercept = burden_threshold, colour = pal_report[["ink_secondary"]], linewidth = 0.5) +
    hdi_band(burden_lower, burden_upper, colour_burden) +
    geom_segment(data = df_marks, aes(x = burden_threshold, xend = burden, yend = label, colour = colour_burden), linewidth = 1) +
    geom_point(data = df_marks, aes(x = burden, colour = colour_burden), size = 3.2) +
    scale_colour_manual(values = c(burden = pal_report[["burden"]], safety = pal_report[["critical"]],
                                   absent = pal_report[["absent"]]), guide = "none") +
    scale_x_continuous(limits = if (blank) c(-2, 4), expand = expansion(mult = 0.08),
                       labels = \(b) if_else(abs(b) < 1e-9, "No burden", as.character(b))) +   # 0 is the "None" choice
    facets + theme_panels +
    theme(axis.text.y = element_blank()) +
    labs(title = "Personal burden", subtitle = "How much each symptom bothers this person, compared with a \"no burden\" choice",
         x = NULL, y = NULL)

  footnote <- sprintf("Dot: best estimate   ·   Band: %.0f%% of plausible values   ·   Grey: not noticeable", 100 * hdi_width)
  if (nrow(df_overflow) > 0) footnote <- paste0(footnote, "   ·   ‹ ›: band continues past ±", z_limit, " SD")
  panel_norm + panel_burden + plot_layout(widths = c(1, 1)) +
    plot_annotation(caption = footnote,
                    theme = theme(plot.caption = element_text(size = type_pt[["note"]], hjust = 0, colour = pal_report[["ink_secondary"]])))
}
