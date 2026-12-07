rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(ggplot2)
library(patchwork)

# Tau (the None utility) against the PHQ-9 sum score, from the joint two-session sigma fit.
# analysis/sigma_joint_icc is read only, never written: its posterior medians per participant
# per session come from its artifacts/participant_parameters.csv (researcher's decision, 2026-12-07).
analysis_name <- "tau_vs_phq9_sum"
fit_name      <- "sigma_joint_icc"

project_root       <- here::here()
code_dir           <- file.path(project_root, "analysis", analysis_name, "code")
artifacts_dir      <- file.path(project_root, "analysis", analysis_name, "artifacts")
output_dir         <- file.path(project_root, "analysis", analysis_name, "output")
fit_estimates_path <- file.path(project_root, "analysis", fit_name, "artifacts", "participant_parameters.csv")

if (!dir.exists(artifacts_dir)) dir.create(artifacts_dir, recursive = TRUE)
if (!dir.exists(output_dir))    dir.create(output_dir, recursive = TRUE)

phq9_max <- 27   # highest possible PHQ-9 sum; the x axis spans 0 to phq9_max

# Figures: publication size, fonts in pt at print size (as in sigma_joint_icc_explorative_plots)
pal_session <- c("time1" = "#4477AA", "time2" = "#EE6677")
pt          <- function(x) x / ggplot2::.pt   # text-layer size in pt
theme_pub   <- theme_minimal(base_size = 9, base_family = "Arial") +
  theme(panel.grid.minor = element_blank(),
        axis.text        = element_text(size = 8, colour = "black"),
        axis.title       = element_text(size = 9),
        legend.text      = element_text(size = 8),
        plot.tag         = element_text(size = 12, face = "bold"),
        plot.margin      = margin(1, 2, 1, 2, "mm"))

#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_prep_tau_phq9.R"))           # artifacts/df_tau_phq9.rds
source(file.path(code_dir, "02_plot_tau_vs_phq9_sum.R"))    # output/02_tau_vs_phq9_sum.{pdf,png}
