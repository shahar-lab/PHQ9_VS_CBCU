rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(posterior)

# Posterior predictive check of the joint two-session sigma model
# (models/bradley_terry_sigma_joint_icc, fitted in analysis/sigma_joint_icc; no refit here).
# Each posterior draw replays every participant's observed 105 trials; the simulated
# symptom choice shares and skip rates are compared with the observed ones.
analysis_name <- "sigma_joint_icc_ppc"
fit_job_name  <- "sigma_joint_icc"

project_root      <- here::here()
code_dir          <- file.path(project_root, "analysis", analysis_name, "code")
artifacts_dir     <- file.path(project_root, "analysis", analysis_name, "artifacts")
output_dir        <- file.path(project_root, "analysis", analysis_name, "output")
data_path         <- file.path(project_root, "data", "processed")

# Read only: the fit job's posterior draws, subject lookup, item lookup and population draws
# (run analysis/sigma_joint_icc/main.R steps 01-02 first if draws_individual.rds is missing)
fit_artifacts_dir <- file.path(project_root, "analysis", fit_job_name, "artifacts")

if (!dir.exists(artifacts_dir)) dir.create(artifacts_dir, recursive = TRUE)
if (!dir.exists(output_dir))    dir.create(output_dir, recursive = TRUE)

# Design, as in the fit (session 1 = time1, session 2 = time2)
session_names <- c("time1", "time2")
n_items       <- 15
n_utilities   <- n_items + 1          # 15 symptoms + None
none_index    <- n_utilities

# Predictive interval: an observed value outside it counts as a miss
# (about 10% misses are expected when the model fits)
interval_width <- 0.90
interval_probs <- c((1 - interval_width) / 2, 1 - (1 - interval_width) / 2)

# Reproducible simulated responses
# ASSUMED[seed value]: any fixed number serves; 2026 chosen
simulation_seed <- 2026

# Session colours, as in analysis/sigma_joint_icc
session_colours <- c(time1 = "#0072B2", time2 = "#E69F00")

#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_prep_trials.R"))           # observed trials in fit order, participant-session index
source(file.path(code_dir, "02_simulate_statistics.R"))   # 1000 simulated datasets -> choice shares and skip rates
source(file.path(code_dir, "03_summarise_ppc.R"))         # median, 90% interval, misses; output/03_ppc_outside_interval.csv
source(file.path(code_dir, "04_plot_item_share_ppc.R"))   # output/04_ppc_item_share.{pdf,png}
source(file.path(code_dir, "05_plot_skip_rate_ppc.R"))    # output/05_ppc_skip_rate.{pdf,png}
