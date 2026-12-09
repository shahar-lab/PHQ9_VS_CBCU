#### REPORT PAGE 1: THREE CARDS ####
# reads:  nothing (defines a function used by step 20; uses the elements of step 09)
# writes: nothing
#
# Three cards, one per question (researcher's decisions 2026-12-08, third round):
#   1 Depression burden: two equal headline values side by side, the overall burden label on the task scale (not
#     PHQ-9 bands) with its percentile among the study participants (step 03) | x of 9 noticeable PHQ-9 symptoms;
#     row: "no burden indicated", the trials on which "None" was picked.
#   2 Choice consistency: category, the mean choice predictability (mean probability of the chosen option), the
#     five-category scale; row: choice inconsistencies with burden structure, the trials the model did not
#     predict (step 01; "Incorrect" on page 2); under it, small: choices that violate transitivity (step 02, no model).
#   3 Suicidal ideation: Yes / No in plain black (researcher: no red, no accent bar; the word is enough), and gently
#     beside it how many of the two suicidality items are noticeable; rows: credibility (step 08) and how often the
#     two items were picked. CBCU only.
# blank = TRUE: the generic template for the "How to read" page, grey placeholders instead of values.

make_report_banner <- function(df_one, blank = FALSE) {
  x0 <- banner_x0
  x1 <- banner_x1
  grey     <- pal_report[["ink_secondary"]]
  x_div    <- x0[1] + 0.82                                   # divider: burden label (room for "Moderately Severe") | symptom count
  pct_word <- if (df_one$burden_pct < 1) "lowest among participants" else paste(ordinal_pct(df_one$burden_pct), "percentile among participants")
  value_or_blank <- function(x, y, label, size, w, colour = pal_report[["ink"]], hjust = 0) {
    if (blank) skeleton(if (hjust == 0) x else x - w, if (hjust == 0) x + w else x, y, 0.05)
    else tile_text(x, y, label, size, colour, face = "bold", hjust = hjust)
  }
  pct <- \(n) sprintf("%.0f%%", 100 * n / df_one$n_trials)

  canvas() +
    # 1 Depression burden
    stat_tile(x0[1], x1[1], "Depression burden", NULL, character(0), character(0), blank = blank) +
    annotate("text", x = x0[1] + 0.03, y = row_y[1], hjust = 0, family = "Arial", size = pt(type_pt[["row"]]), colour = grey,
             parse = TRUE, label = sprintf("'Burden indicated on '*bold('%s')",                   # a symptom picked, not "None"
                                           if (blank) "__ of 105 trials" else sprintf("%d of %d trials", df_one$n_trials - df_one$n_none, df_one$n_trials))) +
    value_or_blank(x0[1] + 0.03, 0.72, df_one$burden_label, if (nchar(df_one$burden_label) > 12) 21 else 24, 0.30) +
    tile_text(x0[1] + 0.03, 0.55, if (blank) "percentile among participants" else pct_word, 10, grey) +
    annotate("segment", x = x_div, xend = x_div, y = 0.47, yend = 0.82, colour = pal_report[["rule"]], linewidth = 0.4) +
    value_or_blank(x_div + 0.04, 0.72, sprintf("%d of 9", df_one$n_active_phq9), 24, 0.22) +
    tile_text(x_div + 0.04, 0.55, "noticeable symptoms", 10, grey) +
    # 2 Choice consistency
    stat_tile(x0[2], x1[2], "Choice consistency", df_one$consistency_tier, value_size = 22,
              c("Choice inconsistencies with burden structure", "Choices that violate transitivity"),
              c(pct(df_one$n_trials - df_one$n_model_top), pct(df_one$n_trials - df_one$n_transitive)), blank = blank) +
    value_or_blank(x1[2] - 0.03, 0.71, sprintf("%.0f%%", 100 * df_one$choice_prediction), 22, 0.17, hjust = 1) +
    tile_text(x1[2] - 0.03, 0.575, "mean choice predictability", 10, grey, hjust = 1) +
    level_scale(x0[2], x1[2], if (blank) "" else df_one$consistency_tier, y = 0.43) +
    # 3 Suicidal ideation
    stat_tile(x0[3], x1[3], "Suicidal ideation", if (df_one$si_noticeable) "Yes" else "No",
              c("Credibility", "Death / self-harm picked"),
              c(df_one$si_credibility, sprintf("%d of %d", df_one$si_n_chosen, df_one$si_n_offered)), blank = blank) +
    value_or_blank(x1[3] - 0.03, 0.73, sprintf("%d of 2", df_one$n_safety_active), 16, 0.09, grey, hjust = 1) +
    annotate("text", x = x1[3] - 0.03, y = 0.64, label = "noticeable suicidal\nideation symptoms", hjust = 1, vjust = 1,
             family = "Arial", size = pt(10), lineheight = 0.95, colour = grey)
}
