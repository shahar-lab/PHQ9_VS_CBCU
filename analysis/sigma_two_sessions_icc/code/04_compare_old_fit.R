#### COMPARE WITH THE OLD JOINT FIT ####
# reads: artifacts/draws_population.rds, artifacts/summary_individual.rds,
#        sigma_joint_icc/artifacts/draws_population.rds, sigma_joint_icc/artifacts/draws_individual.rds
# writes: output/04_compare_old_fit.csv, output/04_compare_old_fit_individual.csv, output/04_verdict.txt
#
# Same likelihood and priors, so the two posteriors should differ by Monte Carlo error only.
#   difference_in_mcse = (median_new - median_old) / sqrt(mcse_median_new^2 + mcse_median_old^2)

draws_new <- readRDS(file.path(artifacts_dir, "draws_population.rds"))
# 2000 iterations x 4 chains x 41 variables
draws_old <- readRDS(file.path(joint_artifacts_dir, "draws_population.rds"))
# 2000 iterations x 4 chains x 41 variables

# Population: median, 90% interval (q5, q95), Monte Carlo SE of the median
df_new <- summarise_draws(draws_new, "median", "quantile2", "mcse_median")
# 41 x 5
df_old <- summarise_draws(draws_old, "median", "quantile2", "mcse_median")
# 41 x 5

df_population <- df_new |>
  inner_join(df_old, by = "variable", suffix = c("_new", "_old")) |>
  mutate(difference         = median_new - median_old,
         difference_in_mcse = difference / sqrt(mcse_median_new^2 + mcse_median_old^2))
# 41 x 11
stopifnot(nrow(df_population) == 41)
write_csv(df_population, file.path(output_dir, "04_compare_old_fit.csv"))

# Individual: this fit's u_std_subject_per_session[i, j, k] medians vs the old fit's
#   u_subject_per_session[i, j, k] / sigma_subject_per_session[i, j], divided per draw, then median
summary_individual <- readRDS(file.path(artifacts_dir, "summary_individual.rds"))
n_subjects         <- nrow(read_csv(file.path(artifacts_dir, "subject_lookup.csv"), show_col_types = FALSE))
median_new         <- setNames(summary_individual$median, summary_individual$variable)
draws_old_matrix   <- as_draws_matrix(readRDS(file.path(joint_artifacts_dir, "draws_individual.rds")))
draws_old_values   <- matrix(as.numeric(draws_old_matrix), nrow = nrow(draws_old_matrix),
                             dimnames = list(NULL, variables(draws_old_matrix)))
# 1000 x 6290 (old fit, thinned draws: 370 sigma + 5920 u)

df_individual <- expand_grid(session = 1:n_sessions, subject = 1:n_subjects, k = 1:n_utilities)
# 5920 x 3 (2 sessions x 185 people x 16 utilities)
df_individual$u_std_new <- NA_real_
df_individual$u_std_old <- NA_real_
for (row in 1:nrow(df_individual)) {
  i <- df_individual$subject[row]
  j <- df_individual$session[row]
  k <- df_individual$k[row]
  u_old     <- draws_old_values[, paste0("u_subject_per_session[", i, ",", j, ",", k, "]")]
  sigma_old <- draws_old_values[, paste0("sigma_subject_per_session[", i, ",", j, "]")]
  df_individual$u_std_old[row] <- median(u_old / sigma_old)
  df_individual$u_std_new[row] <- median_new[[paste0("u_std_subject_per_session[", i, ",", j, ",", k, "]")]]
}

df_correlation <- df_individual |>
  group_by(session) |>
  summarise(n                  = n(),
            r                  = cor(u_std_new, u_std_old),
            max_abs_difference = max(abs(u_std_new - u_std_old)),
            .groups = "drop") |>
  mutate(time = session_names[session])
# 2 x 5 (one row per session)
write_csv(df_correlation, file.path(output_dir, "04_compare_old_fit_individual.csv"))

# One-line verdict: the numbers only (no pass/fail criterion was set; see summary.md)
verdict <- paste0(
  "Population (", nrow(df_population), " quantities): max |difference| = ",
  round(max(abs(df_population$difference_in_mcse)), 2), " MCSE; ",
  "u_std medians vs old u / sigma: r = ",
  paste(df_correlation$time, round(df_correlation$r, 4), collapse = ", "),
  "; max |difference| = ", round(max(df_correlation$max_abs_difference), 3), "."
)
writeLines(verdict, file.path(output_dir, "04_verdict.txt"))

print(df_population |> select(variable, median_new, median_old, difference_in_mcse), n = 41)
print(df_correlation)
message(verdict)
