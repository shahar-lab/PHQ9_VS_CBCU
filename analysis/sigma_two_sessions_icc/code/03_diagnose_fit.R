#### CONVERGENCE DIAGNOSTICS ####
# reads: artifacts/draws_population.rds, artifacts/diagnostics.rds
# writes: output/03_diagnostic.pdf, output/03_convergence.csv
#
# Reported without interpretation, as in sigma_joint_icc step 03. Pages: sampler table;
# R-hat / ESS per population quantity; rank plots (scalars, u_location, u_session_effect); pairs plot.

draws_population <- readRDS(file.path(artifacts_dir, "draws_population.rds"))
diagnostics      <- readRDS(file.path(artifacts_dir, "diagnostics.rds"))

# Sampler, per chain
df_sampler <- tibble(
  chain         = seq_along(diagnostics$sampler$num_divergent),
  divergent     = diagnostics$sampler$num_divergent,
  max_treedepth = diagnostics$sampler$num_max_treedepth,
  ebfmi         = round(diagnostics$sampler$ebfmi, 3)
)
# 4 x 4 (one row per chain)

# Individual quantities, worst case
df_individual <- tibble(
  quantity = c("max R-hat, individual", "min bulk ESS, individual",
               "min tail ESS, individual", "total time (hours)"),
  value    = round(c(diagnostics$max_rhat_individual,
                     diagnostics$min_ess_bulk_individual,
                     diagnostics$min_ess_tail_individual,
                     diagnostics$time_seconds / 3600), 3)
)
# 4 x 2

# Population, every quantity
df_convergence <- summarise_draws(draws_population, "median", "rhat", "ess_bulk", "ess_tail")
# 41 x 5
for (column in c("median", "rhat", "ess_bulk", "ess_tail")) {
  df_convergence[[column]] <- round(df_convergence[[column]], 3)
}
write_csv(df_convergence, file.path(output_dir, "03_convergence.csv"))

scalar_variables <- c(
  "sigma_location_logscale", "sigma_scale_logscale", "sigma_session_effect_logscale",
  "sigma_icc_consistency", "u_sym_icc_consistency", "u_tau_icc_consistency"
)
draws_scalar     <- subset_draws(draws_population, variable = scalar_variables)
draws_u_location <- subset_draws(draws_population, variable = "u_location")
draws_u_session  <- subset_draws(draws_population, variable = "u_session_effect")

# 22 rows per table page
rows_per_page <- 22
table_pages   <- split(seq_len(nrow(df_convergence)),
                       ceiling(seq_len(nrow(df_convergence)) / rows_per_page))

pdf(file.path(output_dir, "03_diagnostic.pdf"), width = 11, height = 8.5)

grid.arrange(
  tableGrob(df_sampler, rows = NULL),
  tableGrob(df_individual, rows = NULL),
  ncol = 2, top = "Sampler diagnostics"
)
for (rows in table_pages) {
  grid.arrange(tableGrob(df_convergence[rows, ], rows = NULL,
                         theme = ttheme_default(base_size = 9)),
               top = "Population quantities: R-hat and ESS")
}
print(mcmc_rank_overlay(draws_scalar) + ggtitle("Rank plots: population scalars"))
print(mcmc_rank_overlay(draws_u_location) + ggtitle("Rank plots: u_location (k = 16 is None)"))
print(mcmc_rank_overlay(draws_u_session) + ggtitle("Rank plots: u_session_effect (k = 16 is None)"))
print(mcmc_pairs(draws_scalar, off_diag_args = list(size = 0.3, alpha = 0.2)))

dev.off()

print(df_sampler)
print(df_individual)
