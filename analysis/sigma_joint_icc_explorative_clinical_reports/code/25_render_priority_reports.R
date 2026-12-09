#### RENDER THE PRIORITY REPORTS ####
# reads:  artifacts/priority_items.rds, artifacts/report_participants.rds, artifacts/report_selection.csv,
#         data/processed/demographics.csv
# writes: output/25_priority_report_<prolific_id>.pdf (one 16:9 page each),
#         output/25_priority_reports_combined.pdf, output/25_priority_items.csv
#
# Uses make_report_header() from step 09 and make_priority_panels() from step 24.

df_priority_items <- readRDS(file.path(artifacts_dir, "priority_items.rds"))
df_selection      <- read_csv(file.path(artifacts_dir, "report_selection.csv"), show_col_types = FALSE)
df_demographics   <- read_csv(file.path(data_path, "demographics.csv"), show_col_types = FALSE) |>
  select(prolific_id, gender, age)
df_participants   <- readRDS(file.path(artifacts_dir, "report_participants.rds")) |>
  select(prolific_id, time, consistency_tier) |>
  left_join(df_demographics, by = "prolific_id")

# One line under the header: PHQ-9 sum, noticeable symptoms (median, and whole interval), consistency
make_priority_summary_line <- function(df_one, df_items_one) {
  canvas() +
    tile_text(0.005, 0.5, sprintf(paste(
      "PHQ-9 sum: %d   ·   Noticeable symptoms: %d of %d (%d with the whole interval above \"None\")",
      "  ·   Choice consistency: %s"),
      first(df_items_one$phq9_sum), sum(df_items_one$noticeable), n_items,
      sum(df_items_one$clearly_above_none), df_one$consistency_tier), 12, pal_report[["ink"]])
}

# Notes under the panels, two lines: how to read P(top 3), then the flags
make_priority_notes <- function() {
  note_top_n <- sprintf("P(top %d): share of posterior draws in which the symptom is among this person's %d highest.",
                        priority_top_n, priority_top_n)
  note_flags <- sprintf(paste("▲ CBCU higher: whole interval above \"None\" but PHQ-9 answer %d.",
                              "   ▼ PHQ-9 higher: whole interval below \"None\" but PHQ-9 answer %d or more."),
                        flag_cbcu_higher_phq_max, flag_phq_higher_phq_min)
  canvas() +
    tile_text(0.005, 0.75, note_top_n, 10, pal_report[["ink_secondary"]]) +
    tile_text(0.005, 0.25, note_flags, 10, pal_report[["ink_secondary"]])
}

make_priority_page <- function(id) {
  df_one       <- filter(df_participants, prolific_id == id)
  df_items_one <- filter(df_priority_items, prolific_id == id)
  stopifnot(nrow(df_one) == 1, nrow(df_items_one) == n_items)

  page <- make_report_header(df_one) / make_priority_summary_line(df_one, df_items_one) /
    wrap_elements(full = make_priority_panels(df_items_one)) / make_priority_notes()
  page + plot_layout(heights = c(0.7, 0.6, 13.9, 1.0)) +   # header, summary line, rows, two-line notes
    plot_annotation(theme = theme(plot.margin = margin(6, 8, 6, 8, "mm"))) &
    theme(plot.background = element_rect(fill = "white", colour = NA))
}

priority_pages <- map(df_selection$prolific_id, make_priority_page)

walk2(priority_pages, df_selection$report_tag, function(page, tag) {   # named like the clinical reports (step 05)
  ggsave(file.path(output_dir, paste0("25_priority_report_", tag, ".pdf")), plot = page,
         width = report_page_mm[["width"]], height = report_page_mm[["height"]], units = "mm",
         device = cairo_pdf, bg = "white")
})

cairo_pdf(file.path(output_dir, "25_priority_reports_combined.pdf"),
          width = report_page_mm[["width"]] / 25.4, height = report_page_mm[["height"]] / 25.4,
          onefile = TRUE, family = "Arial")
walk(priority_pages, print)
dev.off()

# The numbers behind every row, for checking
df_priority_items |>
  select(prolific_id, item_number, item_text, burden_median, burden_lower, burden_upper, p_top_n,
         phq9_item, phq9_answer, flag) |>
  mutate(across(c(burden_median, burden_lower, burden_upper, p_top_n), \(x) round(x, 3))) |>
  write_csv(file.path(output_dir, "25_priority_items.csv"))
