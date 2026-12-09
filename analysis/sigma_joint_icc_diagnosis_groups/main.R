rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(posterior)
library(ggdist)
library(patchwork)

# CBCU parameters by depression diagnosis (Yes vs No), from the joint two-session sigma fit.
# No new fit: analysis/sigma_joint_icc is read only, never written. Its per-participant posterior draws are read
# directly (the same read-only exception as analysis/sigma_joint_icc_explorative_clinical_reports; researcher's
# decision, 2026-12-09). Rerun this job whenever that fit is rerun.
analysis_name <- "sigma_joint_icc_diagnosis_groups"
fit_name      <- "sigma_joint_icc"

project_root  <- here::here()
code_dir      <- file.path(project_root, "analysis", analysis_name, "code")
artifacts_dir <- file.path(project_root, "analysis", analysis_name, "artifacts")
output_dir    <- file.path(project_root, "analysis", analysis_name, "output")
data_path     <- file.path(project_root, "data", "processed")
draws_individual_path <- file.path(project_root, "analysis", fit_name, "artifacts", "draws_individual.rds")
subject_lookup_path   <- file.path(project_root, "analysis", fit_name, "artifacts", "subject_lookup.csv")
fit_estimates_path    <- file.path(project_root, "analysis", fit_name, "artifacts", "participant_parameters.csv")

if (!dir.exists(artifacts_dir)) dir.create(artifacts_dir, recursive = TRUE)
if (!dir.exists(output_dir))    dir.create(output_dir, recursive = TRUE)

# Researcher's specification, 2026-12-09
group_levels     <- c("Yes", "No")  # depression_diagnosis; "Prefer not to say" is left out
sessions         <- c("time1", "time2")  # index j in the .stan, in this order
n_items          <- 15              # symptoms; "None" is utility 16 (tau)
burden_threshold <- 0               # a symptom is noticeable when (u - tau) / sigma is above this (as in the reports)
ci_width         <- 0.90            # credible interval on each group difference

parameter_labels <- c(
  global_burden = "Global burden (−τ/σ)",
  sigma         = "Choice consistency (σ)",
  n_noticeable  = "Noticeable symptoms (of 15)")
session_labels   <- c(time1 = "Session 1", time2 = "Session 2")

#### EXECUTE PIPELINE ####

# 1. Diagnosis group of each participant, matched to the fit's subject index
source(file.path(code_dir, "01_prep_groups.R"))

# 2. Per draw: each participant's parameters, then the mean of each group and their difference
source(file.path(code_dir, "02_compute_group_draws.R"))

# 3. Table: group means, difference, 90% interval, pd
source(file.path(code_dir, "03_summarise_differences.R"))

# 4. Figure: posterior of the difference (Yes - No), parameters x sessions
source(file.path(code_dir, "04_plot_differences.R"))
