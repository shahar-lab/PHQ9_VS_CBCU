#### CLINICAL REPORT: READ-OUTS FOR ONE PARTICIPANT-SESSION ####
# reads: artifacts/participant_parameters.csv, artifacts/item_lookup.csv,
#        artifacts/draws_population.rds, data/processed/cbcu.csv
# writes: artifacts/clinical_report.rds
#
# For report_participant at report_session (set in main.R), one row per symptom:
#   p_over_none    P(symptom chosen over None)                = plogis(u_k - tau)
#   win_rate       mean of plogis(u_k - u_m) over the person's other 14 symptoms (None left out)
#   distance_sd    u_k / sigma minus the population mean of symptom k at that session (before
#                  sigma). The between-person SD before sigma is fixed at 1 (u_scale = 1), so
#                  this distance is in population SDs.
#   sample_median  median u_k over all participants at report_session
#   group          below_none: u_k < tau; high: above None and distance_sd > report_distance_cutoff_sd;
#                  typical: above None and not high
# Everything uses posterior medians (median u, median sigma): no intervals yet.

df_participant_parameters <- read_csv(file.path(artifacts_dir, "participant_parameters.csv"), show_col_types = FALSE) |>
  filter(time == report_session)
df_item_lookup <- read_csv(file.path(artifacts_dir, "item_lookup.csv"), show_col_types = FALSE) |>
  arrange(item_number)
draws_matrix   <- unclass(as_draws_matrix(readRDS(file.path(artifacts_dir, "draws_population.rds"))))
df_trials      <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE) |>
  filter(prolific_id == report_participant, time == report_session)

df_person <- df_participant_parameters |> filter(prolific_id == report_participant)
stopifnot(nrow(df_person) == 1, nrow(df_trials) > 0)
u_person  <- unlist(df_person[paste0("u_", 1:n_items)])

# Population mean before sigma at the report session: u_location + u_session_effect * c_j
session_coding  <- c(-0.5, 0.5)[match(report_session, session_names)]   # as in the .stan file
population_mean <- sapply(1:n_items, \(k) median(draws_matrix[, sprintf("u_location[%d]", k)] +
                                                 session_coding * draws_matrix[, sprintf("u_session_effect[%d]", k)]))

df_sample_median <- df_participant_parameters |>
  pivot_longer(all_of(paste0("u_", 1:n_items)), names_to = "column", values_to = "u") |>
  mutate(k = as.integer(str_remove(column, "u_"))) |>
  group_by(k) |>
  summarise(sample_median = median(u))

df_symptoms <- df_item_lookup |>
  transmute(k        = item_number,
            item_phq9,
            label    = paste0(item_phq9, " · ", str_trunc(item_text, 42)),
            phq_item = as.integer(str_extract(item_phq9, "^\\d"))) |>
  mutate(u           = u_person[k],
         p_over_none = plogis(u - df_person$tau),
         win_rate    = sapply(k, \(kk) mean(plogis(u_person[kk] - u_person[-kk]))),
         distance_sd = u / df_person$sigma - population_mean[k],
         phq_answer  = unlist(df_person[paste0("phq9_", phq_item)]),
         group       = case_when(u < df_person$tau                         ~ "below_none",
                                 distance_sd > report_distance_cutoff_sd ~ "high",
                                 .default                                = "typical")) |>
  left_join(df_sample_median, by = "k") |>
  mutate(label = factor(label, levels = label[order(u)]))   # lowest utility = bottom row

# Choice predictability: mean model probability of the option actually chosen
u_all     <- c(u_person, df_person$tau)
df_trials <- df_trials |>
  mutate(exp_left  = exp(u_all[item_number_left]),
         exp_right = exp(u_all[item_number_right]),
         exp_none  = exp(u_all[none_index]),
         p_chosen  = case_when(choice == "left"  ~ exp_left,
                               choice == "right" ~ exp_right,
                               .default          = exp_none) / (exp_left + exp_right + exp_none))

person <- list(
  session_label    = paste("session", match(report_session, session_names)),
  n_participants   = nrow(df_participant_parameters),
  phq9_sum         = df_person$phq9_sum,
  sigma            = df_person$sigma,
  tau              = df_person$tau,
  sigma_percentile = round(mean(df_participant_parameters$sigma <= df_person$sigma) * 100),
  n_trials         = nrow(df_trials),
  n_none           = sum(df_trials$choice == "skip"),
  n_above_none     = sum(df_symptoms$u > df_person$tau),
  distance_cutoff  = report_distance_cutoff_sd,
  predictability   = mean(df_trials$p_chosen),
  top3             = df_symptoms$item_phq9[order(-df_symptoms$u)][1:3]
)

saveRDS(list(symptoms = df_symptoms, person = person), file.path(artifacts_dir, "clinical_report.rds"))
