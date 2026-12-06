#### REPORT PAGE: HEADER, STAT TILES AND FOOTER LINE ####
# reads:  nothing (defines functions used by step 09)
# writes: nothing
#
# All are ggplots on a blank 0-3 x 0-1 canvas, so they stack in patchwork with the panels.
# Tiles: bold title, large value, secondary sub-line. The consistency tile leads with its category
# and shows the five-category scale with the current one filled. The safety tile carries status
# colour on a chip WITH its word, never colour alone.

canvas <- function() {
  ggplot() +
    scale_x_continuous(limits = c(0, 3), expand = c(0, 0)) +
    scale_y_continuous(limits = c(0, 1), expand = c(0, 0)) +
    theme_void(base_family = "Arial") +
    theme(plot.margin = margin(0, 0, 0, 0, "mm"))
}
tile_text <- function(x, y, label, size, colour = pal_report[["ink"]], face = "plain", hjust = 0) {
  annotate("text", x = x, y = y, hjust = hjust, family = "Arial", fontface = face, size = pt(size),
           colour = colour, label = label)
}

make_report_header <- function(df_one) {
  canvas() +
    tile_text(0.005, 0.5, "CBCU symptom profile — depression", 15, face = "bold") +
    tile_text(2.995, 0.5, sprintf("Participant %s   ·   Session %s", df_one$prolific_id, df_one$time),
              11, pal_report[["ink_secondary"]], hjust = 1)
}

stat_tile <- function(x0, x1, title, value, sub) {
  list(annotate("rect", xmin = x0, xmax = x1, ymin = 0.03, ymax = 0.97,
                fill = pal_report[["tile"]], colour = pal_report[["rule"]], linewidth = 0.3),
       tile_text(x0 + 0.03, 0.86, title, 14, face = "bold"),
       if (!is.null(value)) tile_text(x0 + 0.03, 0.58, value, 28, face = "bold"),
       tile_text(x0 + 0.03, 0.12, sub, 10.5, pal_report[["ink_secondary"]]))
}

# Five boxes, lowest category on the left; the participant's category is filled
consistency_scale <- function(x0, x1, current) {
  levels <- rev(consistency_labels)
  edges  <- seq(x0 + 0.03, x1 - 0.03, length.out = length(levels) + 1)
  is_now <- levels == current
  list(annotate("rect", xmin = head(edges, -1) + 0.005, xmax = tail(edges, -1) - 0.005,
                ymin = 0.24, ymax = 0.40, fill = if_else(is_now, pal_report[["ink"]], pal_report[["scale_off"]])),
       annotate("text", x = (head(edges, -1) + tail(edges, -1)) / 2, y = 0.32, label = levels,
                family = "Arial", size = pt(9.5), fontface = if_else(is_now, "bold", "plain"),
                colour = if_else(is_now, "white", pal_report[["ink_secondary"]])))
}

make_report_banner <- function(df_one) {
  safety_word <- if (df_one$safety_status == "CLEAR") "Clear" else "Review"
  chip_fill   <- if (df_one$safety_status == "CLEAR") pal_report[["good"]] else pal_report[["critical"]]
  gap <- 0.04
  w   <- (3 - 2 * gap) / 3
  x   <- c(0, w + gap, 2 * (w + gap))

  canvas() +
    stat_tile(x[1], x[1] + w, "Symptoms noticeable to the respondent",
              sprintf("%d of %d", df_one$n_active, n_items),
              sprintf("Global burden: %s (−τ = %+.2f)", df_one$burden_label, df_one$minus_tau)) +
    # Consistency: category leads, percentage after it, scale below
    stat_tile(x[2], x[2] + w, "Choice consistency", df_one$consistency_tier,
              "Mean predicted probability of each choice · chance 33%") +
    tile_text(x[2] + w - 0.03, 0.58, sprintf("%.0f%%", 100 * df_one$choice_prediction), 20,
              pal_report[["ink_secondary"]], face = "bold", hjust = 1) +
    consistency_scale(x[2], x[2] + w, df_one$consistency_tier) +
    stat_tile(x[3], x[3] + w, "Suicidality items reported as present",
              sprintf("%d of %d", df_one$n_safety_active, length(safety_items)),
              "Better off dead · thoughts of hurting yourself") +
    # status chip, right of the value: colour plus its word
    annotate("rect", xmin = x[3] + w - 0.30, xmax = x[3] + w - 0.03, ymin = 0.47, ymax = 0.69, fill = chip_fill) +
    tile_text(x[3] + w - 0.165, 0.58, safety_word, 13, "white", face = "bold", hjust = 0.5)
}

# Small supplementary line under the panels: raw None choices and intransitive choices
make_report_footer <- function(df_one) {
  n_break <- df_one$n_trials - df_one$n_transitive
  canvas() +
    tile_text(0.005, 0.5, sprintf(paste(
      "Supplementary:   \"None\" chosen on %d of %d trials (%.0f%%)   ·   Choices that break transitivity",
      "(not explained by any single ranking of the symptoms and None): %d of %d (%.0f%%)"),
      df_one$n_none, df_one$n_trials, 100 * df_one$n_none / df_one$n_trials,
      n_break, df_one$n_trials, 100 * n_break / df_one$n_trials), 10, pal_report[["ink_secondary"]])
}
