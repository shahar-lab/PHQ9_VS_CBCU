#### MEAN CHOICE PREDICTION PER PARTICIPANT PER SESSION ####
# reads:  data/processed/cbcu.csv, analysis/sigma_joint_icc/artifacts/participant_parameters.csv
# writes: artifacts/choice_prediction.csv, artifacts/trial_entropy.csv
#
# For each trial: softmax over the posterior-median utilities u[A] (left), u[B] (right) and
# tau (None) of that participant in that session. Mean choice prediction = the mean
# probability of the option actually chosen (chance = 1/3). In-sample: the same choices
# estimated the utilities. Same definition as cp_all in sigma_joint_icc_explorative_plots.
# 2026-12-08: the same per-trial probabilities give the model's choice entropy for the RT difficulty
# coupling on report page 2 (as in sigma_single_participant_A): H = -sum_j p_j log p_j over A, B, None, in
# nats (0 = certain, log 3 = 1.10 = all three equally likely). ASSUMED[entropy, not 1 - max p]; 1 - max p is
# saved as entropy_alt. Saved for report_session only (the reports use that session).
# 2026-12-08 (researcher): per trial also model_right, the chosen option had the highest utility of the three.
# Its complement is "choice inconsistencies with burden structure" (page 1; "Incorrect", red-orange, in both page-2 plots), and
# p_chosen is the faint line of the page-2 model-prediction plot. Same posterior medians as the report's burden.

df <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE)
df_estimates <- read_csv(fit_estimates_path, show_col_types = FALSE) |>
  select(prolific_id, time, all_of(paste0("u_", 1:n_items)), tau)

# Utilities of the offered items, looked up from the wide table by item number
u_matrix <- as.matrix(df_estimates[, paste0("u_", 1:n_items)])
df_trials <- df |>
  select(prolific_id, time, trial, item_number_left, item_number_right, choice, rt) |>
  left_join(df_estimates |> mutate(row_id = row_number()) |> select(prolific_id, time, row_id, tau),
            by = c("prolific_id", "time"))
stopifnot(!anyNA(df_trials$row_id), all(df_trials$choice %in% c("left", "right", "skip")))

df_trial_probs <- df_trials |>
  mutate(u_A    = u_matrix[cbind(row_id, item_number_left)],
         u_B    = u_matrix[cbind(row_id, item_number_right)],
         u_none = tau,
         u_max  = pmax(u_A, u_B, u_none),
         norm   = exp(u_A - u_max) + exp(u_B - u_max) + exp(u_none - u_max),
         p_A    = exp(u_A - u_max) / norm,
         p_B    = exp(u_B - u_max) / norm,
         p_none = exp(u_none - u_max) / norm,
         u_chosen = case_when(choice == "left" ~ u_A, choice == "right" ~ u_B, .default = u_none),
         p_chosen = exp(u_chosen - u_max) / norm,
         entropy     = -(p_A * log(p_A) + p_B * log(p_B) + p_none * log(p_none)),
         entropy_alt = 1 - pmax(p_A, p_B, p_none))
stopifnot(all(pmin(df_trial_probs$p_A, df_trial_probs$p_B, df_trial_probs$p_none) > 0))   # log(p) is finite

df_choice_prediction <- df_trial_probs |>
  group_by(prolific_id, time) |>
  # n_model_top: trials where the chosen option has the highest utility of the three offered
  summarise(choice_prediction = mean(p_chosen),
            n_model_top       = sum(u_chosen == u_max),
            n_none            = sum(choice == "skip"),   # raw count of "None" choices
            n_trials          = n(), .groups = "drop")

write_csv(df_choice_prediction, file.path(artifacts_dir, "choice_prediction.csv"))
df_trial_probs |>
  filter(time == report_session) |>
  mutate(model_right = u_chosen == u_max) |>   # the chosen option had the highest utility (page-2 plots)
  select(prolific_id, trial, item_number_left, item_number_right, choice, rt,
         p_A, p_B, p_none, p_chosen, model_right, entropy, entropy_alt) |>
  write_csv(file.path(artifacts_dir, "trial_entropy.csv"))
