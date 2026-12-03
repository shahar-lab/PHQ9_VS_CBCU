#### SELECT THE PARTICIPANTS TO REPORT ####
# reads:  artifacts/report_participants.rds
# writes: artifacts/report_selection_contrasts.csv
#
# Uses report_ids from main.R when it is set. Otherwise picks four contrasting profiles,
# each from the participants not picked yet. When nobody meets a rule, the closest case
# is taken and its role says so.
# ASSUMED[burden order]: "most burden" = most active symptoms, ties broken by higher -tau.

df_report_participants <- readRDS(file.path(artifacts_dir, "report_participants.rds")) |>
  mutate(burden_rank = n_active * 100 + minus_tau)

if (!is.null(report_ids)) {
  df_selection <- df_report_participants |>
    filter(prolific_id %in% report_ids) |>
    mutate(role = "Chosen by the researcher")
  stopifnot(nrow(df_selection) == length(report_ids))
} else {
  pool <- df_report_participants

  # 1. High burden, high consistency (High or Very high, i.e. >= 85%)
  meets <- filter(pool, consistency_tier %in% c("Very high", "High"))
  high  <- if (nrow(meets) > 0) {
    meets |> slice_max(burden_rank, n = 1, with_ties = FALSE) |> mutate(role = "High burden, high consistency")
  } else {
    pool |> slice_max(burden_rank, n = 1, with_ties = FALSE) |> mutate(role = "High burden (no High-consistency case)")
  }
  pool <- filter(pool, prolific_id != high$prolific_id)

  # 2. Burden with low consistency
  # ASSUMED[low = Very low]: the clearest contrast to case 1
  meets    <- filter(pool, consistency_tier == "Very low")
  low_cons <- if (nrow(meets) > 0) {
    meets |> slice_max(burden_rank, n = 1, with_ties = FALSE) |> mutate(role = "Burden with low consistency")
  } else {
    pool |> slice_min(choice_prediction, n = 1, with_ties = FALSE) |> mutate(role = "Lowest consistency (no Low-tier case)")
  }
  pool <- filter(pool, prolific_id != low_cons$prolific_id)

  # 3. Low / mild burden: fewest active symptoms, lowest -tau (= highest tau)
  mild <- pool |> slice_min(burden_rank, n = 1, with_ties = FALSE) |> mutate(role = "Low / mild burden")
  pool <- filter(pool, prolific_id != mild$prolific_id)

  # 4. Elevated safety item: the highest suicidality burden left in the pool
  safety <- pool |> slice_max(safety_max, n = 1, with_ties = FALSE) |>
    mutate(role = if_else(safety_status == "REVIEW", "Elevated safety item",
                          "Closest safety item to None (none above)"))

  df_selection <- bind_rows(high, low_cons, mild, safety)
}

df_selection <- df_selection |>
  select(prolific_id, time, role, n_active, minus_tau, burden_label,
         choice_prediction, consistency_tier, safety_status)
print(df_selection)
write_csv(df_selection, file.path(artifacts_dir, "report_selection_contrasts.csv"))
