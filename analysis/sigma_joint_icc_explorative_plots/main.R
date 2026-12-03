rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(ggplot2)
library(patchwork)
library(brms)
library(cmdstanr)
library(posterior)
library(bayesplot)
library(ggdist)
library(gridExtra)

# Exploratory plots of the joint two-session sigma fit (analysis/sigma_joint_icc).
# That folder is read only, never written: its posterior medians per participant per
# session come from its artifacts/participant_parameters.csv (researcher's decision, 2026-12-02).
analysis_name <- "sigma_joint_icc_explorative_plots"
fit_name      <- "sigma_joint_icc"

project_root  <- here::here()
code_dir      <- file.path(project_root, "analysis", analysis_name, "code")
artifacts_dir <- file.path(project_root, "analysis", analysis_name, "artifacts")
output_dir    <- file.path(project_root, "analysis", analysis_name, "output")
data_path     <- file.path(project_root, "data", "processed")
fit_estimates_path <- file.path(project_root, "analysis", fit_name, "artifacts", "participant_parameters.csv")

if (!dir.exists(artifacts_dir)) dir.create(artifacts_dir, recursive = TRUE)
if (!dir.exists(output_dir))    dir.create(output_dir, recursive = TRUE)

n_items   <- 15   # 15 symptoms; None is the 16th utility (tau)
phq9_max  <- 27   # highest possible PHQ-9 sum (binomial trials)

# Regression (step 05): PHQ-9 sum ~ tau x log sigma; settings approved by the researcher, 2026-12-02
regression_chains <- 4
regression_iter   <- 2000
regression_warmup <- 1000
regression_seed   <- 20261202

# Consistency filter for the bipolar-item figure (steps 10-11), researcher's decision 2026-12-03:
# keep participants with "High" consistency or above (mean choice prediction >= 85%, the cut used by
# sigma_joint_icc_explorative_clinical_reports) at time1, and keep both their sessions
consistency_cutoff  <- 0.85
consistency_session <- "time1"

# Figures: publication size, fonts in pt at print size (shared by every plot step)
pal_session <- c("time1" = "#4477AA", "time2" = "#EE6677")
pt          <- function(x) x / ggplot2::.pt   # text-layer size in pt
theme_pub   <- theme_minimal(base_size = 9, base_family = "Arial") +
  theme(panel.grid.minor = element_blank(),
        axis.text        = element_text(size = 8, colour = "black"),
        axis.title       = element_text(size = 9),
        legend.text      = element_text(size = 8),
        strip.text       = element_text(size = 9),
        plot.tag         = element_text(size = 12, face = "bold"),
        plot.margin      = margin(1, 2, 1, 2, "mm"))

#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_compute_trial_probabilities.R"))     # softmax P(A), P(B), P(None) per trial
source(file.path(code_dir, "02_compute_choice_measures.R"))         # AUC and mean prediction: all, None vs symptom, A vs B
source(file.path(code_dir, "03_plot_choice_measures_vs_sigma.R"))   # output/03_choice_measures_vs_sigma.{pdf,png}
source(file.path(code_dir, "04_plot_utility_by_phq9_response.R"))   # output/04_utility_by_phq9_response.{pdf,png}
source(file.path(code_dir, "05_fit_phq9_regression.R"))             # brms fit: PHQ-9 sum ~ tau x log sigma
source(file.path(code_dir, "06_check_regression_diagnostics.R"))    # output/06_regression_diagnostics.pdf, 06_regression_summary.csv
source(file.path(code_dir, "07_plot_tau_sigma_by_phq9_sum.R"))      # output/07_tau_sigma_by_phq9_sum.{pdf,png}
source(file.path(code_dir, "08_prepare_symptoms_vs_phq9.R"))        # artifacts/08_symptom_count.rds, 08_symptom_items.rds, 08_rt_prediction.rds
source(file.path(code_dir, "09_plot_symptoms_above_tau_vs_phq9.R")) # output/09_symptoms_above_tau_vs_phq9.{pdf,png}
source(file.path(code_dir, "10_prepare_polar_items.R"))              # artifacts/10_polar_items.rds, 10_polar_differences.rds; output/10_polar_patterns.csv
source(file.path(code_dir, "11_plot_polar_items_by_phq9_response.R")) # output/11_polar_items_by_phq9_response.{pdf,png}
