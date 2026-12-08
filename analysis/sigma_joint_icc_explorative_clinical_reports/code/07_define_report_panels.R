#### REPORT PAGE: TWO-PANEL SYMPTOM PROFILE ####
# reads:  nothing (defines a function used by step 09)
# writes: nothing
#
# A = compared to norms (z within the report_session sample; orange above, blue below);
# B = personal burden (U - tau; violet, suicidality items in the reserved critical red with a
# [Safety] tag). Rows: noticeable symptoms (above None) first, then the rest, as two row-groups
# separated by a gap; within each, sorted by A. Not-noticeable rows are grey. Panel B shares A's rows.
# Medians only: no interval bars (researcher's decision, 2026-12-03).

make_report_panels <- function(df_items_one) {
  section_levels <- c("Noticeable", "Not noticeable")
  df_plot <- df_items_one |>
    arrange(active, burden_z) |>                       # factor order runs bottom to top
    mutate(label   = symptom_short_labels[item_number],
           label   = if_else(safety_item, paste(label, "[Safety]"), label),
           label   = factor(label, levels = label),
           section = factor(if_else(active, section_levels[1], section_levels[2]), levels = section_levels),
           colour_norm   = case_when(!active ~ "absent", burden_z > 0 ~ "above", .default = "below"),
           colour_burden = case_when(!active ~ "absent", safety_item ~ "safety", .default = "burden"),
           burden_z_shown = pmin(pmax(burden_z, -z_limit), z_limit))

  theme_panels <- theme_pub +
    theme(panel.grid.major.y = element_blank(),
          panel.grid.major.x = element_line(colour = pal_report[["rule"]], linewidth = 0.3),
          panel.spacing.y    = unit(5, "mm"),
          strip.text.y       = element_blank(),
          strip.text.x       = element_blank(),
          axis.text.x        = element_text(size = 10, colour = pal_report[["ink_secondary"]]),
          axis.title.x       = element_text(size = 10.5, colour = pal_report[["ink_secondary"]]),
          plot.title         = element_text(size = 13, face = "bold", colour = pal_report[["ink"]]),
          plot.subtitle      = element_text(size = 10.5, colour = pal_report[["ink_secondary"]]))
  facets <- facet_grid(section ~ ., scales = "free_y", space = "free_y")

  panel_norm <- ggplot(df_plot, aes(y = label)) +
    geom_vline(xintercept = 0, colour = pal_report[["ink_secondary"]], linewidth = 0.5) +
    geom_segment(aes(x = 0, xend = burden_z_shown, yend = label, colour = colour_norm), linewidth = 1) +
    geom_point(aes(x = burden_z_shown, colour = colour_norm), size = 3.2) +
    scale_colour_manual(values = c(above = pal_report[["above"]], below = pal_report[["below"]],
                                   absent = pal_report[["absent"]]), guide = "none") +
    scale_x_continuous(limits = c(-z_limit, z_limit), breaks = -z_limit:z_limit) +
    facets + theme_panels +
    theme(axis.text.y = element_text(size = 13, hjust = 0, colour = pal_report[["ink"]])) +
    labs(title = "A  Compared to norms", subtitle = "SDs from the population norm (0 = norm)",
         x = "← less than norm   |   more than norm →", y = NULL)

  # The two row-groups are told apart by the gap and the grey rows; the subtitle names the grey,
  # only when there are not-noticeable rows (replaces the rotated section strip, 2026-12-08)
  burden_subtitle <- "Utility relative to \"None\" (U − τ, before σ; 0 = None)"
  if (any(!df_plot$active)) burden_subtitle <- paste0(burden_subtitle, " · grey = not noticeable")

  panel_burden <- ggplot(df_plot, aes(y = label)) +
    geom_vline(xintercept = burden_threshold, colour = pal_report[["ink_secondary"]], linewidth = 0.5) +
    geom_segment(aes(x = burden_threshold, xend = burden, yend = label, colour = colour_burden), linewidth = 1) +
    geom_point(aes(x = burden, colour = colour_burden), size = 3.2) +
    scale_colour_manual(values = c(burden = pal_report[["burden"]], safety = pal_report[["critical"]],
                                   absent = pal_report[["absent"]]), guide = "none") +
    scale_x_continuous(expand = expansion(mult = 0.08)) +
    facets + theme_panels +
    theme(axis.text.y = element_blank()) +
    labs(title = "B  Personal burden", subtitle = burden_subtitle, x = NULL, y = NULL)

  panel_norm + panel_burden + plot_layout(widths = c(1, 1))
}
