#### REPORT PAGE 4: PHQ-9 ####
# reads:  nothing (defines a function used by step 20; uses the elements of step 09)
# writes: nothing
#
# The PHQ-9 of the same session on its own page (the CBCU pages stay CBCU only). Researcher, 2026-12-08:
#   card:   the sum score with its severity band and the cut-offs (bands and reference in main.R); the item-9 card
#           was removed (third round), so item 9 is read in its table row;
#   table:  the nine questions, each with its four answer options (the chosen one filled) and its CBCU item(s)
#           with their personal burden (u - tau) / sigma, the values of page 1; black dot = noticeable, hollow = not
#           (no red for the suicidality items: researcher 2026-12-08); the key stacked at the right of the card row,
#           above the CBCU column. Rows sorted by the highest burden of their CBCU items, items within a row likewise.
#           Item 9 on the same white background (pale tint removed, researcher 2026-12-08).

make_report_phq9 <- function(df_phq_one, df_items_one) {
  grey    <- pal_report[["ink_secondary"]]
  answers <- unlist(df_phq_one[paste0("phq9_", 1:9)])
  total   <- df_phq_one$phq9_sum
  band_i  <- findInterval(total, phq9_severity_breaks)
  stopifnot(sum(answers) == total, !is.na(phq9_severity_labels[band_i]))

  w_card <- 0.90                                         # narrow (researcher 2026-12-08, twice); fits "16 of 27" + "Moderately severe"
  band   <- phq9_severity_labels[band_i]
  tiles <- canvas() +
    stat_tile(0, w_card, "PHQ-9 total score", sprintf("%d of 27", total), "Cut-offs",
              sprintf("%s  (Kroenke et al., 2001)", paste(head(phq9_severity_breaks[-1], -1), collapse = " · "))) +
    tile_text(w_card - 0.03, 0.71, band, if (nchar(band) > 12) 15 else 22, face = "bold", hjust = 1) +   # "Moderately severe" fits
    tile_text(w_card - 0.03, 0.545, sprintf("severity band (%d–%d)", phq9_severity_breaks[band_i], phq9_severity_breaks[band_i + 1] - 1),
              10, grey, hjust = 1) +
    annotate("point", x = 2.205, y = c(0.20, 0.02), shape = 21, size = 2.6, stroke = 0.9,
             colour = pal_report[c("ink", "absent")], fill = c(pal_report[["ink"]], "white")) +
    tile_text(2.225, c(0.20, 0.02), c("noticeable", "not noticeable"), 9, grey)   # key of the CBCU dots, one under the other

  # Rows sorted by CBCU burden; each question's CBCU items (one or two) stacked in its row
  df_cbcu <- df_items_one |>
    transmute(q = phq9_symptom, label = symptom_short_labels[item_number], burden, active,
              mark = if_else(active, "burden", "absent"),
              fill_key = if_else(active, mark, "empty")) |>
    arrange(desc(burden))
  df_q <- tibble(q = 1:9, question = phq9_short_questions, answer = answers) |>
    left_join(summarise(df_cbcu, top = max(burden), .by = q), by = "q") |>
    arrange(desc(top)) |>
    mutate(y = 10 - row_number())
  df_cbcu <- df_cbcu |>
    left_join(select(df_q, q, y_row = y), by = "q") |>
    mutate(y = y_row + (n() == 2) * c(0.2, -0.2)[row_number()], .by = q)   # two items: one above, one below
  likert <- c("Not\nat all", "Several\ndays", "More than\nhalf the days", "Nearly\nevery day")
  df_likert <- crossing(df_q, k = 0:3) |>
    mutate(xmin = 0.405 + 0.075 * k, chosen = k == answer)

  table <- ggplot() +
    geom_segment(data = df_q, aes(x = 0, xend = 1, y = y - 0.5, yend = y - 0.5), colour = pal_report[["rule"]], linewidth = 0.25) +
    geom_text(data = df_q, aes(x = 0.005, y = y, label = q), hjust = 0, family = "Arial", size = pt(10), colour = grey) +
    geom_text(data = df_q, aes(x = 0.025, y = y, label = question), hjust = 0, family = "Arial", size = pt(10.5), colour = pal_report[["ink"]]) +
    geom_rect(data = df_likert, aes(xmin = xmin + 0.002, xmax = xmin + 0.073, ymin = y - 0.25, ymax = y + 0.25,
                                    fill = if_else(chosen, "likert_on", "likert_off"))) +
    geom_text(data = df_likert, aes(x = xmin + 0.0375, y = y, label = likert[k + 1]), family = "Arial", size = pt(7.5),
              lineheight = 0.9, colour = if_else(df_likert$chosen, "white", "#595959"),
              fontface = if_else(df_likert$chosen, "bold", "plain")) +
    geom_point(data = df_cbcu, aes(x = 0.735, y = y, colour = mark, fill = fill_key), shape = 21, size = 2.8, stroke = 0.9) +
    geom_text(data = df_cbcu, aes(x = 0.747, y = y, label = label), hjust = 0, family = "Arial", size = pt(9.5),
              colour = if_else(df_cbcu$active, pal_report[["ink"]], grey)) +
    geom_text(data = df_cbcu, aes(x = 0.995, y = y, label = signed(burden)), hjust = 1, family = "Arial", size = pt(9.5),
              colour = if_else(df_cbcu$active, pal_report[["ink"]], grey)) +
    annotate("text", x = c(0.025, 0.405, 0.735, 0.995), y = 10.02, hjust = c(0, 0, 0, 1), family = "Arial", size = pt(9), colour = grey,
             label = c("PHQ-9 question (past two weeks)", "Answer", "CBCU item", "Personal burden (vs no burden = 0)")) +
    scale_fill_manual(values = c(empty = "white", burden = pal_report[["ink"]],
                                 likert_on = pal_report[["ink"]], likert_off = pal_report[["scale_off"]]), guide = "none") +
    scale_colour_manual(values = c(burden = pal_report[["ink"]], absent = pal_report[["absent"]]), guide = "none") +
    scale_x_continuous(limits = c(-0.005, 1), expand = c(0, 0)) +
    scale_y_continuous(limits = c(0.4, 10.5), expand = c(0, 0)) +
    theme_void(base_family = "Arial") +
    theme(plot.caption = element_text(size = type_pt[["note"]], hjust = 0, colour = grey, lineheight = 1.2, margin = margin(t = 4)),
          plot.margin  = margin(4, 0, 0, 0, "mm")) +
    labs(caption = paste0("Personal burden: the values of the Personal burden panel on page 1, (u − τ) / σ; above 0 = noticeable. ",
                          "Rows sorted by it.\nSeverity bands: ", phq9_severity_ref))

  tiles / table + plot_layout(heights = c(4.6, 13.0))
}
