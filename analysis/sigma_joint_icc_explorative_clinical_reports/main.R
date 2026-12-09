rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(ggplot2)
library(patchwork)
library(knitr)
library(posterior)   # individual draws: HDI on the clinical report (step 07), priority report (steps 23-25)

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
# Per-subject posterior draws (1000, thinned) and the draw index of each participant: read by step 07 (the 90%
# HDI on the clinical report) and by the priority report (steps 23-25) (researcher's decision, 2026-12-08,
# extending the read-only exception above)
draws_individual_path <- file.path(project_root, "analysis", fit_name, "artifacts", "draws_individual.rds")
subject_lookup_path   <- file.path(project_root, "analysis", fit_name, "artifacts", "subject_lookup.csv")
# Read only: separate per-session fits of the study sample (norms and test-retest of the agreements, step 06;
# the same file sigma_single_participant_A reads, 2026-12-08)
separate_fit_path     <- file.path(project_root, "analysis", "sigma", "artifacts", "participant_parameters.csv")

if (!dir.exists(artifacts_dir)) dir.create(artifacts_dir, recursive = TRUE)
if (!dir.exists(output_dir))    dir.create(output_dir, recursive = TRUE)

n_items <- 15   # 15 symptoms; None is the 16th utility (tau)

# Clinical reports: researcher's specification, 2026-12-03
report_ids       <- NULL      # NULL = pick four contrasting participants; or c("id1", "id2", ...)
report_session   <- "time1"   # reports and the population norm use this session only
burden_threshold <- 0         # symptom active when U - tau (median, before sigma) is above this
safety_items     <- c(14, 15) # 9a better off dead, 9b hurting yourself
z_limit          <- 3         # panel B x axis, in SDs
hdi_width        <- 0.90      # interval on each symptom's burden, panels A and B (researcher's request, 2026-12-08)
burden_breaks    <- c(-Inf, -0.5, 0, 0.75, 1.5, Inf) # -tau before sigma, lower edge included
burden_labels    <- c("Minimal", "Mild", "Moderate", "Moderately Severe", "Severe")
report_page_mm   <- c(width = 338.7, height = 190.5) # one 16:9 screen (researcher's request: all in one screen)
show_synthesis   <- FALSE     # synthesis text (step 16), switched off; the five-page layout has no place for it
# ASSUMED[short names]: one-line display names for the report panels, in item_number order
# (1-15, as item_lookup.csv); the full PHQ-9 wording stays in the data and the summary table
symptom_short_labels <- c(
  "Little interest or pleasure", "Feeling down or depressed", "Feeling hopeless",
  "Trouble sleeping", "Sleeping too much", "Tired, little energy",
  "Poor appetite", "Overeating", "Feeling like a failure",
  "Let self or family down", "Trouble concentrating", "Moving or speaking slowly",
  "Fidgety or restless", "Better off dead", "Thoughts of hurting yourself")

# Noticeable suicidal ideation (step 08), researcher's decision 2026-12-08. Yes/No: either suicidality item
# noticeable (the panel rule). Credibility from the posterior probability that at least one of the two items is
# above None: a Yes is high credibility at or above si_prob_high, a No at or below si_prob_low; otherwise low.
# Capped at low when choice consistency is in si_cap_tiers.
si_prob_high <- 0.90
si_prob_low  <- 0.10
si_cap_tiers <- c("Low", "Very low")

# PHQ-9 page (step 17). Severity bands of the sum score, lower edge included (Kroenke, Spitzer & Williams,
# 2001; researcher's decision 2026-12-08). Item 9 counts as reported when its answer is at least
# phq9_item9_present_min (researcher's decision 2026-12-08, for the agreement with the CBCU suicidality tile;
# unused since the item-9 card was removed, 2026-12-08, third round; kept for when it returns).
phq9_severity_breaks   <- c(0, 5, 10, 15, 20, 28)
phq9_severity_labels   <- c("Minimal", "Mild", "Moderate", "Moderately severe", "Severe")
phq9_severity_ref      <- "Kroenke, Spitzer & Williams (2001). The PHQ-9: validity of a brief depression severity measure. J Gen Intern Med, 16(9), 606-613."
phq9_item9_present_min <- 1
# ASSUMED[short wording]: the nine PHQ-9 questions shortened to one line; the CBCU items of each are in
# item_lookup.csv (item_phq9 "2a", "2b" ... share question 2)
phq9_short_questions <- c(
  "Little interest or pleasure in doing things", "Feeling down, depressed, or hopeless",
  "Trouble sleeping, or sleeping too much", "Feeling tired or having little energy",
  "Poor appetite or overeating", "Feeling bad about yourself, a failure, or letting family down",
  "Trouble concentrating", "Moving or speaking slowly, or being fidgety or restless",
  "Thoughts of being better off dead or of hurting yourself")

# Steps 04-05: the reports form a grid of overall burden x consistency, two consistent reports per burden level
# with contrasting symptom profiles (researcher's request, 2026-12-08: "the more physical appetite, sleeping,
# concentration, little energy" against "let family down, feeling down, depressed, feeling like a failure").
# ASSUMED[theme membership]: item numbers as in item_lookup.csv
report_theme_items <- list(
  physical = c(4, 5, 6, 7, 8, 11),   # trouble sleeping, sleeping too much, tired, poor appetite, overeating, concentrating
  self     = c(2, 3, 9, 10))         # feeling down, hopeless, feeling like a failure, let self or family down

# Choice consistency: five categories of mean choice prediction, used by the reports and the table
# (researcher's decision 2026-12-03); the lower edge belongs to the category above it
consistency_cuts   <- c(very_high = 0.95, high = 0.85, moderate = 0.75, low = 0.65)
consistency_labels <- c("Very high", "High", "Moderate", "Low", "Very low")

# Presence and ranking agreement (step 06): shown only above these floors. Researcher's values of
# 2026-12-07 for sigma_single_participant_A, carried over unchanged when the reports were updated to
# the three-page layout (2026-12-08)
presence_min_none    <- 5    # None choices
presence_min_symptom <- 5    # symptom choices
ranking_min_pairs    <- 10   # choices between two noticeable symptoms

# Priority report (steps 23-25), researcher's specification 2026-12-08
priority_ci_width <- 0.90  # credible interval on each symptom's burden (u - tau) / sigma
priority_top_n    <- 3     # P(top 3): share of draws in which the symptom is among the person's 3 highest
# Flags, interval-based: "CBCU higher" when the whole interval is above None and the PHQ-9 answer is at
# most flag_cbcu_higher_phq_max; "PHQ-9 higher" when the whole interval is below None and the answer is
# at least flag_phq_higher_phq_min
flag_cbcu_higher_phq_max <- 0
flag_phq_higher_phq_min  <- 2
phq9_answer_labels <- c("0" = "Not at all", "1" = "Several days", "2" = "More than half the days",
                        "3" = "Nearly every day")

# Random-responder baseline (step 21)
n_random_responders  <- 1000
random_baseline_seed <- 20261203

# Figures: fonts in pt at print size. Report colours follow the dataviz reference palette and
# were checked with its validator (2026-12-03): each panel's pair passes all checks
# (A: above #e2601c / below #257de0; B: burden #6a4ce2 / safety #dc3c3d, the reserved critical red).
pal_report <- c(ink = "#191919", ink_secondary = "#666666", tile = "#ffffff", rule = "#e3e3e3",
                above = "#e2601c", below = "#257de0", burden = "#6a4ce2",
                absent = "#949494",   # 3:1 on white, the WCAG minimum for graphics (design review 2026-12-08; was #c4c4c4)
                miss = "#dd4b26",     # page 2, choice not predicted: more reddish than "above" (researcher 2026-12-08); passes with burden
                good = "#0aac23", critical = "#dc3c3d", scale_off = "#efefef",
                warning = "#fbb315")   # reserved status amber of the dataviz palette, dark text on it (2026-12-08)
pt         <- function(x) x / ggplot2::.pt   # text-layer size in pt
theme_pub  <- theme_minimal(base_size = 9, base_family = "Arial") +
  theme(panel.grid.minor = element_blank(),
        axis.text        = element_text(size = 8, colour = "black"),
        axis.title       = element_text(size = 9),
        plot.margin      = margin(1, 2, 1, 2, "mm"))

#### EXECUTE PIPELINE ####

# Each script's two-digit prefix is its position in this list, and every file it
# writes to output/ carries that same prefix.

source(file.path(code_dir, "01_compute_choice_prediction.R"))   # mean P(chosen option), None count; per trial P(chosen), model right
source(file.path(code_dir, "02_compute_transitive_trials.R"))   # best single ranking, model-free; per-trial fit to it
source(file.path(code_dir, "03_compute_report_metrics.R"))      # burden, z, noticeable count (of 15 and of 9), percentile, choice rates
source(file.path(code_dir, "04_select_report_participants.R"))  # report_ids, or a burden x consistency grid (3 per burden level)
source(file.path(code_dir, "05_select_intermediate_profiles.R")) # plus the inconsistent 9-of-9 case; report_tag file names
source(file.path(code_dir, "06_compute_agreement.R"))           # agreement.rds, output/06_agreement_norms.csv
source(file.path(code_dir, "07_compute_burden_hdi.R"))          # 90% HDI of each symptom's burden and z, output/07_burden_hdi.csv
source(file.path(code_dir, "08_compute_suicidality_credibility.R")) # Yes/No + credibility, output/08_suicidality.csv
source(file.path(code_dir, "09_define_report_elements.R"))      # functions: canvas, header, tile card, scale, type sizes
source(file.path(code_dir, "10_define_report_banner.R"))        # function: page 1, three tiles
source(file.path(code_dir, "11_define_report_panels.R"))        # function: page 1, the two panels with the HDI bands
source(file.path(code_dir, "12_define_report_page2_table.R"))   # function: page 3, percent picked table
source(file.path(code_dir, "13_define_report_page2_rt.R"))      # function: page 2, response time by trial
source(file.path(code_dir, "14_define_report_page2_prediction.R")) # function: page 2, model prediction by trial
source(file.path(code_dir, "15_define_report_supplement.R"))    # function: page 3, choice consistency details
source(file.path(code_dir, "16_define_report_synthesis.R"))     # function: synthesis bullets (switched off)
source(file.path(code_dir, "17_define_report_phq9.R"))          # function: page 4, PHQ-9
source(file.path(code_dir, "18_define_report_explanation_text.R")) # texts of page 5
source(file.path(code_dir, "19_define_report_explanation.R"))   # function: page 5, how to read the CBCU report
source(file.path(code_dir, "20_render_clinical_reports.R"))     # output/20_clinical_report_<id>.pdf (5 pages), combined, summary csv
source(file.path(code_dir, "21_simulate_random_baseline.R"))    # transitive trials of simulated random responders
source(file.path(code_dir, "22_write_consistency_tiers_table.R")) # output/22_consistency_tiers.{csv,md}
source(file.path(code_dir, "23_compute_priority_intervals.R"))  # burden median + 90% CI, P(top 3), PHQ-9 answer, flags
source(file.path(code_dir, "24_define_priority_panels.R"))      # function: symptom rows with intervals + table columns
source(file.path(code_dir, "25_render_priority_reports.R"))     # output/25_priority_report_<id>.pdf, combined, 25_priority_items.csv
