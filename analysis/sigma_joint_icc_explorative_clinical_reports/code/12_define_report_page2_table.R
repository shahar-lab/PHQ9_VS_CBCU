#### REPORT PAGE 3: PERCENT CHOSEN PER SYMPTOM, AS A TABLE ####
# (file name kept from the four-page layout; since 2026-12-08 the table is on page 3, with a quiet line under it:
#  the number of task items above no burden, moved here from page 1 at the researcher's request)
# reads:  nothing (defines a function used by step 20)
# writes: nothing
#
# Ported from sigma_single_participant_A (2026-12-08). Model-agnostic: from the trials alone, per symptom,
# percent chosen = times chosen / times offered (step 03; n_offered, n_chosen, pct_chosen). A "None"
# response counts as offered for both symptoms and chosen for neither. Most chosen first. Grey type,
# hairline rules, no colour; the suicidality items keep the [Safety] tag of page 1, on the same white background
# (the pale tint was removed, researcher 2026-12-08).

make_report_page2_table <- function(df_items_one) {
  n_rows <- nrow(df_items_one)
  df_table <- df_items_one |>
    arrange(desc(pct_chosen), item_number) |>
    mutate(label  = symptom_short_labels[item_number],
           label  = if_else(safety_item, paste(label, "[Safety]"), label),
           y      = n_rows + 1 - row_number(),                   # rows n_rows..1 from the top; header at n_rows + 1
           counts = sprintf("%d of %d", n_chosen, n_offered),
           pct    = sprintf("%.0f%%", 100 * pct_chosen))
  x_counts <- 0.80   # right edge of the "chosen of offered" column
  x_pct    <- 1.00   # right edge of the percent column
  grey     <- pal_report[["ink_secondary"]]

  ggplot(df_table) +
    geom_segment(aes(x = 0, xend = 1, y = y - 0.5, yend = y - 0.5), colour = pal_report[["rule"]], linewidth = 0.25) +
    geom_text(aes(x = 0.01,     y = y, label = label),  hjust = 0, family = "Arial", size = pt(type_pt[["body"]]), colour = pal_report[["ink"]]) +
    geom_text(aes(x = x_counts, y = y, label = counts), hjust = 1, family = "Arial", size = pt(10), colour = grey) +
    geom_text(aes(x = x_pct - 0.01, y = y, label = pct), hjust = 1, family = "Arial", size = pt(type_pt[["body"]]), colour = pal_report[["ink"]]) +
    annotate("text", x = c(0.01, x_counts, x_pct - 0.01), y = n_rows + 1, hjust = c(0, 1, 1), family = "Arial", size = pt(9),
             colour = grey, label = c("Symptom", "Chosen of offered", "Percent")) +
    annotate("text", x = 0.01, y = -0.3, hjust = 0, family = "Arial", size = pt(9.5), colour = grey,
             label = sprintf("Noticeable task items (above no burden): %d of %d", sum(df_items_one$active), n_rows)) +
    scale_x_continuous(limits = c(0, 1), expand = c(0, 0)) +
    # rows about as far apart as page 1's (researcher 2026-12-08): the column holds 25 row heights, the rest stays empty
    scale_y_continuous(limits = c(n_rows + 1.5 - 25, n_rows + 1.5), expand = c(0, 0)) +
    theme_void(base_family = "Arial") +
    theme(plot.title    = element_text(size = type_pt[["section"]], face = "bold", colour = pal_report[["ink"]], vjust = 1, margin = margin(b = 4)),
          plot.subtitle = element_text(size = type_pt[["sub"]], colour = grey, margin = margin(b = 4)),
          plot.margin   = margin(1, 4, 1, 2, "mm")) +
    labs(title    = "Percent picked per symptom",
         subtitle = "% of times picked when shown; picking \"None\" counts as picking neither symptom")
}
