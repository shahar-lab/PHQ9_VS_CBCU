#### CHECK CONVERGENCE OF THE PHQ-9 REGRESSION ####
# reads:  artifacts/fit_phq9_regression.rds
# writes: output/06_regression_diagnostics.pdf, output/06_regression_summary.csv
#
# Population-level parameters only (participant intercepts r_ dropped). Numbers are
# printed, not judged: reading them is the researcher's call.

fit        <- readRDS(file.path(artifacts_dir, "fit_phq9_regression.rds"))
draws_full <- as_draws_array(fit)

population_vars <- variables(draws_full)[grepl("^(b_|sd_)", variables(draws_full))]
draws           <- subset_draws(draws_full, variable = population_vars)

summary_table <- summarise_draws(draws, median, ~quantile(.x, probs = c(0.025, 0.975)),
                                 ess_bulk, ess_tail, rhat)
summary_table[-1] <- round(summary_table[-1], 3)

sampler <- nuts_params(fit)
n_divergent  <- sum(subset(sampler, Parameter == "divergent__")$Value)
n_max_treedepth <- sum(subset(sampler, Parameter == "treedepth__")$Value >= 10)
sampler_text <- sprintf("Divergent transitions: %d | max treedepth hits: %d",
                        n_divergent, n_max_treedepth)
print(summary_table)
message(sampler_text)

trank_plot <- mcmc_rank_overlay(draws)
pairs_plot <- mcmc_pairs(draws)

pdf(file.path(output_dir, "06_regression_diagnostics.pdf"), width = 8, height = 6)
grid.arrange(tableGrob(summary_table), top = sampler_text)
print(trank_plot)
print(pairs_plot)
dev.off()

write_csv(summary_table, file.path(output_dir, "06_regression_summary.csv"))
