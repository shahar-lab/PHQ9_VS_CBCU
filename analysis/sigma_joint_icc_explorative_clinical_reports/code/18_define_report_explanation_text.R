#### REPORT PAGE 5: THE EXPLANATION TEXTS ####
# reads:  nothing (defines explain_texts() and three paragraphs, used by step 19)
# writes: nothing
#
# The words of the "How to Read the CBCU Report" page (researcher's request, 2026-12-08), one entry per numbered
# callout, plus an opening paragraph, the other pages and a closing line. Every cut-off is read from main.R,
# never typed here. Plain language first; a formula, where useful, in brackets (clinical review, 2026-12-08).
# Kept short: the six entries share the page's right column. The page is the same in every report.

explain_intro <- paste(
  "In the task the person saw two symptoms at a time, 105 times, and picked the one that bothers them more, or",
  "\"None\" (no burden). A model turns these choices into how much each symptom bothers this person; a symptom is",
  "noticeable when it ranks above no burden.")
explain_other_pages <- paste(
  "Page 2: response time and model prediction for every trial, in order (exploratory). Page 3: percent picked per",
  "symptom, counted without the model, and the consistency details with the study's typical ranges and test-retest r.",
  "Page 4: the PHQ-9 total and band, and each answer beside its CBCU items and their personal burden.")
explain_closing <- "This report supports clinical and risk assessment; it does not replace it."

explain_texts <- function(n_sample) {
  cuts <- consistency_cuts * 100
  b    <- str_replace(as.character(burden_breaks), "^-", "−")
  caps <- paste(si_cap_tiers, collapse = " or ")
  c(
    "Depression burden" = sprintf(paste(
      "Left: the overall burden, how far symptoms in general sit above no burden [−τ/σ], on the task's own scale,",
      "not PHQ-9 bands (%s below %s, %s to %s, %s to %s, %s to %s, %s above), with its percentile among the",
      "study's %d participants. Right: how many of the nine PHQ-9 symptoms rank above no burden (the 15 task items",
      "map onto them; a symptom counts when any of its items does). Burden indicated: trials a symptom was picked rather than \"None\"."),
      burden_labels[1], b[2], burden_labels[2], b[3], burden_labels[3], b[4], burden_labels[4], b[5], burden_labels[5],
      n_sample),
    "Choice consistency" = sprintf(paste(
      "How predictable the choices are, not how severe: the mean probability the model gives the chosen option",
      "(Very high ≥ %.0f%%, High ≥ %.0f%%, Moderate ≥ %.0f%%, Low ≥ %.0f%%; chance 33%%). Choice inconsistencies with",
      "burden structure: choices the model did not predict (\"Incorrect\" on page 2). Below it, choices that",
      "violate transitivity: no single ranking explains them (no model); never more than the line above."),
      cuts[["very_high"]], cuts[["high"]], cuts[["moderate"]], cuts[["low"]]),
    "Suicidal ideation" = sprintf(paste(
      "Yes when item 9a (better off dead) or 9b (hurting yourself) ranks above no burden; beside it, how many of",
      "the two do. Credibility is High when the probability that either is above no burden is ≥ %.0f%% for a Yes or",
      "≤ %.0f%% for a No; otherwise Low, and always Low at %s consistency. Picked: how often either item was chosen.",
      "A No cannot rule out risk."),
      100 * si_prob_high, 100 * si_prob_low, caps),
    "Compared with other participants" = paste(
      "Each symptom in SDs from the average study participant: orange above, blue below. A symptom can bother this",
      "person and still be below average."),
    "Personal burden" = paste(
      "Each symptom compared with a no-burden choice [(u−τ)/σ]: right of \"No burden\" is noticeable (violet; red for",
      "a suicidality item). Noticeable rows first, sorted by the comparison panel; grey rows are not noticeable."),
    "Dot and soft band" = sprintf(paste(
      "Dot: best estimate (posterior median). Band: the range holding %.0f%% of plausible values (%.0f%% HDI).",
      "A band clear of \"No burden\" means the symptom is clearly on one side of it."),
      100 * hdi_width, 100 * hdi_width))
}
