#### OVERNIGHT: true-values → fit run_2/run_3 → extract recovery → plots → markdown ####
# Source from a launcher that has already run main.R SETUP + DESIGN + TRUE VALUES + SAMPLER.
# Logs to artifacts/overnight_fit.log

log_path <- file.path(artifacts_dir, "overnight_fit.log")
if (file.exists(log_path)) file.remove(log_path)

log_msg <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%d %H:%M:%S"), " | ", paste0(..., collapse = ""))
  cat(msg, "\n", file = log_path, append = TRUE)
  message(msg)
}

log_msg("START overnight fit/recovery")
log_msg("fit_run_names=", paste(fit_run_names, collapse = ", "),
        " chains=", n_chains, " warmup=", n_warmup, " sampling=", n_sampling)

tryCatch({
  log_msg("Step 09: build true_values tables")
  source(file.path(code_dir, "09_build_true_values_table.R"))

  log_msg("Step 10: fit models")
  source(file.path(code_dir, "10_fit_model.R"))

  log_msg("Step 11: extract recovery")
  source(file.path(code_dir, "11_extract_recovery.R"))

  log_msg("Steps 12-16: convergence + recovery figures")
  source(file.path(code_dir, "12_report_convergence.R"))
  source(file.path(code_dir, "13_plot_population_sigma.R"))
  source(file.path(code_dir, "14_plot_icc_posteriors.R"))
  source(file.path(code_dir, "15_plot_icc_recovery.R"))
  source(file.path(code_dir, "16_plot_population_u_location.R"))
  source(file.path(code_dir, "17_plot_individual_u_recovery.R"))
  source(file.path(code_dir, "18_plot_clinical_recovery.R"))

  log_msg("Refresh run markdown (includes recovery sections)")
  refresh_all_run_markdown()

  log_msg("DONE overnight fit/recovery")
}, error = function(e) {
  log_msg("ERROR: ", conditionMessage(e))
  tryCatch({
    dump_path <- file.path(artifacts_dir, "overnight_fit_error.rds")
    saveRDS(list(message = conditionMessage(e), call = conditionCall(e)), dump_path)
  }, error = function(...) invisible(NULL))
  quit(status = 1)
})
