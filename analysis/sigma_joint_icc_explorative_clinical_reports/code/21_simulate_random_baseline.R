#### RANDOM-RESPONDER BASELINE FOR TRANSITIVE TRIALS ####
# reads:  nothing (uses max_transitive_trials() from step 02)
# writes: artifacts/random_baseline.csv
#
# Searching for the best ranking makes even random choices look partly transitive, so the
# transitive count's floor is not 35/105. Each simulated responder sees the same 105 symptom
# pairs as the participants and picks A, B or None uniformly at random on every trial.

item_pairs <- t(combn(n_items, 2))
stopifnot(nrow(item_pairs) == 105)

set.seed(random_baseline_seed)
n_transitive_random <- vapply(seq_len(n_random_responders), function(sim) {
  df_random <- tibble(item_number_left  = item_pairs[, 1],
                      item_number_right = item_pairs[, 2],
                      choice            = sample(c("left", "right", "skip"), nrow(item_pairs), replace = TRUE))
  max_transitive_trials(df_random)
}, numeric(1))

df_random_baseline <- tibble(sim = seq_len(n_random_responders), n_transitive = n_transitive_random)
message(sprintf("Random responders (n = %d): transitive trials median %.0f, 95%% of sims %.0f-%.0f, max %.0f",
                n_random_responders, median(n_transitive_random),
                quantile(n_transitive_random, 0.025), quantile(n_transitive_random, 0.975),
                max(n_transitive_random)))

write_csv(df_random_baseline, file.path(artifacts_dir, "random_baseline.csv"))
