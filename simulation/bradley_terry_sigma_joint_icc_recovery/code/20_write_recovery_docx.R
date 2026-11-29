#### WRITE RECOVERY REPORT (WORD) ####
# reads:  artifacts/convergence_table.rds, recovery.rds; artifacts/15_icc_recovery.csv,
#         16_individual_recovery.csv, 16_consistency_measures.csv; output/PNG/ figure PNGs
# writes: artifacts/18_recovery_report.docx

convergence_table  <- readRDS(file.path(artifacts_dir, "convergence_table.rds"))
recovery           <- readRDS(file.path(artifacts_dir, "recovery.rds"))
icc_recovery_table <- read_csv(file.path(artifacts_dir, "15_icc_recovery.csv"), show_col_types = FALSE) |> select(-run_label)
individual_table   <- read_csv(file.path(artifacts_dir, "16_individual_recovery.csv"), show_col_types = FALSE)
consistency_table  <- read_csv(file.path(artifacts_dir, "16_consistency_measures.csv"), show_col_types = FALSE)
population_table   <- recovery |>
  filter(parameter %in% c("sigma_location_logscale", "sigma_scale_logscale", "sigma_session_effect_logscale")) |>
  select(run, parameter, true_value, median, lower, upper, covered)

design_text <- sprintf(paste(
  "We ran three recovery simulations with excellent consistency ICC = %.2f for sigma, the 15-item profile and tau.",
  "Sample size varied across runs: N = %s. Each subject completed %d sessions of %d trials (every pair of the %d items",
  "once per session). For subject i in session j, sigma = exp(%.2f + %.2f * session_effect_coding[j]",
  "+ %.2f * (sqrt(ICC) * sigma_subject_z[i] + sqrt(1 - ICC) * sigma_error_z[i, j])), with session_effect_coding",
  "= -1/2, +1/2 and all z ~ Normal(0, 1). Item locations were drawn from Normal(0, %.1f) and centred, with the None",
  "location fixed at %.2f; session effects were drawn from Normal(0, %.1f) and centred. Agreement ICCs were derived",
  "(McGraw & Wong ICC(A,1)); the item-profile agreement ICC is Hypothesis 1, eq. [2]."),
  consistency_icc, paste(n_subjects_runs, collapse = ", "), n_sessions, n_trials, n_items,
  sigma_location_logscale, sigma_session_effect_logscale, sigma_scale_logscale,
  u_sym_location_spread, u_tau_location, u_session_effect_spread)

# Per-run figures for the first fitted run (representative); full set is in output/PNG/
fig_run <- if (exists("fit_run_names")) fit_run_names[[1]] else run_names[[1]]
captions <- c(
  "Population sigma: posterior of location, scale and session effect (90% interval); blue dotted line = true value.",
  "ICC posteriors: consistency (green) and agreement (red) for sigma, item profile and tau; dotted lines = true values.",
  "ICC recovery: true ICC against posterior median with 95% interval; dashed line = identity.",
  "Population u_location: true against posterior median (95% CI), one panel per utility.",
  "Individual utility recovery: true against posterior median per subject × session, one panel per utility.",
  "Clinical recovery: true against posterior median for clinical read-outs."
)
figure_files <- c(
  paste0("13_population_sigma_", fig_run, ".png"),
  paste0("14_icc_posteriors_", fig_run, ".png"),
  paste0("15_icc_recovery_", fig_run, ".png"),
  paste0("16_population_u_location_", fig_run, ".png"),
  paste0("17_individual_u_recovery_", fig_run, ".png"),
  paste0("18_clinical_recovery_", fig_run, ".png")
)
figure_sizes <- list(c(6.5, 2.4), c(6.5, 2.6), c(6.5, 3.5), c(6.5, 6.5), c(6.5, 6.5), c(6.5, 6.5))

# Every table is shown with numbers rounded to 3 decimals
doc <- read_docx() |>
  body_add_par("Parameter recovery: joint two-session sigma model with ICC parameters", style = "heading 1") |>
  body_add_par("Design", style = "heading 2") |>
  body_add_par(design_text) |>
  body_add_par(sprintf("Fitted with Stan (cmdstanr), %d chains, %d warmup and %d sampling iterations each.",
                       n_chains, n_warmup, n_sampling)) |>
  body_add_par("Convergence", style = "heading 2") |>
  body_add_flextable(autofit(flextable(mutate(convergence_table, across(where(is.double), ~ round(.x, 3)))))) |>
  body_add_par("ICCs: true value, posterior median, 95% interval", style = "heading 2") |>
  body_add_flextable(autofit(flextable(mutate(icc_recovery_table, across(where(is.double), ~ round(.x, 3)))))) |>
  body_add_par("Population level: log sigma", style = "heading 2") |>
  body_add_flextable(autofit(flextable(mutate(population_table, across(where(is.double), ~ round(.x, 3)))))) |>
  body_add_par("Individual level", style = "heading 2") |>
  body_add_flextable(autofit(flextable(mutate(individual_table, across(where(is.double), ~ round(.x, 3)))))) |>
  body_add_par("Consistency measures: Pearson r with the true sigma (subject per session)", style = "heading 2") |>
  body_add_flextable(autofit(flextable(mutate(consistency_table, across(where(is.double), ~ round(.x, 3))))))

for (figure_number in seq_along(figure_files)) {
  doc <- doc |>
    body_add_img(file.path(output_png_dir, figure_files[figure_number]),
                 width = figure_sizes[[figure_number]][1], height = figure_sizes[[figure_number]][2]) |>
    body_add_fpar(fpar(ftext(sprintf("Figure %d. ", figure_number), prop = fp_text(italic = TRUE)),
                       ftext(captions[figure_number])))
}

print(doc, target = file.path(artifacts_dir, "18_recovery_report.docx"))
