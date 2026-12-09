#### COMPUTE THE ICCs PER DRAW ####
# reads: artifacts/fit_phq9_sum_icc.rds · writes: output/04_icc_draws.csv, output/04_icc_summary.csv
#
# From the posterior draws, as in the CBCU joint model (eq. [2]):
#   consistency = var(participant) / (var(participant) + var(residual))
#   agreement   = var(participant) / (var(participant) + var(residual) + beta^2 / 2)
# beta^2 / 2 is the variance of the two session means about their midpoint, with k - 1 = 1
# in the denominator (fixed occasions), matching square(session_effect) / 2 in the Stan model.
# ASSUMED[the draws go to output/, not artifacts/]: as in analysis/phq9_items_icc, so the
# presentation and other job-folders may read them.

fit <- readRDS(file.path(artifacts_dir, "fit_phq9_sum_icc.rds"))

df_icc_draws <- as_draws_df(fit, variable = c("b_session", "sd_participant__Intercept", "sigma")) |>
  as_tibble() |>
  transmute(
    draw            = .draw,
    session_effect  = b_session,
    var_participant = sd_participant__Intercept^2,
    var_session     = session_effect^2 / 2,
    var_residual    = sigma^2,
    icc_consistency = var_participant / (var_participant + var_residual),
    icc_agreement   = var_participant / (var_participant + var_residual + var_session)
  )

# Median and 95% CrI of each ICC, the session effect and each variance component
df_icc_summary <- df_icc_draws |>
  select(-draw) |>
  pivot_longer(everything(), names_to = "quantity", values_to = "value") |>
  mutate(quantity = fct_inorder(quantity)) |>
  group_by(quantity) |>
  summarise(
    median   = median(value),
    lower_95 = quantile(value, 0.025),
    upper_95 = quantile(value, 0.975),
    .groups  = "drop"
  )
print(df_icc_summary)

write_csv(df_icc_draws, file.path(output_dir, "04_icc_draws.csv"))
write_csv(df_icc_summary, file.path(output_dir, "04_icc_summary.csv"))
