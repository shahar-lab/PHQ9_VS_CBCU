#### EXTRACT RECOVERY (TRUE VS RECOVERED, EVERY QUANTITY) ####
# reads:  artifacts/<run>/true_values.rds, draws_population.rds, summary_individual.rds
# writes: artifacts/recovery.rds
#
# One row per run x quantity: true value, posterior median, SD, 95% interval, and whether the
# interval covers the true value. "parameter" is the variable name without its index.

recovery <- tibble()

if (!exists("fit_run_names")) fit_run_names <- run_names

for (run_name in fit_run_names) {
  run_dir            <- file.path(artifacts_dir, run_name)
  if (!file.exists(file.path(run_dir, "draws_population.rds"))) {
    message("Skipping recovery for ", run_name, " (no draws yet)")
    next
  }
  true_values        <- readRDS(file.path(run_dir, "true_values.rds"))
  draws_population   <- readRDS(file.path(run_dir, "draws_population.rds"))
  summary_individual <- readRDS(file.path(run_dir, "summary_individual.rds"))

  # ~quantile(...) gives the 2.5% and 97.5% columns
  summary_population <- summarise_draws(draws_population,
                                        median = median,
                                        sd     = sd,
                                        ~quantile(.x, probs = c(0.025, 0.975)))

  recovery_run <- bind_rows(summary_population, select(summary_individual, -rhat, -ess_bulk)) |>
    rename(lower = `2.5%`, upper = `97.5%`) |>
    inner_join(true_values, by = "variable") |>
    mutate(run       = run_name,
           parameter = str_remove(variable, "\\[.*"),
           index     = str_extract(variable, "\\[.*\\]"),
           covered   = true_value >= lower & true_value <= upper) |>
    select(run, level, parameter, index, variable, true_value, median, sd, lower, upper, covered)

  # every true value must have found its posterior
  if (nrow(recovery_run) != nrow(true_values)) {
    missing <- setdiff(true_values$variable, recovery_run$variable)
    stop("Recovery join missed ", length(missing), " quantities, e.g. ",
         paste(head(missing, 5), collapse = ", "))
  }

  recovery <- bind_rows(recovery, recovery_run)
}

saveRDS(recovery, file.path(artifacts_dir, "recovery.rds"))
