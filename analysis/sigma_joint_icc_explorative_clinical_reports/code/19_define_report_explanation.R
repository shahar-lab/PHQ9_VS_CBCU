#### REPORT PAGE 5: HOW TO READ THE CBCU REPORT ####
# reads:  nothing (defines a function used by step 20, which passes a PNG of a blank page 1)
# writes: nothing
#
# Researcher's request, 2026-12-08: a last page in the style of an instrument manual, the same in every report.
# Left: a miniature of a blank page 1 (grey placeholders, no participant's answers; its header cropped off) with
# dashed outlines and numbered badges; right: the numbered explanations of step 18, at equal gaps. Below the
# miniature: the opening paragraph, the other pages and the closing line. Canvas in millimetres of the page
# body; coord_fixed keeps the miniature's shape. Tile outlines follow the tile layout of step 09.
# ASSUMED[panel positions]: fractions of the page-1 image, measured from the rendered page; recheck them when the
# page-1 heights change. Line height measured likewise (3.95 mm a line of 9 pt).

tile_fx <- \(x) (9 + x / 3 * (report_page_mm[["width"]] - 18)) / report_page_mm[["width"]]   # 9 mm page margins
explain_regions <- tibble(n = 1:6,
  fx0 = c(tile_fx(banner_x0) - 0.002, 0.027, 0.603, 0.027), fx1 = c(tile_fx(banner_x1) + 0.002, 0.597, 0.972, 0.700),
  fy0 = c(rep(0.083, 3), 0.330, 0.330, 0.927), fy1 = c(rep(0.326, 3), 0.924, 0.924, 0.950))
crop_top <- 0.079   # the miniature leaves out the page header (above the tiles)

wrap_lines <- \(s, width) paste(strwrap(s, width), collapse = "\n")

make_report_explanation <- function(page1_png, n_sample) {
  img <- png::readPNG(page1_png)
  img <- img[seq(ceiling(crop_top * dim(img)[1]), dim(img)[1]), , ]
  W <- 186; H <- W * dim(img)[1] / dim(img)[2]; top <- 166
  to_y    <- \(fy) top - (fy - crop_top) / (1 - crop_top) * H     # page fraction from the top -> canvas mm
  regions <- mutate(explain_regions, x0 = fx0 * W, x1 = fx1 * W, y0 = to_y(fy1), y1 = to_y(fy0),
                    # badges: cards outside their top-left corner; the comparison panel inside top-left (empty above
                    # the labels); personal burden inside top-right (empty beside its title); the footnote on the left
                    bx = c(x0[1:3] - 2.2, x0[4] + 3, x1[5] + 2.6, x0[6] - 2.2),   # personal burden: outside its right edge
                    by = c(y1[1:3] + 2.2, y1[4] - 3, y1[5] - 3, (y0[6] + y1[6]) / 2))

  x_text  <- W + 17                                      # right column: badge at x_text - 2.6, text from x_text + 1.5
  texts   <- explain_texts(n_sample)
  body    <- map_chr(texts, wrap_lines, width = 76)
  line_mm <- 3.95                                        # one 9-pt line on the rendered page
  block_h <- 5.2 + (str_count(body, "\n") + 1) * line_mm + 3.2   # heading, lines, equal gap
  df_text <- tibble(n = seq_along(texts), heading = names(texts), body = body,
                    y = top - c(0, cumsum(head(block_h, -1))))
  y_below <- top - H - 6                                 # first line under the miniature

  badge <- function(x, y, n) list(annotate("point", x = x, y = y, shape = 21, size = 5.6, stroke = 1.1,
                                           colour = "white", fill = pal_report[["ink"]]),
                                  annotate("text", x = x, y = y, label = n, colour = "white", size = pt(9),
                                           fontface = "bold", family = "Arial"))
  text_at <- function(x, y, label, size, face = "plain", colour = pal_report[["ink_secondary"]])
    annotate("text", x = x, y = y, label = label, hjust = 0, vjust = 1, family = "Arial", fontface = face,
             size = pt(size), lineheight = 1.05, colour = colour)

  ggplot() +
    annotation_raster(img, xmin = 0, xmax = W, ymin = top - H, ymax = top) +
    geom_rect(data = regions, aes(xmin = x0, xmax = x1, ymin = y0, ymax = y1), fill = NA,
              colour = pal_report[["ink"]], linewidth = 0.35, linetype = "22") +
    badge(regions$bx, regions$by, regions$n) +
    badge(rep(x_text - 2.6, nrow(df_text)), df_text$y - 1.9, df_text$n) +
    text_at(x_text + 1.5, df_text$y, df_text$heading, 10.5, "bold", pal_report[["ink"]]) +
    text_at(x_text + 1.5, df_text$y - 5.2, df_text$body, 9) +
    text_at(0, y_below, wrap_lines(explain_intro, 112), 9.5, colour = pal_report[["ink"]]) +
    text_at(0, y_below - 17, "Pages 2 to 4", 10.5, "bold", pal_report[["ink"]]) +
    text_at(0, y_below - 22.2, wrap_lines(explain_other_pages, 118), 9) +
    text_at(0, y_below - 39, explain_closing, 9.5, "bold", pal_report[["ink"]]) +
    coord_fixed(xlim = c(-3, 322), ylim = c(0, 170), expand = FALSE, clip = "off") +
    theme_void(base_family = "Arial") +
    theme(plot.margin = margin(0, 0, 0, 0, "mm"))
}
