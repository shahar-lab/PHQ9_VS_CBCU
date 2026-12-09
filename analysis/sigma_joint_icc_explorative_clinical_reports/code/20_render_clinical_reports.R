#### RENDER THE CLINICAL REPORTS ####
# reads:  artifacts/report_items.rds, report_item_hdi.rds, report_participants.rds, report_suicidality.rds,
#         report_selection.csv, agreement.rds, trial_transitivity.csv, trial_entropy.csv; data/processed/demographics.csv, phq.csv
# writes: output/20_clinical_report_<report_tag>.pdf (five 16:9 pages each; e.g. 01_minimal-burden_very-high-consistency_A),
#         output/20_clinical_reports_combined.pdf, output/20_report_selection_summary.csv
#
# Five pages per participant (researcher, 2026-12-08, third round): 1 CBCU Depression Symptom Profile; 2 CBCU Trial
# by Trial (response time over model prediction); 3 CBCU Depression Profile Details (percent picked | choice
# consistency details); 4 PHQ-9 Depression Questionnaire; 5 How to Read the CBCU Report, the same page in every
# report (a blank page-1 template). Page numbers bottom right. Steps 09-19. The amber caution chip was dropped
# (researcher 2026-12-08: too dramatic); the tinted consistency scale on page 1 carries the level.

if (show_synthesis) stop("show_synthesis = TRUE: the synthesis text is not part of the five-page layout")
read_artifact    <- \(file) readRDS(file.path(artifacts_dir, file))
df_report_items  <- read_artifact("report_items.rds") |>
  left_join(read_artifact("report_item_hdi.rds"), by = c("prolific_id", "item_number"))   # 90% HDI, step 07
df_selection     <- read_csv(file.path(artifacts_dir, "report_selection.csv"), show_col_types = FALSE)
agreement        <- read_artifact("agreement.rds")
df_trials        <- read_csv(file.path(artifacts_dir, "trial_transitivity.csv"), show_col_types = FALSE) |>
  left_join(read_csv(file.path(artifacts_dir, "trial_entropy.csv"), show_col_types = FALSE) |>
              select(prolific_id, trial, p_chosen, model_right), by = c("prolific_id", "trial"))
df_phq           <- read_csv(file.path(data_path, "phq.csv"), show_col_types = FALSE) |> filter(time == report_session)
df_demographics  <- read_csv(file.path(data_path, "demographics.csv"), show_col_types = FALSE) |> select(prolific_id, gender, age)
df_all_participants <- read_artifact("report_participants.rds")             # the whole report-session sample
df_report_participants <- df_all_participants |>
  left_join(df_demographics, by = "prolific_id") |>
  left_join(select(agreement$participants, -n_trials, -n_none), by = "prolific_id") |>
  left_join(select(read_artifact("report_suicidality.rds"), -n_safety_active, -consistency_tier), by = "prolific_id")
share_q      <- \(n) 100 * quantile(1 - n / df_all_participants$n_trials, c(0.25, 0.75))
sample_norms <- list(n = nrow(df_all_participants),   # typical ranges for the consistency details
                     breaks_q = share_q(df_all_participants$n_transitive), wrong_q = share_q(df_all_participants$n_model_top))
# The two kinds of model error add up to all of them (same medians): wrong side of "no burden" + wrong order
with(filter(df_report_participants, !is.na(presence_agree)),
     stopifnot(n_trials - n_model_top == (n_trials - presence_agree) + (ranking_n - ranking_agree)))

page_theme <- function(page, k) {
  page + plot_annotation(caption = sprintf("%d / 5", k),
                         theme = theme(plot.margin = margin(7, 9, 4, 9, "mm"),
                                       plot.caption = element_text(size = 8, colour = pal_report[["ink_secondary"]], hjust = 1))) &
    theme(plot.background = element_rect(fill = "white", colour = NA))
}
with_header <- \(header, body) header / wrap_elements(full = body) + plot_layout(heights = c(0.9, 17.6))
divider <- ggplot() + annotate("segment", x = 0, xend = 1, y = 0.5, yend = 0.5, colour = "#bdbdbd", linewidth = 0.4) +   # between the page-2 plots
  scale_x_continuous(limits = c(0, 1), expand = c(0, 0)) + theme_void()
page_one <- function(df_one, df_items_one, blank = FALSE) {
  page_theme(make_report_header(if (blank) NULL else df_one) / make_report_banner(df_one, blank) /
               wrap_elements(full = make_report_panels(df_items_one, blank)) + plot_layout(heights = c(0.9, 5.0, 12.6)), 1)
}

make_report_pages <- function(id) {
  df_one        <- filter(df_report_participants, prolific_id == id)
  df_items_one  <- filter(df_report_items, prolific_id == id)
  df_trials_one <- filter(df_trials, prolific_id == id)
  df_phq_one    <- filter(df_phq, prolific_id == id)
  stopifnot(nrow(df_one) == 1, nrow(df_items_one) == n_items, nrow(df_trials_one) == df_one$n_trials, !anyNA(df_trials_one$model_right),
            nrow(df_phq_one) == 1, !anyNA(df_items_one$burden_lower), !is.na(df_one$si_credibility))

  page2 <- page_theme(with_header(make_report_header(df_one, "CBCU Trial by Trial"),
    wrap_elements(full = make_prediction_header()) / make_report_prediction_trials(df_trials_one) / divider / make_report_rt_trials(df_trials_one) +
      plot_layout(heights = c(0.17, 1, 0.09, 1))), 2)
  page3 <- page_theme(with_header(make_report_header(df_one, "CBCU Depression Profile Details"),
    wrap_elements(full = make_report_page2_table(df_items_one)) |
      wrap_elements(full = make_report_supplement(df_one, agreement$norms, sample_norms))), 3)
  page4 <- page_theme(with_header(make_report_header(df_one, "PHQ-9 Depression Questionnaire"),   # it shows CBCU burden too
                                  make_report_phq9(df_phq_one, df_items_one)), 4)
  list(page_one(df_one, df_items_one), page2, page3, page4, page5)
}

# Page 5 is the same in every report: a miniature of a blank page 1 (the layout of the first selected report, every
# value a grey placeholder, no marks in the panels), drawn to a temporary PNG first
id_template <- df_selection$prolific_id[1]
blank_png   <- tempfile(fileext = ".png")
ragg::agg_png(blank_png, width = report_page_mm[["width"]], height = report_page_mm[["height"]], units = "mm", res = 220)
print(page_one(filter(df_report_participants, prolific_id == id_template), filter(df_report_items, prolific_id == id_template), blank = TRUE))
invisible(dev.off())
page5 <- page_theme(with_header(make_report_header(NULL, "How to Read the CBCU Report"),
                                make_report_explanation(blank_png, sample_norms$n)), 5)

report_pages <- map(df_selection$prolific_id, make_report_pages) |> set_names(df_selection$prolific_id)
open_report_pdf <- \(path) cairo_pdf(path, width = report_page_mm[["width"]] / 25.4, height = report_page_mm[["height"]] / 25.4,
                                     onefile = TRUE, family = "Arial", bg = "white")
iwalk(report_pages, function(pages, id) {               # one file per participant, five pages, named by profile (step 05)
  open_report_pdf(file.path(output_dir, paste0("20_clinical_report_", df_selection$report_tag[df_selection$prolific_id == id], ".pdf")))
  walk(pages, print)
  invisible(dev.off())
})
open_report_pdf(file.path(output_dir, "20_clinical_reports_combined.pdf"))   # all pages, for review
walk(report_pages, \(pages) walk(pages, print))
invisible(dev.off())

df_summary <- df_selection |>                           # the key numbers of each report, for checking
  left_join(select(df_report_participants, prolific_id, n_active_phq9, burden_pct, n_none, n_trials, n_model_top, n_transitive,
                   presence_agree, ranking_agree, ranking_n, presence_estimable, ranking_estimable,
                   n_safety_active, si_noticeable, si_p_above_none, si_credibility), by = "prolific_id") |>
  mutate(choice_prediction = round(choice_prediction, 3), minus_tau = round(minus_tau, 2),
         burden_pct = round(burden_pct), si_p_above_none = round(si_p_above_none, 3))
print(df_summary, width = Inf)
write_csv(df_summary, file.path(output_dir, "20_report_selection_summary.csv"))
