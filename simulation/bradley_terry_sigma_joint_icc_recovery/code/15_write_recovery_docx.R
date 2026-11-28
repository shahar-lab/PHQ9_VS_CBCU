#### WRITE RECOVERY REPORT (WORD) ####
# reads:  artifacts/convergence_table.rds, recovery.rds; output/12_icc_recovery.csv, 13_individual_recovery.csv,
#         13_consistency_measures.csv; output/09-12 figure PNGs
# writes: output/15_recovery_report.docx

convergence_table  <- readRDS(file.path(artifacts_dir, "convergence_table.rds"))
recovery           <- readRDS(file.path(artifacts_dir, "recovery.rds"))
icc_recovery_table <- read_csv(file.path(output_dir, "12_icc_recovery.csv"), show_col_types = FALSE) |> select(-run_label)
individual_table   <- read_csv(file.path(output_dir, "13_individual_recovery.csv"), show_col_types = FALSE)
consistency_table  <- read_csv(file.path(output_dir, "13_consistency_measures.csv"), show_col_types = FALSE)
population_table   <- recovery |>
  filter(parameter %in% c("sigma_location_logscale", "sigma_scale_logscale", "sigma_session_effect_logscale")) |>
  select(run, parameter, true_value, median, lower, upper, covered)

design_text <- sprintf(paste(
  "We simulated %d subjects, each completing %d sessions of %d trials (every pair of the %d items once per",
  "session, in random order and sides). For subject i in session j, sigma = exp(%.2f + %.2f * session_effect_coding[j]",
  "+ %.2f * (sqrt(ICC) * sigma_subject_z[i] + sqrt(1 - ICC) * sigma_error_z[i, j])), with session_effect_coding",
  "= -1/2, +1/2 and all z ~ Normal(0, 1). The 15 item utilities shared one consistency ICC (the profile ICC of",
  "Hypothesis 1) and None (tau) had its own. Three runs crossed the true consistency ICCs: sigma %s; items %s;",
  "tau %s. Item locations were drawn from Normal(0, %.1f) and centred, with the None location fixed at %.2f",
  "(about 27%% None choices, as in the real data); session effects were drawn from Normal(0, %.1f) and centred.",
  "Agreement ICCs were derived from the consistency ICCs and the session effects (McGraw & Wong ICC(A,1));",
  "the item-profile agreement ICC is Hypothesis 1, eq. [2]."),
  n_subjects, n_sessions, n_trials, n_items, sigma_location_logscale, sigma_session_effect_logscale, sigma_scale_logscale,
  paste(sigma_icc_consistency_runs, collapse = ", "), paste(u_sym_icc_consistency_runs, collapse = ", "),
  paste(u_tau_icc_consistency_runs, collapse = ", "), u_sym_location_spread, u_tau_location, u_session_effect_spread)

captions <- c(
  "Population location and scale. (A) Posterior of the location, scale and session effect of log sigma per run (90% interval); the blue dotted line marks the true value. (B) Locations and session effects of the 16 utilities (before multiplying by sigma): true value against posterior median with 95% interval; the dashed line is identity.",
  "ICC posteriors. Consistency (green) and agreement (red) ICC of sigma (log scale), of the 15-item profile (Hypothesis 1; agreement = eq. [2]) and of tau, per run (90% interval). Dotted lines mark the true values.",
  "ICC recovery. True ICC against posterior median with 95% interval, for sigma, the item profile and tau in each of the three runs; the dashed line is identity.",
  "Individual recovery. True value against posterior median per subject per session for sigma, tau and the 15 item utilities; the red line is the OLS fit, the dashed line is identity, and r is Pearson's correlation."
)
figure_files <- c("10_population_location.png", "11_icc_posteriors.png", "12_icc_recovery.png", "13_individual_recovery.png")
figure_sizes <- list(c(6.5, 6.5), c(6.5, 3.8), c(6.5, 3.9), c(6.5, 6.5))   # width, height in inches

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
    body_add_img(file.path(output_dir, figure_files[figure_number]),
                 width = figure_sizes[[figure_number]][1], height = figure_sizes[[figure_number]][2]) |>
    body_add_fpar(fpar(ftext(sprintf("Figure %d. ", figure_number), prop = fp_text(italic = TRUE)),
                       ftext(captions[figure_number])))
}

print(doc, target = file.path(output_dir, "15_recovery_report.docx"))
