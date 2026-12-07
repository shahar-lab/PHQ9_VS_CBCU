#### PREPARE TAU AND PHQ-9 SUM PER PARTICIPANT-SESSION ####
# reads: analysis/sigma_joint_icc/artifacts/participant_parameters.csv · writes: artifacts/df_tau_phq9.rds
#
# One row per participant-session: tau (None utility, after sigma), tau / sigma (before sigma,
# the same scale as the item utilities) and the PHQ-9 sum. All values are posterior medians.

df <- read_csv(fit_estimates_path, show_col_types = FALSE) |>
  select(prolific_id, time, sigma, tau, phq9_sum) |>
  mutate(tau_before_sigma = tau / sigma,   # median tau / median sigma, as in the sibling figures
         time             = factor(time, levels = names(pal_session)))

# Complete cases on both axes, so each row is one (x, y) pair
n_rows_read <- nrow(df)
df          <- df |> filter(!is.na(tau), !is.na(sigma), !is.na(phq9_sum))

cat(sprintf("Participant-sessions read: %d; with tau and PHQ-9 sum: %d (%d participants)\n",
            n_rows_read, nrow(df), n_distinct(df$prolific_id)))
print(count(df, time))

if (any(df$phq9_sum < 0 | df$phq9_sum > phq9_max)) {
  stop("PHQ-9 sum outside 0-", phq9_max, ": check participant_parameters.csv")
}

saveRDS(df, file.path(artifacts_dir, "df_tau_phq9.rds"))
