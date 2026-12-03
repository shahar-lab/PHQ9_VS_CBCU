#### MEAN CHOICE PREDICTION PER PARTICIPANT PER SESSION ####
# reads:  data/processed/cbcu.csv, analysis/sigma_joint_icc/artifacts/participant_parameters.csv
# writes: artifacts/choice_prediction.csv
#
# For each trial: softmax over the posterior-median utilities u[A] (left), u[B] (right) and
# tau (None) of that participant in that session. Mean choice prediction = the mean
# probability of the option actually chosen (chance = 1/3). In-sample: the same choices
# estimated the utilities. Same definition as cp_all in sigma_joint_icc_explorative_plots.

df <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE)
df_estimates <- read_csv(fit_estimates_path, show_col_types = FALSE) |>
  select(prolific_id, time, all_of(paste0("u_", 1:n_items)), tau)

# Utilities of the offered items, looked up from the wide table by item number
u_matrix <- as.matrix(df_estimates[, paste0("u_", 1:n_items)])
df_trials <- df |>
  select(prolific_id, time, item_number_left, item_number_right, choice) |>
  left_join(df_estimates |> mutate(row_id = row_number()) |> select(prolific_id, time, row_id, tau),
            by = c("prolific_id", "time"))
stopifnot(!anyNA(df_trials$row_id), all(df_trials$choice %in% c("left", "right", "skip")))

df_choice_prediction <- df_trials |>
  mutate(u_A    = u_matrix[cbind(row_id, item_number_left)],
         u_B    = u_matrix[cbind(row_id, item_number_right)],
         u_none = tau,
         u_max  = pmax(u_A, u_B, u_none),
         norm   = exp(u_A - u_max) + exp(u_B - u_max) + exp(u_none - u_max),
         u_chosen = case_when(choice == "left" ~ u_A, choice == "right" ~ u_B, .default = u_none),
         p_chosen = exp(u_chosen - u_max) / norm) |>
  group_by(prolific_id, time) |>
  # n_model_top: trials where the chosen option has the highest utility of the three offered
  summarise(choice_prediction = mean(p_chosen),
            n_model_top       = sum(u_chosen == u_max),
            n_none            = sum(choice == "skip"),   # raw count of "None" choices
            n_trials          = n(), .groups = "drop")

write_csv(df_choice_prediction, file.path(artifacts_dir, "choice_prediction.csv"))
