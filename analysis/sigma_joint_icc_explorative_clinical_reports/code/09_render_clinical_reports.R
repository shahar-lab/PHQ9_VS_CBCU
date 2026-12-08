#### RENDER THE CLINICAL REPORTS ####
# reads:  artifacts/report_items.rds, artifacts/report_participants.rds, artifacts/report_selection.csv,
#         data/processed/demographics.csv (gender, age for the page header)
# writes: output/09_clinical_report_<prolific_id>.pdf (one 16:9 page each),
#         output/09_clinical_reports_combined.pdf, output/09_report_selection_summary.csv
#
# Uses the page-part functions from steps 06-08.

df_report_items        <- readRDS(file.path(artifacts_dir, "report_items.rds"))
df_selection           <- read_csv(file.path(artifacts_dir, "report_selection.csv"), show_col_types = FALSE)
df_demographics        <- read_csv(file.path(data_path, "demographics.csv"), show_col_types = FALSE) |>
  select(prolific_id, gender, age)                     # one row per participant
df_report_participants <- readRDS(file.path(artifacts_dir, "report_participants.rds")) |>
  left_join(df_demographics, by = "prolific_id")

make_report_page <- function(id) {
  df_one       <- filter(df_report_participants, prolific_id == id)
  df_items_one <- filter(df_report_items, prolific_id == id)
  stopifnot(nrow(df_one) == 1, nrow(df_items_one) == n_items)

  # wrap_elements keeps panels A|B as one block, so the heights apply to the rows
  page <- make_report_header(df_one) / make_report_banner(df_one) /
    wrap_elements(full = make_report_panels(df_items_one)) / make_report_footer(df_one)
  heights <- c(0.7, 3.4, 12.6, 0.5)   # header, stat tiles, panels, supplementary line: one 16:9 screen
  if (show_synthesis) {
    page    <- page / make_report_synthesis(df_one, df_items_one)
    heights <- c(heights, 3.3)
  }
  page + plot_layout(heights = heights) +
    plot_annotation(theme = theme(plot.margin = margin(6, 8, 6, 8, "mm"))) &
    theme(plot.background = element_rect(fill = "white", colour = NA))
}

report_pages <- map(df_selection$prolific_id, make_report_page)

# One file per participant
walk2(report_pages, df_selection$prolific_id, function(page, id) {
  ggsave(file.path(output_dir, paste0("09_clinical_report_", id, ".pdf")), plot = page,
         width = report_page_mm[["width"]], height = report_page_mm[["height"]], units = "mm",
         device = cairo_pdf, bg = "white")
})

# All pages in one file for review
cairo_pdf(file.path(output_dir, "09_clinical_reports_combined.pdf"),
          width = report_page_mm[["width"]] / 25.4, height = report_page_mm[["height"]] / 25.4,
          onefile = TRUE, family = "Arial")
walk(report_pages, print)
dev.off()

# The key numbers of each report, with the top symptom in each panel, for checking
df_tops <- df_report_items |>
  filter(prolific_id %in% df_selection$prolific_id) |>
  group_by(prolific_id) |>
  summarise(top_burden_symptom    = item_text[which.max(burden)],
            top_signature_symptom = if (any(active)) item_text[active][which.max(burden_z[active])] else NA_character_,
            .groups = "drop")

df_summary <- df_selection |>
  left_join(df_tops, by = "prolific_id") |>
  mutate(choice_prediction = round(choice_prediction, 3), minus_tau = round(minus_tau, 2))
print(df_summary, width = Inf)
write_csv(df_summary, file.path(output_dir, "09_report_selection_summary.csv"))
