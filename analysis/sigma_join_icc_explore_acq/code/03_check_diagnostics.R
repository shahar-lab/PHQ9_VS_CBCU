#### CHECK CONVERGENCE OF THE FOUR FITS ####
# reads:  artifacts/fit_{ord,lin}_{time1,time2}.rds
# writes: output/03_convergence.csv, output/03_diagnostics_<fit_name>.pdf (one per fit)
#
# Population-level parameters only (b_, sd_, cor_, sigma); per-participant r_ draws are dropped.
# Each PDF: summary table, rank (trank) plot, pairs plot. The CSV adds divergences and the
# R-hat < 1.01 check from the researcher's spec; reading them is the researcher's call.

rhat_criterion <- 1.01   # from the researcher's spec ("check R-hat < 1.01")

check_one_fit <- function(name) {
  fit        <- readRDS(file.path(artifacts_dir, paste0(name, ".rds")))
  draws_full <- as_draws_array(fit)

  all_vars        <- variables(draws_full)
  population_vars <- all_vars[!grepl("^(r_|lp__|lprior|z_|L_|disc)", all_vars)]
  draws           <- subset_draws(draws_full, variable = population_vars)

  summary_table <- summarise_draws(draws, median, ess_bulk, ess_tail, rhat)
  n_divergent   <- sum(subset(nuts_params(fit), Parameter == "divergent__")$Value)

  pdf(file.path(output_dir, paste0("03_diagnostics_", name, ".pdf")), width = 10, height = 7)
  grid.arrange(tableGrob(mutate(summary_table, across(where(is.numeric), \(x) round(x, 3)))),
               top = paste0(name, " | divergent transitions: ", n_divergent))
  print(mcmc_rank_overlay(draws) + ggtitle(name))
  print(mcmc_trace(draws) + ggtitle(name))
  print(mcmc_pairs(draws, off_diag_args = list(size = 0.3, alpha = 0.2)))
  dev.off()

  summary_table |>
    mutate(fit_name          = name,
           n_divergent       = n_divergent,
           rhat_below_1.01   = rhat < rhat_criterion,
           .before = 1)
}

df_convergence <- map_dfr(fit_specs$fit_name, check_one_fit)
write_csv(df_convergence, file.path(output_dir, "03_convergence.csv"))

# Console overview: worst R-hat and lowest ESS per fit
df_convergence |>
  group_by(fit_name) |>
  summarise(max_rhat     = max(rhat),
            min_ess_bulk = min(ess_bulk),
            min_ess_tail = min(ess_tail),
            n_divergent  = first(n_divergent)) |>
  print()
