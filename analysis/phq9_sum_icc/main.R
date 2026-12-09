rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(brms)
library(posterior)
library(bayesplot)
library(ggdist)
library(gridExtra)

# Test-retest ICC of the PHQ-9 sum score, consistency and agreement, with a fixed session
# effect defined as in the CBCU joint model (models/bradley_terry_sigma_joint_icc).
# phq9_sum ~ 1 + session + (1 | participant), gaussian, session coded -0.5 / +0.5
analysis_name <- "phq9_sum_icc"

project_root  <- here::here()
code_dir      <- file.path(project_root, "analysis", analysis_name, "code")
artifacts_dir <- file.path(project_root, "analysis", analysis_name, "artifacts")
output_dir    <- file.path(project_root, "analysis", analysis_name, "output")
data_path     <- file.path(project_root, "data", "processed")

if (!dir.exists(artifacts_dir)) dir.create(artifacts_dir, recursive = TRUE)
if (!dir.exists(output_dir))    dir.create(output_dir, recursive = TRUE)

# Design: session coded -0.5 (time1) / +0.5 (time2), as session_effect_coding in the CBCU model
session_names  <- c("time1", "time2")
n_sessions     <- length(session_names)
session_coding <- c(time1 = -0.5, time2 = 0.5)

# Sampling: 4 x (2000 - 1000) = 4000 draws
n_chains    <- 4
n_iter      <- 2000
n_warmup    <- 1000
adapt_delta <- 0.95
fit_seed    <- 2026

#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_prep_data.R"))            # the 185 CBCU participants, PHQ-9 sum per session
source(file.path(code_dir, "02_fit_model.R"))            # brms fit, artifacts/fit_phq9_sum_icc.rds
source(file.path(code_dir, "03_diagnose_fit.R"))         # output/03_diagnostic.pdf
source(file.path(code_dir, "04_compute_icc.R"))          # output/04_icc_draws.csv, 04_icc_summary.csv
source(file.path(code_dir, "05_plot_icc_posteriors.R"))  # output/05_icc_posteriors.{pdf,png}
