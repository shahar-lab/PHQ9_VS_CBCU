rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(cmdstanr)
library(posterior)
library(ggplot2)
library(ggdist)
library(patchwork)
library(grid)
library(gridExtra)
library(officer)
library(flextable)

# Directories
project_root   <- here::here()
job_dir        <- file.path(project_root, "simulation", "bradley_terry_sigma_joint_icc_recovery")
code_dir       <- file.path(job_dir, "code")
artifacts_dir  <- file.path(job_dir, "artifacts")
output_dir     <- file.path(job_dir, "output")
output_png_dir <- file.path(output_dir, "PNG")
models_dir     <- file.path(project_root, "models")
dir.create(artifacts_dir, showWarnings = FALSE)
dir.create(output_dir, showWarnings = FALSE)
dir.create(output_png_dir, showWarnings = FALSE)

generative_model <- "bradley_terry_sigma_joint_icc"
fitted_model     <- "bradley_terry_sigma_joint_icc"

source(file.path(models_dir, generative_model, paste0(generative_model, ".R")))
source(file.path(code_dir, "func", "run_report.R"))


#### DESIGN ####

# Sample-size recovery: excellent ICC in every run; N varies.
n_subjects_runs       <- c(200L, 400L, 600L)
n_sessions            <- 2
n_items               <- 15
n_utilities           <- n_items + 1
none_index            <- n_utilities
n_trials              <- choose(n_items, 2)
session_effect_coding <- c(-0.5, 0.5)

# Alias used only when a script forgets the per-run value (overwritten in each loop)
n_subjects <- n_subjects_runs[[1]]


#### TRUE VALUES ####

consistency_icc <- 0.90   # excellent for all runs (sigma, items, tau)
run_names  <- sprintf("run_%d", seq_along(n_subjects_runs))
names(n_subjects_runs) <- run_names
run_labels <- setNames(
  sprintf("Run %d: N = %d, excellent ICC = %.2f (sigma, items, tau)",
          seq_along(run_names), n_subjects_runs, consistency_icc),
  run_names
)
consistency_labels <- sprintf("N=%d", n_subjects_runs)
names(consistency_labels) <- run_names

sigma_icc_consistency_runs <- rep(consistency_icc, length(run_names))
u_sym_icc_consistency_runs <- rep(consistency_icc, length(run_names))
u_tau_icc_consistency_runs <- rep(consistency_icc, length(run_names))

sigma_location_logscale       <- 1.65
sigma_scale_logscale          <- 0.45
sigma_session_effect_logscale <- 0.05

u_scale                 <- 1
u_sym_location_spread   <- 0.7
u_tau_location          <- -0.25
u_session_effect_spread <- 0.05


#### SAMPLER ####

n_chains      <- 4
n_warmup      <- 500
n_sampling    <- 500
fit_run_names <- run_names


#### EXECUTE PIPELINE ####

set.seed(20261129)

source(file.path(code_dir, "01_generate_parameters.R"))
source(file.path(code_dir, "02_plot_parameters.R"))
refresh_all_run_markdown()

source(file.path(code_dir, "04_generate_data.R"))

source(file.path(code_dir, "05_compute_true_reporting_quantities.R"))
source(file.path(code_dir, "06_compute_true_clinical_readouts.R"))
source(file.path(code_dir, "07_plot_clinical_consistency.R"))
source(file.path(code_dir, "08_plot_clinical_utilities.R"))
refresh_all_run_markdown()

source(file.path(code_dir, "09_build_true_values_table.R"))
source(file.path(code_dir, "10_fit_model.R"))
source(file.path(code_dir, "11_extract_recovery.R"))
refresh_all_run_markdown()

source(file.path(code_dir, "12_report_convergence.R"))
source(file.path(code_dir, "13_plot_population_sigma.R"))
source(file.path(code_dir, "14_plot_icc_posteriors.R"))
source(file.path(code_dir, "15_plot_icc_recovery.R"))
source(file.path(code_dir, "16_plot_population_u_location.R"))
source(file.path(code_dir, "17_plot_individual_u_recovery.R"))
source(file.path(code_dir, "18_plot_clinical_recovery.R"))
source(file.path(code_dir, "21_plot_population_recovery.R"))  # free + derived panels
source(file.path(code_dir, "22_plot_individual_subject.R"))  # subject-level scatters
source(file.path(code_dir, "23_plot_auc_vs_sigma.R"))         # choice AUC vs true sigma
source(file.path(code_dir, "19_compile_recovery_pdf.R"))
source(file.path(code_dir, "20_write_recovery_docx.R"))
refresh_all_run_markdown()

compile_run_pdfs()
