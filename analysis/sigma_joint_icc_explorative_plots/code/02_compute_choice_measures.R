#### CHOICE AUC AND CHOICE PREDICTION PER PARTICIPANT PER SESSION ####
# reads:  artifacts/trial_probabilities.rds
# writes: artifacts/choice_measures_by_participant_session.csv
#
# Three contrasts, each with an AUC and a mean choice prediction (mean P(what was chosen)):
#   all     - A, B and None: three (probability, chosen) pairs per trial
#   none    - None vs symptom: P(None) against chose None, all trials
#   symptom - A vs B, trials where a symptom was chosen: P(A) / (P(A) + P(B)) against chose A
# AUC is NA when the participant-session has only one outcome (e.g. never chose None).

df_trials <- readRDS(file.path(artifacts_dir, "trial_probabilities.rds"))

# Mann-Whitney AUC, ties = 1/2; no package needed
compute_auc <- function(prediction, outcome) {
  n_pos <- sum(outcome == 1)
  n_neg <- sum(outcome == 0)
  if (n_pos == 0 || n_neg == 0) return(NA_real_)
  ranks <- rank(prediction)
  (sum(ranks[outcome == 1]) - n_pos * (n_pos + 1) / 2) / (n_pos * n_neg)
}

# All three options: one row per offered option
df_all <- df_trials |>
  pivot_longer(c(p_A, p_B, p_none), names_to = "option", values_to = "prediction") |>
  mutate(chosen = as.integer((option == "p_A"    & choice == "left")  |
                             (option == "p_B"    & choice == "right") |
                             (option == "p_none" & choice == "skip"))) |>
  group_by(prolific_id, time) |>
  summarise(auc_all = compute_auc(prediction, chosen),
            cp_all  = mean(prediction[chosen == 1]), .groups = "drop")

# None vs symptom (A or B), all trials
df_none <- df_trials |>
  mutate(chose_none = as.integer(choice == "skip")) |>
  group_by(prolific_id, time) |>
  summarise(auc_none = compute_auc(p_none, chose_none),
            cp_none  = mean(if_else(chose_none == 1, p_none, 1 - p_none)),
            n_none   = sum(chose_none), .groups = "drop")

# A vs B, given that a symptom was chosen
df_symptom <- df_trials |>
  filter(choice != "skip") |>
  mutate(p_A_given_symptom = p_A / (p_A + p_B),
         chose_A           = as.integer(choice == "left")) |>
  group_by(prolific_id, time) |>
  summarise(auc_symptom = compute_auc(p_A_given_symptom, chose_A),
            cp_symptom  = mean(if_else(chose_A == 1, p_A_given_symptom, 1 - p_A_given_symptom)),
            n_symptom   = n(), .groups = "drop")

df_measures <- df_trials |>
  distinct(prolific_id, time, sigma) |>
  left_join(df_all, by = c("prolific_id", "time")) |>
  left_join(df_none, by = c("prolific_id", "time")) |>
  left_join(df_symptom, by = c("prolific_id", "time"))

message("Participant-sessions: ", nrow(df_measures),
        " | AUC undefined (one outcome only): none vs symptom ", sum(is.na(df_measures$auc_none)),
        ", A vs B ", sum(is.na(df_measures$auc_symptom)))

write_csv(df_measures, file.path(artifacts_dir, "choice_measures_by_participant_session.csv"))
