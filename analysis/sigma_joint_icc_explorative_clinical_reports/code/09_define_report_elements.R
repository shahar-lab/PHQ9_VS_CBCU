#### REPORT PAGES: SHARED ELEMENTS ####
# reads:  nothing (defines functions used by steps 10-20)
# writes: nothing
#
# The building blocks every page uses, so all pages share one visual language: a blank 0-3 x 0-1 canvas, text
# in pt, the page header, the tile card (rounded, with a visible border; title, large value, hairline, rows of
# grey label ... value on shared baselines), the category scale, and the type scale below. blank = TRUE draws
# grey placeholders instead of a participant's values, for the generic miniature on the "How to read" page.
# 2026-12-08 (researcher, third round): visible card borders, a red accent bar on an alert card, and the
# participant's details as a labelled block in the header.

type_pt <- c(page_title = 17, meta_label = 9, meta_value = 13, tile_title = 12, value = 28, row = 9.5,
             section = 12, sub = 9.5, body = 11, note = 8.5)

# Page-1 cards, left to right: depression burden, choice consistency, suicidal ideation (step 10; step 19 outlines them)
banner_w  <- c(1.34, 0.98, 0.60)   # ASSUMED[widths]: fit the longest texts; they and the gaps fill 0-3
banner_x0 <- c(0, cumsum(banner_w + 0.04))[1:3]
banner_x1 <- banner_x0 + banner_w
canvas_mm_per_unit <- (report_page_mm[["width"]] - 18) / 3   # 9 mm page margins
text_units <- \(s, size, bold = FALSE)                       # printed width of a string, in canvas units
  systemfonts::string_width(s, family = "Arial", size = size, weight = if_else(bold, "bold", "normal")) * 25.4 / 72 / canvas_mm_per_unit

canvas <- function() {
  ggplot() +
    scale_x_continuous(limits = c(0, 3), expand = c(0, 0)) +
    scale_y_continuous(limits = c(0, 1), expand = c(0, 0)) +
    coord_cartesian(clip = "off") +                      # card borders at the canvas edge stay whole
    theme_void(base_family = "Arial") +
    theme(plot.margin = margin(0, 0, 0, 0, "mm"))
}
tile_text <- function(x, y, label, size, colour = pal_report[["ink"]], face = "plain", hjust = 0, vjust = 0.5) {
  annotate("text", x = x, y = y, hjust = hjust, vjust = vjust, family = "Arial", fontface = face, size = pt(size),
           colour = colour, label = label)
}
skeleton <- \(x0, x1, y, h) annotate("rect", xmin = x0, xmax = x1, ymin = y - h, ymax = y + h, fill = "#e4e4e4")
round_box <- function(x0, x1, y0, y1, fill, colour = NA, r_mm = 1.8, lwd = 1.1) {
  annotation_custom(grid::roundrectGrob(r = unit(r_mm, "mm"), gp = grid::gpar(fill = fill, col = colour, lwd = lwd)),
                    xmin = x0, xmax = x1, ymin = y0, ymax = y1)
}

# Header: page title left; the participant's details right as label-value pairs (no participant ID); df_one =
# NULL leaves them out. (The amber caution chip was dropped, researcher 2026-12-08.)
make_report_header <- function(df_one, title = "CBCU Depression Symptom Profile") {
  header <- canvas() + tile_text(0.003, 0.5, title, type_pt[["page_title"]], face = "bold")
  if (!is.null(df_one)) {
    pieces <- tibble(text = c("Gender", df_one$gender, "Age", as.character(df_one$age), "Session", str_remove(df_one$time, "^time")),
                     label = rep(c(TRUE, FALSE), 3)) |>
      mutate(size = if_else(label, type_pt[["meta_label"]], type_pt[["meta_value"]]),
             w    = text_units(text, size, bold = !label),
             gap  = c(head(if_else(label, 0.012, 0.045), -1), 0),   # space after: label to value; between pairs
             x    = 2.997 - rev(cumsum(rev(w + gap))))
    header <- header + annotate("text", x = pieces$x, y = 0.5, label = pieces$text, hjust = 0, family = "Arial",
                                size = pt(pieces$size), fontface = if_else(pieces$label, "plain", "bold"),
                                colour = if_else(pieces$label, pal_report[["ink_secondary"]], pal_report[["ink"]]))
  }
  header
}

row_y <- c(0.25, 0.14, 0.04)   # baselines of the label rows, shared by all tiles (lowered: more room for the values)

# The card itself; accent = a red bar along the left edge for an alert (always beside a word, never colour alone)
tile_card <- function(x0, x1, accent = FALSE) {
  list(round_box(x0, x1, 0.01, 0.99, fill = pal_report[["tile"]], colour = "#bdbdbd"),
       if (accent) round_box(x0 + 0.007, x0 + 0.016, 0.07, 0.93, fill = pal_report[["critical"]], r_mm = 0.8))
}
# values_face / values_colour: one per row, so a missing value can be quiet (regular, grey)
stat_tile <- function(x0, x1, title, value, labels, values, value_size = type_pt[["value"]], value_colour = pal_report[["ink"]],
                      values_face = "bold", values_colour = pal_report[["ink"]], blank = FALSE, accent = FALSE) {
  y <- row_y[seq_along(labels)]
  list(tile_card(x0, x1, accent),
       tile_text(x0 + 0.03, 0.88, title, type_pt[["tile_title"]], face = "bold"),
       if (is.null(value)) NULL
       else if (blank) skeleton(x0 + 0.03, x0 + 0.03 + 0.25, 0.68, 0.06)
       else tile_text(x0 + 0.03, 0.68, value, value_size, value_colour, face = "bold"),
       annotate("segment", x = x0 + 0.03, xend = x1 - 0.03, y = row_y[1] + 0.075, yend = row_y[1] + 0.075,
                colour = pal_report[["rule"]], linewidth = 0.3),
       tile_text(x0 + 0.03, y, labels, type_pt[["row"]], pal_report[["ink_secondary"]]),
       if (length(values) == 0) NULL
       else if (blank) skeleton(x1 - 0.15, x1 - 0.03, y[seq_along(values)], 0.022)
       else tile_text(x1 - 0.03, y[seq_along(values)], values, type_pt[["row"]], values_colour, face = values_face, hjust = 1))
}

# One box per category, lowest on the left; the current category is filled black (consistency). A red-to-green
# tint was tried and reverted (researcher 2026-12-08).
level_scale <- function(x0, x1, current, levels = rev(consistency_labels), y = 0.46, text_size = 8.5, h = 0.055) {
  edges  <- seq(x0 + 0.03, x1 - 0.03, length.out = length(levels) + 1)
  is_now <- levels == current
  list(annotate("rect", xmin = head(edges, -1) + 0.005, xmax = tail(edges, -1) - 0.005, ymin = y - h,
                ymax = y + h, fill = if_else(is_now, pal_report[["ink"]], pal_report[["scale_off"]])),
       annotate("text", x = (head(edges, -1) + tail(edges, -1)) / 2, y = y, label = levels, family = "Arial",
                size = pt(text_size), fontface = if_else(is_now, "bold", "plain"),
                colour = if_else(is_now, "white", pal_report[["ink_secondary"]])))
}

# Texts shared by the pages
presence_missing_text <- function(df_one) {   # why "wrong side of no burden" is not shown
  if (df_one$n_none < presence_min_none) sprintf("too few \"None\" (%d)", df_one$n_none)
  else sprintf("too few symptoms (%d)", df_one$n_trials - df_one$n_none)
}
ordinal_pct <- function(p) {                                 # 89 -> "89th"; the lowest value -> "lowest"
  p <- round(min(p, 99))
  if (p < 1) return("lowest")
  suffix <- if (p %% 100 %in% 11:13) "th" else c("th", "st", "nd", "rd", rep("th", 6))[p %% 10 + 1]
  paste0(p, suffix)
}
signed <- \(v) str_replace(sprintf("%+.2f", v), "^-", "−")   # a true minus sign
