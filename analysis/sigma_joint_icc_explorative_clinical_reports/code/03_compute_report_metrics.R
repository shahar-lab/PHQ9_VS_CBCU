#### CLINICAL REPORT METRICS PER PARTICIPANT ####
# reads:  analysis/sigma_joint_icc/artifacts/participant_parameters.csv, item_lookup.csv,
#         artifacts/choice_prediction.csv, artifacts/transitive_trials.csv
# writes: artifacts/report_items.rds, artifacts/report_participants.rds
#
# Everything comes from the posterior medians (researcher's decision, 2026-12-03: medians
# only, no HDIs, because the joint fit did not save per-subject draws).
# Burden on the scale before sigma: B_k = (u_k - tau) / sigma, the same scale as figures 04/07.

df_estimates <- read_csv(fit_estimates_path, show_col_types = FALSE) |>
  filter(time == report_session) |>
  select(prolific_id, time, sigma, all_of(paste0("u_", 1:n_items)), tau)
df_item_lookup <- read_csv(item_lookup_path, show_col_types = FALSE)
df_transitive  <- read_csv(file.path(artifacts_dir, "transitive_trials.csv"), show_col_types = FALSE) |>
  select(prolific_id, n_transitive)
# Per participant: choice prediction, raw None count, trials and transitive trials (for the footer)
df_choice <- read_csv(file.path(artifacts_dir, "choice_prediction.csv"),
                      show_col_types = FALSE) |>
  filter(time == report_session) |>
  select(prolific_id, choice_prediction, n_none, n_trials) |>
  left_join(df_transitive, by = "prolific_id")

# Personal burden per symptom, one row per participant x symptom
df_report_items <- df_estimates |>
  pivot_longer(all_of(paste0("u_", 1:n_items)), names_to = "item_number", values_to = "u") |>
  mutate(item_number = as.integer(str_remove(item_number, "u_")),
         burden      = (u - tau) / sigma,
         active      = burden > burden_threshold) |>
  left_join(df_item_lookup, by = "item_number") |>
  # Population norm: z of the burden against this symptom's mean and SD in the report session
  group_by(item_number) |>
  mutate(burden_z = (burden - mean(burden)) / sd(burden)) |>
  ungroup() |>
  mutate(safety_item = item_number %in% safety_items)
stopifnot(nrow(df_report_items) == nrow(df_estimates) * n_items, !anyNA(df_report_items$item_text))

# Global burden: -tau before sigma, labelled by the researcher's absolute cut points
df_report_participants <- df_report_items |>
  group_by(prolific_id, time) |>
  summarise(n_active     = sum(active),
            minus_tau    = -first(tau) / first(sigma),
            safety_max   = max(burden[safety_item]),
            n_safety_active = sum(active[safety_item]),   # suicidality items above None (tau)
            .groups = "drop") |>
  left_join(df_choice, by = "prolific_id") |>
  mutate(burden_label = as.character(cut(minus_tau, breaks = burden_breaks, labels = burden_labels, right = FALSE)),
         # Five categories; cut() takes the edges lowest first, so the labels are reversed
         consistency_tier = as.character(cut(choice_prediction, breaks = c(-Inf, sort(consistency_cuts), Inf),
                                             labels = rev(consistency_labels), right = FALSE)),
         # Medians only: REVIEW when either suicidality item is above None
         safety_status = if_else(safety_max > burden_threshold, "REVIEW", "CLEAR"))
stopifnot(!anyNA(df_report_participants$choice_prediction), !anyNA(df_report_participants$burden_label),
          !anyNA(df_report_participants$consistency_tier))

saveRDS(df_report_items, file.path(artifacts_dir, "report_items.rds"))
saveRDS(df_report_participants, file.path(artifacts_dir, "report_participants.rds"))
