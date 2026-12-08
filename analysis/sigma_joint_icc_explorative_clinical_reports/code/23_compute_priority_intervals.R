#### PRIORITY REPORT: BURDEN INTERVALS, P(TOP 3), PHQ-9 ANSWER AND FLAGS ####
# reads:  analysis/sigma_joint_icc/artifacts/draws_individual.rds, subject_lookup.csv, item_lookup.csv,
#         participant_parameters.csv; artifacts/report_selection.csv
# writes: artifacts/priority_items.rds (participant x symptom)
#
# Per draw: burden_k = (u_k - tau) / sigma, before sigma, as in the step 20 reports. Here it is
# summarised over the 1000 draws (median and interval), not taken as a ratio of medians.

df_selection      <- read_csv(file.path(artifacts_dir, "report_selection.csv"), show_col_types = FALSE)
df_subject_lookup <- read_csv(subject_lookup_path, show_col_types = FALSE)
df_item_lookup    <- read_csv(item_lookup_path, show_col_types = FALSE)
draws             <- unclass(as_draws_matrix(readRDS(draws_individual_path)))  # plain matrix, draws x variables
session_index     <- match(report_session, c("time1", "time2"))         # j in the .stan
ci_probs          <- c((1 - priority_ci_width) / 2, 1 - (1 - priority_ci_width) / 2)

# PHQ-9 answer to each item's parent question (split items 2a/2b ... share it)
df_phq9 <- read_csv(fit_estimates_path, show_col_types = FALSE) |>
  filter(time == report_session, prolific_id %in% df_selection$prolific_id) |>
  select(prolific_id, phq9_sum, starts_with("phq9_")) |>
  pivot_longer(matches("^phq9_\\d$"), names_to = "phq9_item", values_to = "phq9_answer",
               names_transform = \(x) as.integer(str_remove(x, "phq9_")))

summarise_one_person <- function(id) {
  s           <- df_subject_lookup$subject[df_subject_lookup$prolific_id == id]
  sigma       <- draws[, sprintf("sigma_subject_per_session[%d,%d]", s, session_index)]
  u           <- draws[, sprintf("u_subject_per_session[%d,%d,%d]", s, session_index, 1:(n_items + 1))]
  burden      <- (u[, 1:n_items] - u[, n_items + 1]) / as.vector(sigma)   # None is utility 16
  # top-n per draw: at or above that draw's n-th highest burden
  nth_highest <- apply(burden, 1, \(x) sort(x, decreasing = TRUE)[priority_top_n])
  tibble(prolific_id = id,
         item_number = 1:n_items,
         burden_median = apply(burden, 2, median),
         burden_lower  = apply(burden, 2, quantile, probs = ci_probs[1]),
         burden_upper  = apply(burden, 2, quantile, probs = ci_probs[2]),
         p_top_n       = colMeans(burden >= nth_highest))
}

df_priority_items <- map(df_selection$prolific_id, summarise_one_person) |>
  list_rbind() |>
  left_join(df_item_lookup, by = "item_number") |>
  mutate(phq9_item   = as.integer(str_extract(item_phq9, "^\\d")),
         safety_item = item_number %in% safety_items) |>
  left_join(df_phq9, by = c("prolific_id", "phq9_item")) |>
  mutate(noticeable = burden_median > burden_threshold,
         clearly_above_none = burden_lower > burden_threshold,
         clearly_below_none = burden_upper < burden_threshold,
         flag = case_when(
           clearly_above_none & phq9_answer <= flag_cbcu_higher_phq_max ~ "cbcu_higher",
           clearly_below_none & phq9_answer >= flag_phq_higher_phq_min  ~ "phq_higher",
           .default = "none"))
stopifnot(nrow(df_priority_items) == nrow(df_selection) * n_items,
          !anyNA(df_priority_items$phq9_answer), !anyNA(df_priority_items$burden_median))

print(count(df_priority_items, prolific_id, flag) |> pivot_wider(names_from = flag, values_from = n, values_fill = 0))
saveRDS(df_priority_items, file.path(artifacts_dir, "priority_items.rds"))
