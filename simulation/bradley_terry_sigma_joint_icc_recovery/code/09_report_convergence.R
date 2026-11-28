#### REPORT CONVERGENCE (READ BEFORE ANY RECOVERY FIGURE) ####
# reads:  artifacts/<run>/diagnostics.rds
# writes: artifacts/convergence_table.rds, output/09_convergence.csv
#
# Reported as it came out; no threshold is applied here.

convergence_table <- tibble()

for (run_index in seq_along(run_names)) {
  diagnostics <- readRDS(file.path(artifacts_dir, run_names[run_index], "diagnostics.rds"))

  convergence_run <- tibble(
    run                      = run_names[run_index],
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
write_csv(convergence_table, file.path(output_dir, "09_convergence.csv"))
