#### REPORT CONVERGENCE (READ BEFORE ANY RECOVERY FIGURE) ####
# reads:  artifacts/<run>/diagnostics.rds
# writes: artifacts/convergence_table.rds, artifacts/12_convergence.csv
#
# Reported as it came out; no threshold is applied here.

convergence_table <- tibble()

# Prefer fitted runs when overnight/partial; skip runs with no diagnostics yet
convergence_runs <- if (exists("fit_run_names")) fit_run_names else run_names

for (run_name in convergence_runs) {
  diagnostics_path <- file.path(artifacts_dir, run_name, "diagnostics.rds")
  if (!file.exists(diagnostics_path)) {
    message("Skipping convergence for ", run_name, " (no diagnostics yet)")
    next
  }
  diagnostics <- readRDS(diagnostics_path)

  convergence_run <- tibble(
    run                      = run_name,
    divergences              = sum(diagnostics$sampler$num_divergent),
    max_treedepth_hits       = sum(diagnostics$sampler$num_max_treedepth),
    min_ebfmi                = min(diagnostics$sampler$ebfmi),
    max_rhat_population      = max(diagnostics$summary_population$rhat, na.rm = TRUE),
    min_ess_bulk_population  = min(diagnostics$summary_population$ess_bulk, na.rm = TRUE),
    min_ess_tail_population  = min(diagnostics$summary_population$ess_tail, na.rm = TRUE),
    max_rhat_individual      = diagnostics$max_rhat_individual,
    min_ess_bulk_individual  = diagnostics$min_ess_bulk_individual,
    hours                    = diagnostics$time_seconds / 3600
  )
  convergence_table <- bind_rows(convergence_table, convergence_run)
}

print(convergence_table, width = Inf)

saveRDS(convergence_table, file.path(artifacts_dir, "convergence_table.rds"))
write_csv(convergence_table, file.path(artifacts_dir, "12_convergence.csv"))
