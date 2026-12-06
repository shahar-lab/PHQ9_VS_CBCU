rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(brms)
library(cmdstanr)
library(posterior)
library(bayesplot)
library(ggdist)
library(gridExtra)
library(patchwork)

# Acquiescence (ACQ) in the PHQ-9: item-level PHQ-9 answers regressed on the threshold-anchored
# CBCU burden of the same question, per session. Four fits in this one folder (cumulative and
# gaussian, time1 and time2): the researcher's exception to the one-fit-per-folder rule, 2026-12-03.
# Reads the posterior medians of analysis/sigma_joint_icc (read only, never written).
analysis_name <- "sigma_join_icc_explore_acq"
fit_name      <- "sigma_joint_icc"

project_root  <- here::here()
code_dir      <- file.path(project_root, "analysis", analysis_name, "code")
artifacts_dir <- file.path(project_root, "analysis", analysis_name, "artifacts")
output_dir    <- file.path(project_root, "analysis", analysis_name, "output")
fit_artifacts_dir  <- file.path(project_root, "analysis", fit_name, "artifacts")
fit_estimates_path <- file.path(fit_artifacts_dir, "participant_parameters.csv")
item_lookup_path   <- file.path(fit_artifacts_dir, "item_lookup.csv")

if (!dir.exists(artifacts_dir)) dir.create(artifacts_dir, recursive = TRUE)
if (!dir.exists(output_dir))    dir.create(output_dir, recursive = TRUE)

n_items        <- 15        # CBCU symptom items; None is tau
phq9_questions <- 1:9
session_names  <- c("time1", "time2")

# Threshold: a CBCU item counts as endorsed when its burden (u - tau) / sigma is above this
burden_threshold <- 0

# Opposing-extreme pairs for the dual-endorsement flag (PHQ-9 labels from item_lookup.csv)
opposing_pairs <- list(sleep       = c("3a", "3b"),
                       appetite    = c("5a", "5b"),
                       psychomotor = c("8a", "8b"))

# Sampling (researcher's spec, 2026-12-03); priors are the brms defaults (researcher's decision)
n_chains <- 4
n_iter   <- 4000
n_warmup <- 2000
n_cores  <- 4

# The four fits: ord = cumulative("logit") on the ordered 0-3 answer, lin = gaussian on 0-3
fit_specs <- expand_grid(model = c("ord", "lin"), time = session_names) |>
  mutate(fit_name = paste0("fit_", model, "_", time))

# Summary intervals
hdi_width <- 0.90

# Session stability (step 05): bootstrap interval for Pearson r and Spearman rho
stability_interval <- 0.90
n_bootstrap        <- 2000

#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_prepare_data.R"))         # burden, 15->9 max mapping, dual-endorsement flag
source(file.path(code_dir, "02_fit_models.R"))           # 4 brms fits: {cumulative, gaussian} x {time1, time2}
source(file.path(code_dir, "03_check_diagnostics.R"))    # output/03_convergence.csv, 03_diagnostics_<fit>.pdf
source(file.path(code_dir, "04_summarise_posteriors.R")) # output/04_posterior_summary.csv, participant ACQ index
source(file.path(code_dir, "05_compute_acq_stability.R"))# output/05_acq_stability.csv: time1 vs time2 r, rho
source(file.path(code_dir, "06_plot_acq_stability.R"))   # output/06_acq_stability.{pdf,png}
