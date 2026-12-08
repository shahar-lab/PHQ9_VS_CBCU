#### AGREEMENT WITH THE RESPONDENT'S OWN PROFILE ####
# reads:  artifacts/report_items.rds, data/processed/cbcu.csv, analysis/sigma/artifacts/participant_parameters.csv
# writes: artifacts/agreement.rds, output/06_agreement_norms.csv
#
# Ported from step 10 of sigma_single_participant_A (2026-12-08). Two observed behaviours, counted against
# the respondent's own noticeable tags (burden = (u - tau) / sigma > burden_threshold, the report's rule):
#   presence agreement ("picks noticeable symptoms"): the chosen option fits the tags. A chosen symptom is
#                       noticeable, and "None" is chosen only when neither offered symptom is. Every trial counts.
#   ranking agreement ("picks more burdening symptom"): on trials where both offered symptoms are noticeable and
#                       one was chosen, the chosen symptom has the higher utility.
# They describe choices; they are not two separate consistency traits.
# Participants are tagged by the joint fit's medians (the report's tags). Norms and test-retest: the study
# sample scored the same way, each session tagged by its own separate fit (analysis/sigma), so that the
# two sessions of a person are not tied together by the joint model's shared subject effect.

score_agreement <- function(item_a, item_b, choice, u, tau, sigma) {
  noticeable      <- (u - tau) / sigma > burden_threshold
  chosen          <- case_when(choice == "left" ~ item_a, choice == "right" ~ item_b)
  other           <- case_when(choice == "left" ~ item_b, choice == "right" ~ item_a)
  is_none         <- is.na(chosen)
  both_noticeable <- !is_none & noticeable[item_a] & noticeable[item_b]
  tibble(n_trials       = length(choice),
         n_none         = sum(is_none),
         n_symptom      = sum(!is_none),
         presence_agree = sum(if_else(is_none, !noticeable[item_a] & !noticeable[item_b], noticeable[chosen])),
         ranking_n      = sum(both_noticeable),
         ranking_agree  = sum(both_noticeable & u[chosen] > u[other])) |>
    mutate(presence_estimable = n_none >= presence_min_none & n_symptom >= presence_min_symptom,
           ranking_estimable  = ranking_n >= ranking_min_pairs,
           ranking_pct        = ranking_agree / ranking_n)
}

df_cbcu         <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE)
df_report_items <- readRDS(file.path(artifacts_dir, "report_items.rds"))

# Report participants, from the report's medians (u after sigma, tau, sigma of the joint fit)
df_agreement <- df_cbcu |>
  filter(time == report_session, prolific_id %in% df_report_items$prolific_id) |>
  group_by(prolific_id) |>
  group_modify(function(trials, key) {
    fit <- filter(df_report_items, prolific_id == key$prolific_id) |> arrange(item_number)
    score_agreement(trials$item_number_left, trials$item_number_right, trials$choice, fit$u, fit$tau[1], fit$sigma[1])
  }) |>
  ungroup()

# Study sample: every session scored with its own separate fit
df_fits <- read_csv(separate_fit_path, show_col_types = FALSE)
df_norm_sessions <- df_cbcu |>
  inner_join(select(df_fits, prolific_id, time), by = c("prolific_id", "time")) |>
  group_by(prolific_id, time) |>
  group_modify(function(trials, key) {
    fit <- semi_join(df_fits, key, by = c("prolific_id", "time"))
    score_agreement(trials$item_number_left, trials$item_number_right, trials$choice,
                    unlist(fit[paste0("u_", 1:n_items)]), fit$tau, fit$sigma)
  }) |>
  ungroup()

# Test-retest among people estimable at both sessions; typical range in the report session
retest <- function(value, estimable) {
  in_session <- df_norm_sessions$time == report_session & df_norm_sessions[[estimable]]
  wide <- df_norm_sessions |> filter(.data[[estimable]]) |>
    select(prolific_id, time, value = all_of(value)) |>
    pivot_wider(names_from = time, values_from = value) |> drop_na(time1, time2)
  tibble(measure = value, n_retest = nrow(wide),
         retest_pearson  = cor(wide$time1, wide$time2),
         retest_spearman = cor(wide$time1, wide$time2, method = "spearman"),
         norm_q25 = quantile(df_norm_sessions[[value]][in_session], 0.25),
         norm_q75 = quantile(df_norm_sessions[[value]][in_session], 0.75))
}
df_agreement_norms <- bind_rows(retest("presence_agree", "presence_estimable"),
                                retest("ranking_pct", "ranking_estimable"))
print(df_agreement_norms)
stopifnot(all(df_norm_sessions$n_trials == df_agreement$n_trials[1]),   # norm range is in trials of the same count
          all(df_agreement$n_trials == df_agreement$n_trials[1]))

saveRDS(list(participants = df_agreement, norms = df_agreement_norms), file.path(artifacts_dir, "agreement.rds"))
write_csv(df_agreement_norms, file.path(output_dir, "06_agreement_norms.csv"))
