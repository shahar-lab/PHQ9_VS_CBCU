rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(ggplot2)
library(patchwork)
library(knitr)
library(posterior)   # individual draws for the priority report (steps 12-14)

# Single-subject CBCU clinical reports from the joint two-session sigma fit (analysis/sigma_joint_icc).
# That folder is read only, never written: its posterior medians per participant per session
# (participant_parameters.csv) and its item labels (item_lookup.csv) are read directly
# (researcher's decision, 2026-12-02, carried over when the reports moved here, 2026-12-03).
analysis_name <- "sigma_joint_icc_explorative_clinical_reports"
fit_name      <- "sigma_joint_icc"

project_root  <- here::here()
code_dir      <- file.path(project_root, "analysis", analysis_name, "code")
artifacts_dir <- file.path(project_root, "analysis", analysis_name, "artifacts")
output_dir    <- file.path(project_root, "analysis", analysis_name, "output")
data_path     <- file.path(project_root, "data", "processed")
fit_estimates_path <- file.path(project_root, "analysis", fit_name, "artifacts", "participant_parameters.csv")
item_lookup_path   <- file.path(project_root, "analysis", fit_name, "artifacts", "item_lookup.csv")
# Priority report (steps 12-14): per-subject posterior draws (1000, thinned) and the draw index of each
# participant (researcher's decision, 2026-12-08, extending the read-only exception above)
draws_individual_path <- file.path(project_root, "analysis", fit_name, "artifacts", "draws_individual.rds")
subject_lookup_path   <- file.path(project_root, "analysis", fit_name, "artifacts", "subject_lookup.csv")

if (!dir.exists(artifacts_dir)) dir.create(artifacts_dir, recursive = TRUE)
if (!dir.exists(output_dir))    dir.create(output_dir, recursive = TRUE)

n_items <- 15   # 15 symptoms; None is the 16th utility (tau)

# Clinical reports: researcher's specification, 2026-12-03
report_ids       <- NULL      # NULL = pick four contrasting participants; or c("id1", "id2", ...)
report_session   <- "time1"   # reports and the population norm use this session only
burden_threshold <- 0         # symptom active when U - tau (median, before sigma) is above this
safety_items     <- c(14, 15) # 9a better off dead, 9b hurting yourself
z_limit          <- 3         # panel B x axis, in SDs
burden_breaks    <- c(-Inf, -0.5, 0, 0.75, 1.5, Inf) # -tau before sigma, lower edge included
burden_labels    <- c("Minimal", "Mild", "Moderate", "Moderately Severe", "Severe")
report_page_mm   <- c(width = 338.7, height = 190.5) # one 16:9 screen (researcher's request: all in one screen)
show_synthesis   <- FALSE     # text below the panels, switched off for now (researcher's request)
# ASSUMED[short names]: one-line display names for the report panels, in item_number order
# (1-15, as item_lookup.csv); the full PHQ-9 wording stays in the data and the summary table
symptom_short_labels <- c(
  "Little interest or pleasure", "Feeling down or depressed", "Feeling hopeless",
  "Trouble sleeping", "Sleeping too much", "Tired, little energy",
  "Poor appetite", "Overeating", "Feeling like a failure",
  "Let self or family down", "Trouble concentrating", "Moving or speaking slowly",
  "Fidgety or restless", "Better off dead", "Thoughts of hurting yourself")

# Step 04: extra reports between 0 and 15 noticeable symptoms
few_noticeable_range  <- 3:4    # researcher's "only three or four symptoms, but very pronounced"
some_noticeable_range <- 2:14   # ASSUMED: "some symptoms" = neither none nor nearly all
# Themed profiles (researcher's request: somatic, blame/shame, and a third distinct one).
# ASSUMED[cluster membership]: item numbers as in item_lookup.csv
symptom_clusters <- list(
  "Somatic"          = c(4, 5, 6, 7, 8, 12, 13), # sleep x2, fatigue, appetite x2, psychomotor slow / restless
  "Shame / blame"    = c(9, 10),                 # feeling bad about yourself / a failure; let family down
  "Mood & anhedonia" = c(1, 2, 3))               # little interest or pleasure; down or depressed; hopeless

# Choice consistency: five categories of mean choice prediction, used by the reports and the table
# (researcher's decision 2026-12-03); the lower edge belongs to the category above it
consistency_cuts   <- c(very_high = 0.95, high = 0.85, moderate = 0.75, low = 0.65)
consistency_labels <- c("Very high", "High", "Moderate", "Low", "Very low")

# Priority report (steps 12-14), researcher's specification 2026-12-08
priority_ci_width <- 0.90  # credible interval on each symptom's burden (u - tau) / sigma
priority_top_n    <- 3     # P(top 3): share of draws in which the symptom is among the person's 3 highest
# Flags, interval-based: "CBCU higher" when the whole interval is above None and the PHQ-9 answer is at
# most flag_cbcu_higher_phq_max; "PHQ-9 higher" when the whole interval is below None and the answer is
# at least flag_phq_higher_phq_min
flag_cbcu_higher_phq_max <- 0
flag_phq_higher_phq_min  <- 2
phq9_answer_labels <- c("0" = "Not at all", "1" = "Several days", "2" = "More than half the days",
                        "3" = "Nearly every day")

# Random-responder baseline (step 10)
n_random_responders  <- 1000
random_baseline_seed <- 20261203

# Figures: fonts in pt at print size. Report colours follow the dataviz reference palette and
# were checked with its validator (2026-12-03): each panel's pair passes all checks
# (A: above #e2601c / below #257de0; B: burden #6a4ce2 / safety #dc3c3d, the reserved critical red).
pal_report <- c(ink = "#191919", ink_secondary = "#666666", tile = "#ffffff", rule = "#e3e3e3",
                above = "#e2601c", below = "#257de0", burden = "#6a4ce2", absent = "#c4c4c4",
                good = "#0aac23", critical = "#dc3c3d", scale_off = "#efefef")
pt         <- function(x) x / ggplot2::.pt   # text-layer size in pt
theme_pub  <- theme_minimal(base_size = 9, base_family = "Arial") +
  theme(panel.grid.minor = element_blank(),
        axis.text        = element_text(size = 8, colour = "black"),
        axis.title       = element_text(size = 9),
        plot.margin      = margin(1, 2, 1, 2, "mm"))

#### EXECUTE PIPELINE ####

# Each script's two-digit prefix is its position in this list, and every file it
# writes to output/ carries that same prefix.

source(file.path(code_dir, "01_compute_choice_prediction.R"))   # mean P(chosen option), None count per participant-session
source(file.path(code_dir, "02_compute_transitive_trials.R"))   # most trials one ranking explains, model-free
source(file.path(code_dir, "03_compute_report_metrics.R"))      # burden, z, noticeable count, consistency, safety
source(file.path(code_dir, "04_select_report_participants.R"))  # report_ids, or four contrasting profiles
source(file.path(code_dir, "05_select_intermediate_profiles.R")) # plus few-but-pronounced and themed profiles
source(file.path(code_dir, "06_define_report_banner.R"))        # function: header, stat tiles, footer line
source(file.path(code_dir, "07_define_report_panels.R"))        # function: panels A (norms) and B (burden)
source(file.path(code_dir, "08_define_report_synthesis.R"))     # function: synthesis bullets (switched off)
source(file.path(code_dir, "09_render_clinical_reports.R"))     # output/09_clinical_report_<id>.pdf, combined, summary csv
source(file.path(code_dir, "10_simulate_random_baseline.R"))    # transitive trials of simulated random responders
source(file.path(code_dir, "11_write_consistency_tiers_table.R")) # output/11_consistency_tiers.{csv,md}
source(file.path(code_dir, "12_compute_priority_intervals.R"))  # burden median + 90% CI, P(top 3), PHQ-9 answer, flags
source(file.path(code_dir, "13_define_priority_panels.R"))      # function: symptom rows with intervals + table columns
source(file.path(code_dir, "14_render_priority_reports.R"))     # output/14_priority_report_<id>.pdf, combined, 14_priority_items.csv
