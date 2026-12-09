#### PRIORITY REPORT: SYMPTOM ROWS WITH INTERVALS, AND THE TABLE BESIDE THEM ####
# reads:  nothing (defines a function used by step 14)
# writes: nothing
#
# Left: one row per symptom, sorted by the person's median burden (highest on top); point = posterior
# median, bar = priority_ci_width credible interval, dashed line = None. Violet when the median is
# above None, grey below; noticeable suicidality items in the reserved critical red (as in step 07),
# and always a [Safety] tag.
# Right, on the same rows: P(top 3), the PHQ-9 answer to the parent question, and the flag.

flag_text <- c(cbcu_higher = "▲ CBCU higher", phq_higher = "▼ PHQ-9 higher", none = "")

make_priority_panels <- function(df_items_one) {
  df_plot <- df_items_one |>
    arrange(burden_median) |>                                  # factor order runs bottom to top
    mutate(label  = symptom_short_labels[item_number],
           label  = if_else(safety_item, paste(label, "[Safety]"), label),
           label  = factor(label, levels = label),
           colour = case_when(!noticeable ~ "absent", safety_item ~ "safety", .default = "burden"),
           p_text   = sprintf("%.0f%%", 100 * p_top_n),
           phq_text = sprintf("%d  %s", phq9_answer, phq9_answer_labels[as.character(phq9_answer)]),
           flag_txt = flag_text[flag])

  # Symmetric about None (PI rule for parameter axes); ASSUMED[at least -2 to +2, whole units, per page]
  x_limit <- max(2, ceiling(max(abs(c(df_plot$burden_lower, df_plot$burden_upper)))))

  theme_rows <- theme_pub +
    theme(panel.grid.major.y = element_blank(),
          panel.grid.major.x = element_line(colour = pal_report[["rule"]], linewidth = 0.3),
          axis.text.x   = element_text(size = 10, colour = pal_report[["ink_secondary"]]),
          axis.title.x  = element_text(size = 10.5, colour = pal_report[["ink_secondary"]]),
          plot.title    = element_text(size = 13, face = "bold", colour = pal_report[["ink"]]),
          plot.subtitle = element_text(size = 10.5, colour = pal_report[["ink_secondary"]]))

  panel_rows <- ggplot(df_plot, aes(y = label)) +
    geom_vline(xintercept = burden_threshold, linetype = "dashed", colour = pal_report[["ink_secondary"]],
               linewidth = 0.5) +
    geom_segment(aes(x = burden_lower, xend = burden_upper, yend = label, colour = colour),
                 linewidth = 1.6, alpha = 0.35, lineend = "round") +
    geom_point(aes(x = burden_median, colour = colour), size = 3.2) +
    scale_colour_manual(values = c(burden = pal_report[["burden"]], safety = pal_report[["critical"]],
                                   absent = pal_report[["absent"]]), guide = "none") +
    scale_x_continuous(limits = c(-x_limit, x_limit), breaks = -x_limit:x_limit) +
    theme_rows +
    theme(axis.text.y = element_text(size = 13, hjust = 0, colour = pal_report[["ink"]])) +
    labs(title = "Which symptoms weigh most for this person",
         subtitle = sprintf("Burden relative to \"None\" (dashed line): point = median, bar = %.0f%% credible interval",
                            100 * priority_ci_width),
         x = "← not noticeable   |   noticeable →", y = NULL)

  # Table columns, left-aligned at fixed x positions; headers on the top axis
  # ASSUMED[column spacing for the 16:9 page: the longest PHQ-9 text ends before the flag column]
  col_x <- c(p = 0, phq = 1.2, flag = 4.9)
  panel_table <- ggplot(df_plot, aes(y = label)) +
    geom_text(aes(x = col_x[["p"]], label = p_text), hjust = 0, family = "Arial", size = pt(11),
              colour = pal_report[["ink"]]) +
    geom_text(aes(x = col_x[["phq"]], label = phq_text), hjust = 0, family = "Arial", size = pt(11),
              colour = pal_report[["ink"]]) +
    geom_text(aes(x = col_x[["flag"]], label = flag_txt), hjust = 0, family = "Arial", size = pt(11),
              fontface = "bold", colour = pal_report[["ink"]]) +
    scale_x_continuous(limits = c(0, 6.8), breaks = col_x, position = "top",
                       labels = c(sprintf("P(top %d)", priority_top_n), "PHQ-9 answer", "Flag"),
                       expand = c(0, 0)) +
    theme_void(base_family = "Arial") +
    theme(axis.text.x.top = element_text(size = 10.5, face = "bold", hjust = 0,
                                         colour = pal_report[["ink_secondary"]]),
          plot.margin = margin(0, 0, 0, 4, "mm"))

  panel_rows + panel_table + plot_layout(widths = c(1.2, 1))
}
