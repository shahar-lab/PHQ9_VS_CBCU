#### TRIAL-LEVEL CHOICE PROBABILITIES ####
# reads:  data/processed/cbcu.csv, analysis/sigma_joint_icc/artifacts/participant_parameters.csv
# writes: artifacts/trial_probabilities.rds
#
# For each trial: softmax over the posterior-median utilities u[A] (left), u[B] (right)
# and tau (None) of that participant in that session. In-sample: the same choices
# estimated the utilities.

df <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE)
df_estimates <- read_csv(fit_estimates_path, show_col_types = FALSE) |>
  select(prolific_id, time, sigma, all_of(paste0("u_", 1:n_items)), tau)

# Utilities of the offered items, looked up from the wide table by item number
u_matrix <- as.matrix(df_estimates[, paste0("u_", 1:n_items)])
df_trials <- df |>
  select(prolific_id, time, block, trial, item_number_left, item_number_right, choice) |>
  left_join(df_estimates |> mutate(row_id = row_number()) |> select(prolific_id, time, row_id, sigma, tau),
            by = c("prolific_id", "time"))
stopifnot(!anyNA(df_trials$row_id), all(df_trials$choice %in% c("left", "right", "skip")))

df_trials <- df_trials |>
  mutate(u_A    = u_matrix[cbind(row_id, item_number_left)],
         u_B    = u_matrix[cbind(row_id, item_number_right)],
         u_none = tau,
         u_max  = pmax(u_A, u_B, u_none),
         norm   = exp(u_A - u_max) + exp(u_B - u_max) + exp(u_none - u_max),
         p_A    = exp(u_A - u_max) / norm,
         p_B    = exp(u_B - u_max) / norm,
         p_none = exp(u_none - u_max) / norm) |>
  select(prolific_id, time, block, trial, sigma, choice, p_A, p_B, p_none)

saveRDS(df_trials, file.path(artifacts_dir, "trial_probabilities.rds"))
