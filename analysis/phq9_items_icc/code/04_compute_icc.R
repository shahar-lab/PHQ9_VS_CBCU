#### COMPUTE THE ICCs PER DRAW ####
# reads: artifacts/fit_phq9_items_icc.rds · writes: output/04_icc_draws.csv, output/04_icc_summary.csv
#
# From the squared SDs, per posterior draw:
#   consistency = var(participant:item) / (var(participant:item) + var(residual))
#   agreement   = var(participant:item) / (var(participant:item) + var(occasion:item) + var(residual))
# The item variance is in neither ICC.
# ASSUMED[the draws go to output/, not artifacts/]: analysis/sigma_joint_icc step 15 reads them,
# and another job-folder may read only this folder's output/.

fit <- readRDS(file.path(artifacts_dir, "fit_phq9_items_icc.rds"))

df_icc_draws <- as_draws_df(fit, variable = c("sd_item__Intercept", "sd_participant:item__Intercept",
                                              "sd_occasion:item__Intercept", "sigma")) |>
  as_tibble() |>
  transmute(
    draw                 = .draw,
    var_item             = sd_item__Intercept^2,
    var_participant_item = `sd_participant:item__Intercept`^2,
    var_occasion_item    = `sd_occasion:item__Intercept`^2,
    var_residual         = sigma^2,
    icc_consistency      = var_participant_item / (var_participant_item + var_residual),
    icc_agreement        = var_participant_item / (var_participant_item + var_occasion_item + var_residual)
  )

# Median and 95% CrI of each ICC and each variance component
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
