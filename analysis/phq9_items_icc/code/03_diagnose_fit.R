#### CONVERGENCE DIAGNOSTICS ####
# reads: artifacts/fit_phq9_items_icc.rds · writes: output/03_diagnostic.pdf

fit <- readRDS(file.path(artifacts_dir, "fit_phq9_items_icc.rds"))

# Population-level parameters only: the intercept, the three group SDs and sigma
# (the r_item[...], r_participant:item[...] and r_occasion:item[...] draws are left out)
draws_full      <- as_draws_array(fit)
population_vars <- variables(draws_full)[grepl("^(b_|sd_|sigma$)", variables(draws_full))]
draws_pop       <- subset_draws(draws_full, variable = population_vars)

# posterior:: explicitly: bayesplot and rstan (loaded by brms) mask rhat(), ess_bulk(), ess_tail()
convergence_table <- summarise_draws(draws_pop, median = median, sd = sd,
                                     rhat     = posterior::rhat,
                                     ess_bulk = posterior::ess_bulk,
                                     ess_tail = posterior::ess_tail)
convergence_table[-1] <- round(convergence_table[-1], 3)

n_divergent  <- nuts_params(fit) |> filter(Parameter == "divergent__") |> pull(Value) |> sum()
rhat_all     <- summarise_draws(as_draws_df(fit), rhat = posterior::rhat)
max_rhat_all <- max(rhat_all$rhat, na.rm = TRUE)   # includes every r_ draw

print(convergence_table)
cat("Divergent transitions:", n_divergent, "| max R-hat over all parameters:", round(max_rhat_all, 3), "\n")

pdf(file.path(output_dir, "03_diagnostic.pdf"), width = 10, height = 7)
grid.arrange(tableGrob(convergence_table),
             top = sprintf("Divergent transitions: %d | max R-hat (all parameters): %.3f",
                           n_divergent, max_rhat_all))
print(mcmc_rank_overlay(draws_pop))
print(mcmc_pairs(draws_pop))
dev.off()
