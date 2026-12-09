#### TABLE OF GROUP DIFFERENCES ####
# reads:  artifacts/df_group_draws.rds
# writes: output/03_group_differences.csv
#
# Per parameter and session: the posterior median of each group's mean, and of the difference (Yes - No) with
# its central ci_width interval (equal-tailed, as stat_pointinterval draws it) and pd, the probability of
# direction: the share of draws on the same side of 0 as the median.

df_group_draws <- readRDS(file.path(artifacts_dir, "df_group_draws.rds"))

tail_prob <- (1 - ci_width) / 2

# Interval and pd come first, while `difference` still holds the draws; the medians replace the columns last
df_table <- df_group_draws |>
  group_by(parameter, session) |>
  summarise(ci_lower   = quantile(difference, tail_prob),
            ci_upper   = quantile(difference, 1 - tail_prob),
            pd         = max(mean(difference > 0), mean(difference < 0)) * 100,
            mean_yes   = median(mean_yes),
            mean_no    = median(mean_no),
            difference = median(difference),
            .groups = "drop") |>
  mutate(parameter = factor(parameter, levels = names(parameter_labels))) |>
  arrange(parameter, session) |>
  transmute(Parameter = parameter_labels[as.character(parameter)],
            Session   = session_labels[session],
            mean_yes, mean_no, difference, ci_lower, ci_upper, pd) |>
  mutate(across(c(mean_yes, mean_no, difference, ci_lower, ci_upper), \(x) round(x, 2)),
         pd = round(pd, 1))

names(df_table)[3:8] <- c(paste("Mean,", group_levels[1]), paste("Mean,", group_levels[2]),
                          "Difference (Yes - No), median",
                          paste0("Lower ", ci_width * 100, "%"), paste0("Upper ", ci_width * 100, "%"), "pd (%)")

print(df_table, width = Inf)

write_excel_csv(df_table, file.path(output_dir, "03_group_differences.csv"))
