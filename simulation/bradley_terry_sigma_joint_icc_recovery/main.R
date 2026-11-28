rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(cmdstanr)
library(posterior)
library(ggplot2)
library(ggdist)
library(patchwork)
library(officer)
library(flextable)

# Directories
project_root  <- here::here()
job_dir       <- file.path(project_root, "simulation", "bradley_terry_sigma_joint_icc_recovery")
code_dir      <- file.path(job_dir, "code")
artifacts_dir <- file.path(job_dir, "artifacts")
output_dir    <- file.path(job_dir, "output")
models_dir    <- file.path(project_root, "models")
dir.create(artifacts_dir, showWarnings = FALSE)
dir.create(output_dir, showWarnings = FALSE)

# Models (equal names: recovery)
generative_model <- "bradley_terry_sigma_joint_icc"
fitted_model     <- "bradley_terry_sigma_joint_icc"

source(file.path(models_dir, generative_model, paste0(generative_model, ".R")))
# generate_subject_session(); compute_clinical_readouts(); compute_clinical_readouts_draws()

# Names and equations: models/bradley_terry_sigma_joint_icc/model_parameters_summary.md


#### DESIGN ####

n_subjects            <- 185                   # the real sample
n_sessions            <- 2
n_items               <- 15                    # real items, not counting None
n_utilities           <- n_items + 1           # items + None
none_index            <- n_utilities           # None is the last utility
n_trials              <- choose(n_items, 2)    # 105 per subject per session: every pair once
session_effect_coding <- c(-0.5, 0.5)          # location = session midpoint; session effect = session 2 - session 1


#### TRUE VALUES ####

# Three runs, crossed so that the three consistency ICCs are not tied to each other
sigma_icc_consistency_runs <- c(0.5, 0.7, 0.9)
u_sym_icc_consistency_runs <- c(0.8, 0.6, 0.4)   # shared by the 15 items (Hypothesis 1)
u_tau_icc_consistency_runs <- c(0.7, 0.9, 0.5)   # None
run_names  <- sprintf("run_%d", seq_along(sigma_icc_consistency_runs))
run_labels <- setNames(sprintf("Run %d: true ICC consistency sigma %.1f, items %.1f, tau %.1f",
                               seq_along(run_names), sigma_icc_consistency_runs,
                               u_sym_icc_consistency_runs, u_tau_icc_consistency_runs), run_names)

# sigma (log scale), matched to the real data (analysis/sigma): median sigma ~5.2 at the session
# midpoint, about 22% higher in session 2 than in session 1
sigma_location_logscale       <- 1.65
sigma_scale_logscale          <- 0.45
sigma_session_effect_logscale <- 0.20

# Utilities (population values describe the utility before it is multiplied by sigma)
u_scale                 <- 1      # fixed for identification, as in the .stan
u_sym_location_spread   <- 0.7    # SD the 15 item locations are drawn from
u_tau_location          <- -0.25  # None location, fixed: ~27% None choices, as in the real data (27.5%)
u_session_effect_spread <- 0.3    # SD the 16 session effects are drawn from


#### SAMPLER ####

# One joint fit (both sessions) per run. Several hours each.
n_chains   <- 4
n_warmup   <- 3000
n_sampling <- 2000


#### EXECUTE PIPELINE ####

# Generating parameters
source(file.path(code_dir, "01_generate_parameters.R"))
source(file.path(code_dir, "02_plot_parameters.R"))

source(file.path(code_dir, "03_generate_data.R"))
source(file.path(code_dir, "04_compute_true_reporting_quantities.R"))
source(file.path(code_dir, "05_compute_true_clinical_readouts.R"))
source(file.path(code_dir, "06_build_true_values_table.R"))
source(file.path(code_dir, "07_fit_model.R"))
source(file.path(code_dir, "08_extract_recovery.R"))
source(file.path(code_dir, "09_report_convergence.R"))          # read first
source(file.path(code_dir, "10_plot_population_location.R"))    # Figure 1
source(file.path(code_dir, "11_plot_icc_posteriors.R"))         # Figure 2
source(file.path(code_dir, "12_plot_icc_recovery.R"))           # Figure 3
source(file.path(code_dir, "13_plot_individual_recovery.R"))    # Figure 4 and the consistency-measure table
source(file.path(code_dir, "14_compile_recovery_pdf.R"))
source(file.path(code_dir, "15_write_recovery_docx.R"))
