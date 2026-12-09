#### SUMMARISE OBSERVED VS SIMULATED ####
# reads: artifacts/statistics.rds, artifacts/df_participant_session.rds, <fit job>/artifacts/item_lookup.csv
# writes: artifacts/df_ppc_share.rds, artifacts/df_ppc_skip.rds, output/03_ppc_outside_interval.csv
#
# Per participant-session (and symptom): the simulated median and 90% predictive interval.
# A miss is an observed value outside the interval; below = the model expected more,
# above = the model expected less.

statistics             <- readRDS(file.path(artifacts_dir, "statistics.rds"))
df_participant_session <- readRDS(file.path(artifacts_dir, "df_participant_session.rds"))
df_item_lookup         <- read_csv(file.path(fit_artifacts_dir, "item_lookup.csv"), show_col_types = FALSE)

n_ps <- nrow(df_participant_session)

simulated_share_quantiles <- apply(statistics$simulated_share, 2, quantile, probs = c(0.5, interval_probs))
simulated_skip_quantiles  <- apply(statistics$simulated_skip,  2, quantile, probs = c(0.5, interval_probs))

# Cell order of the share columns: cell = (ps - 1) * n_items + k (see step 02)
df_ppc_share <- tibble(
  ps         = rep(seq_len(n_ps), each = n_items),
  k          = rep(seq_len(n_items), times = n_ps),
  observed   = statistics$observed_share,
  sim_median = simulated_share_quantiles[1, ],
  sim_lower  = simulated_share_quantiles[2, ],
  sim_upper  = simulated_share_quantiles[3, ]
)

df_ppc_skip <- tibble(
  ps         = seq_len(n_ps),
  observed   = statistics$observed_skip,
  sim_median = simulated_skip_quantiles[1, ],
  sim_lower  = simulated_skip_quantiles[2, ],
  sim_upper  = simulated_skip_quantiles[3, ]
)

df_ppc_share <- df_ppc_share |>
  left_join(df_participant_session, by = "ps") |>
  mutate(below = observed < sim_lower, above = observed > sim_upper, outside = below | above)

df_ppc_skip <- df_ppc_skip |>
  left_join(df_participant_session, by = "ps") |>
  mutate(below = observed < sim_lower, above = observed > sim_upper, outside = below | above)

# Miss table: one row per symptom x session, then the skip rate per session
summarise_misses <- function(df_ppc) {
  summarise(df_ppc,
            n_participant_sessions = n(),
            share_outside = mean(outside),
            share_below   = mean(below),
            share_above   = mean(above),
            .groups = "drop")
}

df_outside_share <- df_ppc_share |>
  group_by(k, time) |>
  summarise_misses() |>
  left_join(df_item_lookup, by = c("k" = "item_number")) |>
  mutate(statistic = "symptom choice share")

df_outside_skip <- df_ppc_skip |>
  group_by(time) |>
  summarise_misses() |>
  mutate(statistic = "skip rate", item_phq9 = "None", item_text = "None (skip)")

df_outside <- bind_rows(df_outside_share, df_outside_skip) |>
  mutate(interval = paste0(interval_width * 100, "%")) |>
  select(statistic, item_phq9, item_text, time, interval, n_participant_sessions,
         share_outside, share_below, share_above)

print(df_outside, n = Inf)

saveRDS(df_ppc_share, file.path(artifacts_dir, "df_ppc_share.rds"))
saveRDS(df_ppc_skip,  file.path(artifacts_dir, "df_ppc_skip.rds"))
write_csv(df_outside, file.path(output_dir, "03_ppc_outside_interval.csv"))
