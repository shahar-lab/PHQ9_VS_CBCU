#### TABLE: CHOICE CONSISTENCY CATEGORIES ####
# reads:  artifacts/report_participants.rds, artifacts/choice_prediction.csv,
#         artifacts/transitive_trials.csv, artifacts/random_baseline.csv
# writes: output/22_consistency_tiers.csv, output/22_consistency_tiers.md
#
# The five categories of mean choice prediction the reports use (consistency_cuts in main.R,
# classified in step 03), each in trials out of 105: model-free transitivity (step 02) and agreement
# with the model's own ranking (step 01). The last row is the simulated random responder (step 21).

df_report_participants <- readRDS(file.path(artifacts_dir, "report_participants.rds"))
df_model_top  <- read_csv(file.path(artifacts_dir, "choice_prediction.csv"), show_col_types = FALSE) |>
  filter(time == report_session) |>
  select(prolific_id, n_model_top)
df_transitive      <- read_csv(file.path(artifacts_dir, "transitive_trials.csv"), show_col_types = FALSE)
df_random_baseline <- read_csv(file.path(artifacts_dir, "random_baseline.csv"), show_col_types = FALSE)

# Category edges, lowest first; the lower edge belongs to the category above it
cut_points <- 100 * sort(consistency_cuts)
df_rules <- tibble(
  category = rev(consistency_labels),
  rule     = c(sprintf("< %.0f%%", cut_points[1]),
               sprintf("%.0f%% to < %.0f%%", head(cut_points, -1), tail(cut_points, -1)),
               sprintf("≥ %.0f%%", tail(cut_points, 1)))) |>
  slice(rev(seq_len(n())))   # table order: Very high first

df_per_participant <- df_report_participants |>
  select(prolific_id, category = consistency_tier, choice_prediction) |>
  left_join(df_model_top, by = "prolific_id") |>
  left_join(df_transitive, by = "prolific_id")
stopifnot(!anyNA(df_per_participant))

median_range <- function(x) sprintf("%.0f [%.0f–%.0f]", median(x), min(x), max(x))

df_categories <- df_per_participant |>
  group_by(category) |>
  summarise(n_participants    = n(),
            choice_prediction = median_range(100 * choice_prediction),
            transitive_trials = median_range(n_transitive),
            model_top_trials  = median_range(n_model_top), .groups = "drop") |>
  mutate(participants = sprintf("%d (%.1f%%)", n_participants, 100 * n_participants / sum(n_participants)))
stopifnot(sum(df_categories$n_participants) == nrow(df_per_participant))

df_random_row <- tibble(category          = "Random responder (simulated)",
                        rule              = "—",
                        participants      = sprintf("%d simulated responders", nrow(df_random_baseline)),
                        choice_prediction = "33 (chance)",
                        transitive_trials = median_range(df_random_baseline$n_transitive),
                        model_top_trials  = "35 (chance)")

# Column names written for a reader outside the lab; the CSV and the .md carry the same table
column_names <- c(
  category          = "Choice consistency category",
  rule              = "Choice prediction rule",
  participants      = sprintf("Participants, n (%% of %d, session %s)", nrow(df_per_participant), report_session),
  choice_prediction = "Mean empirical choice prediction, % — median [range]",
  transitive_trials = "Transitive trials, of 105 — median [range]",
  model_top_trials  = "Trials where the participant chose the model's top-ranked option, of 105 — median [range]")

df_table <- df_rules |>
  left_join(df_categories, by = "category") |>
  mutate(participants = replace_na(participants, "0 (0.0%)")) |>
  select(all_of(names(column_names))) |>
  bind_rows(df_random_row)
names(df_table) <- column_names

# Excel-readable UTF-8 (with BOM), so the ≥ and – signs survive when the PI opens it
write_excel_csv(df_table, file.path(output_dir, "22_consistency_tiers.csv"))

table_notes <- c(
  "Table. Choice consistency in the CBCU task, by category of mean empirical choice prediction.",
  "",
  sprintf(paste("Each participant completed 105 trials (every pair of the 15 symptoms once); on each trial they chose",
                "symptom A, symptom B, or \"None bothered me\". Rows 1-5 are the %d participants in session %s;",
                "numeric columns give the median and the range (lowest to highest participant) within each category."),
          nrow(df_per_participant), report_session),
  "",
  paste("- **Mean empirical choice prediction:** for each trial, the probability the fitted Bradley-Terry model gave",
        "to the option the participant actually chose, averaged over the 105 trials. Chance is 33% (three options).",
        "It is in-sample: the same choices were used to fit the model. The categories are defined by this value."),
  paste("- **Transitive trials:** model-free. The largest number of the 105 trials that any single ranking of the",
        "16 options (15 symptoms + None) can explain, where a trial fits the ranking when the chosen option is",
        "ranked above the other two offered. 105 = choices fully consistent with one ranking."),
  paste("- **Trials where the participant chose the model's top-ranked option:** trials on which the chosen option",
        "had the highest fitted utility of the three offered, i.e. the model's single best guess was right."),
  sprintf(paste("- **Random responder:** %d simulated responders choosing A, B or None at random (each 1/3) on the",
                "same 105 pairs. Their transitive trials are simulated, and show the floor for that column: even",
                "random choices fit the best ranking on about half the trials. The other two values are chance",
                "(1/3 of trials); the model was not fitted to the simulated choices, and an in-sample fit would score above chance."),
          n_random_responders)
)
table_md <- c(table_notes[1], "", knitr::kable(df_table, format = "pipe"), "", table_notes[-1])
writeLines(table_md, file.path(output_dir, "22_consistency_tiers.md"))
print(df_table, width = Inf)
