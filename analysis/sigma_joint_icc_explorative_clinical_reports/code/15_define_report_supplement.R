#### REPORT PAGE 3: CHOICE CONSISTENCY DETAILS ####
# reads:  nothing (defines a function used by step 20)
# writes: nothing
#
# Researcher, 2026-12-08 (third round): the old supplementary table becomes "Choice consistency details", the
# numbers behind the consistency card of page 1, with the typical range in the report-session sample and
# test-retest r where it exists:
#   choice inconsistencies with burden structure: trials the model did not predict (step 01), split into its two
#     kinds, which add up to it exactly (same posterior medians; checked in step 20):
#       wrong side of "no burden": a symptom below no burden picked, or "None" while one above it was offered
#         (100% minus the step-06 agreement with the noticeable split);
#       wrong order of two symptoms: the less burdening of two noticeable symptoms picked (step 06);
#   choices that violate transitivity: no single ranking explains them (step 02, no model).
# Typical range: 25th-75th percentile (the two kinds: sessions above the floors; the others: all report-session
# participants). Test-retest: separate fit per session. ASSUMED[Pearson shown; Spearman in output/06_agreement_norms.csv].

make_report_supplement <- function(df_one, df_agreement_norms, sample_norms) {
  presence  <- filter(df_agreement_norms, measure == "presence_agree")
  ranking   <- filter(df_agreement_norms, measure == "ranking_pct")
  grey      <- pal_report[["ink_secondary"]]
  pct_range <- \(q, scale = 100) sprintf("%.0f–%.0f%%", scale * q[1], scale * q[2])
  pct_of    <- \(n, of) sprintf("%.0f%%  (%d of %d)", 100 * n / of, n, of)
  n_wrong   <- df_one$n_trials - df_one$n_model_top
  n_side    <- df_one$n_trials - df_one$presence_agree
  n_order   <- df_one$ranking_n - df_one$ranking_agree

  df_rows <- tibble(
    measure = c("Choice inconsistencies with burden structure", "Wrong side of \"no burden\"", "Wrong order of two symptoms",
                "Choices that violate transitivity"),
    detail  = c("choices the model did not predict (\"Incorrect\" on page 2); the two rows below add up to it",
                "a symptom below no burden picked, or \"None\" while one above it was offered",
                "the less burdening of two noticeable symptoms picked",
                "no single ranking of the symptoms and \"None\" explains them (no model)"),
    indent  = c(0, 0.025, 0.025, 0),
    participant = c(pct_of(n_wrong, df_one$n_trials),
                    if (df_one$presence_estimable) pct_of(n_side, df_one$n_trials) else presence_missing_text(df_one),
                    if (df_one$ranking_estimable) pct_of(n_order, df_one$ranking_n) else sprintf("too few trials (%d)", df_one$ranking_n),
                    pct_of(df_one$n_trials - df_one$n_transitive, df_one$n_trials)),
    typical = c(pct_range(sample_norms$wrong_q, 1),
                pct_range(1 - c(presence$norm_q75, presence$norm_q25) / df_one$n_trials),   # inverted agreement
                pct_range(1 - c(ranking$norm_q75, ranking$norm_q25)),
                pct_range(sample_norms$breaks_q, 1)),
    retest  = c("—", sprintf("%.2f  (%d)", presence$retest_pearson, presence$n_retest),
                sprintf("%.2f  (%d)", ranking$retest_pearson, ranking$n_retest), "—")) |>
    mutate(y = n() + 1 - row_number())                     # rows n..1 from the top; header at n + 1
  notes <- sprintf("Typical range: 25th–75th percentile of the %s sample (n = %d). Test-retest: each session from its own fit.",
                   report_session, sample_norms$n)
  if (!df_one$presence_estimable)
    notes <- c(notes, sprintf("Wrong side of \"no burden\" is shown only with at least %d \"None\" and %d symptom choices.",
                              presence_min_none, presence_min_symptom))
  if (!df_one$ranking_estimable)
    notes <- c(notes, sprintf("Wrong order is shown only with at least %d trials offering two noticeable symptoms.", ranking_min_pairs))
  x <- c(measure = 0, participant = 0.69, typical = 0.865, retest = 1)
  n_rows <- nrow(df_rows)

  ggplot(df_rows) +
    geom_segment(aes(x = indent, xend = 1, y = y - 0.5, yend = y - 0.5), colour = pal_report[["rule"]], linewidth = 0.25) +
    geom_text(aes(x = indent, y = y + 0.17, label = measure), hjust = 0, family = "Arial", size = pt(10), colour = pal_report[["ink"]]) +
    geom_text(aes(x = indent, y = y - 0.2, label = detail), hjust = 0, family = "Arial", size = pt(8.5), colour = grey) +
    geom_text(aes(x = x[["participant"]], y = y + 0.17, label = participant), hjust = 1, family = "Arial", size = pt(10),
              colour = if_else(str_starts(df_rows$participant, "too few"), grey, pal_report[["ink"]])) +   # not estimable: quiet
    geom_text(aes(x = x[["typical"]], y = y + 0.17, label = typical), hjust = 1, family = "Arial", size = pt(9.5), colour = grey) +
    geom_text(aes(x = x[["retest"]],  y = y + 0.17, label = retest),  hjust = 1, family = "Arial", size = pt(9.5), colour = grey) +
    annotate("text", x = x, y = n_rows + 1, hjust = c(0, 1, 1, 1), family = "Arial", size = pt(9), colour = grey,
             label = c("Measure", "This participant", "Typical range", "Retest r (n)")) +
    annotate("text", x = 0, y = 0.2 - 0.42 * seq_along(notes), label = notes, hjust = 0, vjust = 1,
             family = "Arial", size = pt(8.5), colour = grey) +
    scale_x_continuous(limits = c(0, 1), expand = c(0, 0)) +
    scale_y_continuous(limits = c(n_rows + 1.4 - 16, n_rows + 1.4), expand = c(0, 0)) +   # row height close to the table beside it
    theme_void(base_family = "Arial") +
    theme(plot.title    = element_text(size = type_pt[["section"]], face = "bold", colour = pal_report[["ink"]], margin = margin(b = 3)),
          plot.subtitle = element_text(size = type_pt[["sub"]], colour = grey, margin = margin(b = 3)),
          plot.margin   = margin(1, 4, 1, 2, "mm")) +
    labs(title = "Choice consistency details", subtitle = "Behind the consistency card on page 1")
}
