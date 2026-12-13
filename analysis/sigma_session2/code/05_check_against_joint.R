#### CHECKS AGAINST THE JOINT FIT ####
# reads: artifacts/draws_population.rds, artifacts/summary_individual.rds, artifacts/subject_lookup.csv,
#        data/processed/cbcu.csv, sigma_joint_icc/artifacts/draws_population.rds
# writes: output/05_population_vs_joint.csv, output/05_distance_from_location.csv
#
# ASSUMED[step added]: makes the two checks in summary.md reproducible.

draws_this  <- as_draws_matrix(readRDS(file.path(artifacts_dir, "draws_population.rds")))
# 8000 x 18
draws_joint <- as_draws_matrix(readRDS(file.path(joint_artifacts_dir, "draws_population.rds")))
# 8000 x 41
summary_individual <- readRDS(file.path(artifacts_dir, "summary_individual.rds"))
df_subject_lookup  <- read_csv(file.path(artifacts_dir, "subject_lookup.csv"), show_col_types = FALSE)
n_subjects         <- nrow(df_subject_lookup)

# Population medians: this fit; joint fit at the session midpoint; joint fit at this session
#   joint at session j: u_location[k] + u_session_effect[k] * session_effect_coding[j], per draw
#   (and the same for sigma_location_logscale + sigma_session_effect_logscale)
session_effect_coding <- c(-0.5, 0.5)                                       # as in the joint model
j                     <- match(session_name, c("time1", "time2"))           # this session
locations <- c("sigma_location_logscale", paste0("u_location[", 1:n_utilities, "]"))
effects   <- c("sigma_session_effect_logscale", paste0("u_session_effect[", 1:n_utilities, "]"))

df_population <- tibble(variable = locations, this_fit = NA_real_,
                        joint_midpoint = NA_real_, joint_this_session = NA_real_)
for (q in seq_along(locations)) {
  df_population$this_fit[q]           <- median(draws_this[, locations[q]])
  df_population$joint_midpoint[q]     <- median(draws_joint[, locations[q]])
  df_population$joint_this_session[q] <- median(draws_joint[, locations[q]]
                                                + draws_joint[, effects[q]] * session_effect_coding[j])
}
# 17 x 4 (sigma_location_logscale + 16 u_location)
write_csv(df_population, file.path(output_dir, "05_population_vs_joint.csv"))

# None count per participant in this session (all_none = None on every trial)
df_distance <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE) |>
  filter(time == session_name) |>
  group_by(prolific_id) |>
  summarise(n_trials = n(), n_none = sum(choice == "skip"), .groups = "drop")
# 185 x 3
df_distance <- df_subject_lookup |> left_join(df_distance, by = "prolific_id")
# 185 x 4 (subject order of the lookup)

# Each participant's u_std medians against this fit's u_location medians
median_by_variable <- setNames(summary_individual$median, summary_individual$variable)
u_location_median  <- df_population$this_fit[-1]                           # 16 values, None last
df_distance$sigma              <- NA_real_
df_distance$u_std_sym_distance <- NA_real_   # mean |u_std_subject[i, k] - u_location[k]| over k = 1..15
df_distance$tau_std            <- NA_real_
for (i in 1:n_subjects) {
  u_std_i <- rep(NA_real_, n_utilities)
  for (k in 1:n_utilities) {
    u_std_i[k] <- median_by_variable[[paste0("u_std_subject[", i, ",", k, "]")]]
  }
  df_distance$sigma[i]              <- median_by_variable[[paste0("sigma_subject[", i, "]")]]
  df_distance$u_std_sym_distance[i] <- mean(abs(u_std_i[1:n_items] - u_location_median[1:n_items]))
  df_distance$tau_std[i]            <- u_std_i[n_utilities]
}
df_distance <- df_distance |>
  mutate(all_none = n_none == n_trials, u_tau_location = u_location_median[n_utilities])
# 185 x 9

write_csv(df_distance, file.path(output_dir, "05_distance_from_location.csv"))

print(df_population)
print(df_distance |> filter(all_none))
message("Median u_std_sym_distance, everyone else: ",
        round(median(df_distance$u_std_sym_distance[!df_distance$all_none]), 3))
