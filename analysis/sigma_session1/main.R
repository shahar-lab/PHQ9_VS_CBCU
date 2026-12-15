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

# Fit of the sigma model to ONE session, so each session's parameters are estimated
# independently. analysis/sigma_session1 and analysis/sigma_session2 are identical
# except for session_name below.
session_name  <- "time1"

analysis_name <- c(time1 = "sigma_session1", time2 = "sigma_session2")[[session_name]]
model_name    <- "bradley_terry_sigma_single_session"

project_root  <- here::here()
code_dir      <- file.path(project_root, "analysis", analysis_name, "code")
artifacts_dir <- file.path(project_root, "analysis", analysis_name, "artifacts")
output_dir    <- file.path(project_root, "analysis", analysis_name, "output")
data_path     <- file.path(project_root, "data", "processed")
model_path    <- file.path(project_root, "models", model_name, paste0(model_name, ".stan"))

# The joint fit, read only: participants, subject numbers and item labels (step 01, so the
# ids match across the fits) and its population draws (step 05, the checks)
joint_artifacts_dir <- file.path(project_root, "analysis", "sigma_joint_icc", "artifacts")

# Both one-session fits, read for the side-by-side utility figure (step 07)
session_artifacts_dirs <- c(time1 = file.path(project_root, "analysis", "sigma_session1", "artifacts"),
                            time2 = file.path(project_root, "analysis", "sigma_session2", "artifacts"))

if (!dir.exists(artifacts_dir)) dir.create(artifacts_dir, recursive = TRUE)
if (!dir.exists(output_dir))    dir.create(output_dir, recursive = TRUE)

# Design
n_items     <- 15
n_utilities <- n_items + 1           # 15 symptoms + None

# Sampling
n_chains   <- 4
n_warmup   <- 2000
n_sampling <- 2000

# Individual draws kept after the fit (thinned evenly from n_chains * n_sampling = 8000)
n_draws_individual <- 1000

#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_prep_data.R"))          # Stan data list for session_name, subject and item lookups
source(file.path(code_dir, "02_fit_model.R"))          # one fit; population draws, individual summaries and draws
source(file.path(code_dir, "03_diagnose_fit.R"))       # output/03_diagnostic.pdf, 03_convergence.csv
source(file.path(code_dir, "04_write_parameters.R"))   # artifacts/participant_parameters.csv
source(file.path(code_dir, "05_check_against_joint.R")) # output/05_*: population vs joint, all-None participants
source(file.path(code_dir, "06_plot_sigma_population.R")) # location and scale of log sigma
source(file.path(code_dir, "07_plot_population_and_individual_u.R")) # u_location posterior over the individual u_std
