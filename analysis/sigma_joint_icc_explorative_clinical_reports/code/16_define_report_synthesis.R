#### REPORT PAGE: CLINICAL SYNTHESIS AND FOOTER ####
# reads:  nothing (defines a function used by step 20)
# writes: nothing
#
# Three bullets written from the participant's numbers, then a grey footer guide.

# Not drawn while show_synthesis is FALSE in main.R; kept so it can be switched back on.
low_consistency_note <- paste("treat adjacent ranks as interchangeable. Low consistency may reflect hurried or",
                              "inconsistent responding OR genuinely undifferentiated distress.")
consistency_notes <- c(
  "Very high" = "symptom ranks are well determined; adjacent ranks can be read as ordered.",
  "High"      = "symptom ranks are well determined; adjacent ranks can be read as ordered.",
  "Moderate"  = "the broad ordering is reliable, but adjacent symptoms with similar burden may swap.",
  "Low"       = low_consistency_note,
  "Very low"  = low_consistency_note)

make_report_synthesis <- function(df_one, df_items_one) {
  top_burden <- df_items_one |> slice_max(burden, n = 1, with_ties = FALSE)
  df_active  <- filter(df_items_one, active)

  complaint <- if (nrow(df_active) == 0) {
    sprintf("No symptom is above \"None\". The strongest is %s (U − τ = %+.2f).",
            top_burden$item_text, top_burden$burden)
  } else {
    top_z <- df_active |> slice_max(burden_z, n = 1, with_ties = FALSE)
    sprintf("Primary complaint: %s (U − τ = %+.2f). Clinical signature: %s, %+.1f SD from the typical person.",
            top_burden$item_text, top_burden$burden, top_z$item_text, top_z$burden_z)
  }

  confidence <- sprintf("Profile confidence: choice consistency %.0f%% (%s) — %s",
                        100 * df_one$choice_prediction, df_one$consistency_tier,
                        consistency_notes[[df_one$consistency_tier]])

  df_safety <- filter(df_items_one, safety_item)
  safety_values <- paste(sprintf("%s %+.2f", df_safety$item_text, df_safety$burden), collapse = "; ")
  safety <- if (df_one$safety_status == "CLEAR") {
    sprintf("Safety: CLEAR — both suicidality items are below \"None\" (%s).", safety_values)
  } else {
    sprintf("Safety: REVIEW — at least one suicidality item is above \"None\" (%s). Follow up clinically.", safety_values)
  }

  bullets <- paste0("•  ", str_wrap(c(complaint, confidence, safety), width = 155, exdent = 3))
  footer  <- str_wrap(paste(
    "Panel A: utility of each symptom minus the utility of \"None\" (U − τ, before σ); above 0 = active.",
    "Panel B: the same quantity in SDs from this symptom's mean in the", report_session, "sample (clipped at ±3).",
    "Choice consistency: mean model-predicted probability of the option chosen over 105 trials (chance = 33%; in-sample).",
    "Posterior medians only; no intervals are shown."), width = 190)

  n_bullet_lines <- str_count(bullets, "\n") + 1
  y_bullets <- 1 - cumsum(c(0, head(n_bullet_lines, -1))) * 0.085 - 0.05

  ggplot() +
    annotate("text", x = 0, y = y_bullets, label = bullets, hjust = 0, vjust = 1,
             size = pt(8), family = "Arial", lineheight = 0.95) +
    annotate("segment", x = 0, xend = 1, y = 0.25, yend = 0.25, colour = "grey75", linewidth = 0.3) +
    annotate("text", x = 0, y = 0.21, label = footer, hjust = 0, vjust = 1,
             size = pt(6.5), family = "Arial", colour = "grey40", lineheight = 0.95) +
    scale_x_continuous(limits = c(0, 1), expand = c(0, 0)) +
    scale_y_continuous(limits = c(0, 1), expand = c(0, 0)) +
    theme_void(base_family = "Arial") +
    theme(plot.margin = margin(2, 0, 0, 0, "mm"))
}
