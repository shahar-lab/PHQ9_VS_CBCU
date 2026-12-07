rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(brms)
library(bayesplot)
library(posterior)
library(ggdist)
library(gridExtra)

# Item-profile ICC of the PHQ-9 across the two sessions, for comparison with the CBCU
# symptom-profile ICC of the joint model (analysis/sigma_joint_icc, step 15).
# rating ~ 1 + (1 | item) + (1 | participant:item) + (1 | occasion:item), gaussian
analysis_name <- "phq9_items_icc"

project_root  <- here::here()
code_dir      <- file.path(project_root, "analysis", analysis_name, "code")
artifacts_dir <- file.path(project_root, "analysis", analysis_name, "artifacts")
output_dir    <- file.path(project_root, "analysis", analysis_name, "output")
data_path     <- file.path(project_root, "data", "processed")

if (!dir.exists(artifacts_dir)) dir.create(artifacts_dir, recursive = TRUE)
if (!dir.exists(output_dir))    dir.create(output_dir, recursive = TRUE)

# Design
session_names <- c("time1", "time2")
n_sessions    <- length(session_names)

# Sampling (same as the earlier PHQ-9 ICC fit in analysis/beta_tau_halfnormal_stz):
# 4 x (3000 - 1000) = 8000 draws, the same count as the joint CBCU fit
n_chains    <- 4
n_iter      <- 3000
n_warmup    <- 1000
adapt_delta <- 0.95
fit_seed    <- 2026

#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_prep_data.R"))            # the 185 CBCU participants, PHQ-9 centred per participant x session
source(file.path(code_dir, "02_fit_model.R"))            # brms fit, artifacts/fit_phq9_items_icc.rds
source(file.path(code_dir, "03_diagnose_fit.R"))         # output/03_diagnostic.pdf
source(file.path(code_dir, "04_compute_icc.R"))          # output/04_icc_draws.csv, 04_icc_summary.csv
source(file.path(code_dir, "05_plot_icc_posteriors.R"))  # output/05_icc_posteriors.{pdf,png}
