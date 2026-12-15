rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(cmdstanr)
library(posterior)
library(bayesplot)
library(ggdist)
library(patchwork)
library(gridExtra)   # the diagnostic tables (step 03)

# Joint two-session fit with sigma only inside the softmax (utilities before sigma, u_std).
# Same likelihood and priors as analysis/sigma_joint_icc; step 04 checks it reproduces that fit.
analysis_name <- "sigma_two_sessions_icc"
model_name    <- "bradley_terry_sigma_two_sessions_icc"

project_root  <- here::here()
code_dir      <- file.path(project_root, "analysis", analysis_name, "code")
artifacts_dir <- file.path(project_root, "analysis", analysis_name, "artifacts")
output_dir    <- file.path(project_root, "analysis", analysis_name, "output")
data_path     <- file.path(project_root, "data", "processed")
model_path    <- file.path(project_root, "models", model_name, paste0(model_name, ".stan"))

# The old joint fit, read only: participants, subject numbers, item labels (step 01)
# and its population and individual draws (step 04)
joint_artifacts_dir <- file.path(project_root, "analysis", "sigma_joint_icc", "artifacts")

if (!dir.exists(artifacts_dir)) dir.create(artifacts_dir, recursive = TRUE)
if (!dir.exists(output_dir))    dir.create(output_dir, recursive = TRUE)

# Design: session 1 = time1, session 2 = time2 (session effect = time2 - time1)
session_names <- c("time1", "time2")
n_sessions    <- length(session_names)
n_items       <- 15
n_utilities   <- n_items + 1          # 15 symptoms + None
none_index    <- n_utilities

# Sampling
n_chains   <- 4
n_warmup   <- 2000
n_sampling <- 2000

# Individual draws kept after the fit (thinned evenly from n_chains * n_sampling = 8000)
n_draws_individual <- 1000

#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_prep_data.R"))          # Stan data list, both sessions; subject and item lookups
source(file.path(code_dir, "02_fit_model.R"))          # one joint fit; population draws, individual summaries and draws
source(file.path(code_dir, "03_diagnose_fit.R"))       # output/03_diagnostic.pdf, 03_convergence.csv
source(file.path(code_dir, "04_compare_old_fit.R"))    # output/04_compare_old_fit*.csv, 04_verdict.txt
source(file.path(code_dir, "05_write_parameters.R"))   # artifacts/participant_parameters.csv, with PHQ-9
source(file.path(code_dir, "06_plot_icc_posteriors.R"))     # sigma, items, tau: consistency vs agreement
source(file.path(code_dir, "07_plot_sigma_population.R"))   # location, scale, session effect of log sigma
source(file.path(code_dir, "08_plot_u_population.R"))       # u_location and u_session_effect, 16 panels each
source(file.path(code_dir, "09_plot_raw_vs_u.R"))           # raw choice share vs individual u_std (shrinkage check)
source(file.path(code_dir, "10_plot_population_and_individual_u.R"))  # u_location posterior over the individual u_std
