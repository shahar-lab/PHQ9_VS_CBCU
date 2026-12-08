#### TRIALS IN LINE WITH ONE TRANSITIVE RANKING (MODEL-FREE) ####
# reads:  data/processed/cbcu.csv
# writes: artifacts/transitive_trials.csv, artifacts/trial_transitivity.csv
#
# For each participant in report_session: the largest number of trials that any single
# ranking of the 16 options (15 symptoms + None) explains. A trial agrees with a ranking when
# the chosen option ranks above the other two offered. 105/105 = fully transitive choices.
# Exact search: the ranking is built from the top down over subsets of placed options
# (2^16 subsets). Placing option x below the set S gains every trial where x was chosen and
# neither of the other two offered options is in S.
# 2026-12-08: the best ranking itself is traced back, so each trial is marked as fitting it or breaking it
# (page-2 RT panel). ASSUMED[ties: when several rankings explain the same number of trials, the first one
# found is used; the count is the same for all of them, which trials break it can differ].

df <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE) |>
  filter(time == report_session) |>
  select(prolific_id, block, trial, item_number_left, item_number_right, choice, rt)

n_options   <- n_items + 1                    # bit 0..14 = items 1..15, bit 15 = None
none_bit    <- n_items
subsets     <- 0:(2^n_options - 1)
subset_size <- vapply(subsets, function(s) sum(bitwAnd(s, 2^(0:(n_options - 1))) > 0), numeric(1))

best_ranking <- function(df_one) {
  bit_left   <- df_one$item_number_left - 1
  bit_right  <- df_one$item_number_right - 1
  chosen     <- case_when(df_one$choice == "left" ~ bit_left, df_one$choice == "right" ~ bit_right,
                          .default = none_bit)
  others     <- 2^bit_left + 2^bit_right + 2^none_bit - 2^chosen   # bitmask of the two not chosen

  # gain[s + 1, x + 1]: trials won by placing x directly below the set s
  gain <- matrix(0, nrow = length(subsets), ncol = n_options)
  for (t in seq_along(chosen)) {
    col <- chosen[t] + 1
    gain[, col] <- gain[, col] + (bitwAnd(subsets, others[t]) == 0)
  }

  best    <- rep(-Inf, length(subsets))
  best[1] <- 0
  placed  <- rep(NA_integer_, length(subsets))   # the option placed last (lowest) in the best order of each set
  for (k in 0:(n_options - 1)) {
    layer <- subsets[subset_size == k]
    for (x in 0:(n_options - 1)) {
      from   <- layer[bitwAnd(layer, 2^x) == 0]
      to     <- from + 2^x
      score  <- best[from + 1] + gain[from + 1, x + 1]
      better <- score > best[to + 1]
      best[to[better] + 1]   <- score[better]
      placed[to[better] + 1] <- x
    }
  }

  # Trace back from the full set: each step removes the lowest option, so positions fill from the bottom
  position <- integer(n_options)
  s <- length(subsets) - 1
  for (pos in n_options:1) {
    x <- placed[s + 1]
    position[x + 1] <- pos
    s <- s - 2^x
  }
  other_1 <- case_when(chosen == bit_left ~ bit_right, .default = bit_left)
  other_2 <- case_when(chosen == none_bit ~ bit_right, .default = none_bit)
  fits    <- position[chosen + 1] < position[other_1 + 1] & position[chosen + 1] < position[other_2 + 1]
  stopifnot(sum(fits) == best[length(subsets)])
  list(n_transitive = best[length(subsets)], fits = fits)
}
max_transitive_trials <- function(df_one) best_ranking(df_one)$n_transitive   # used by step 21

df_trials <- df |>
  group_by(prolific_id) |>
  group_modify(\(trials, key) mutate(trials, fits_ranking = best_ranking(trials)$fits)) |>
  ungroup() |>
  mutate(chose_none = choice == "skip")
df_transitive <- df_trials |>
  group_by(prolific_id) |>
  summarise(n_transitive = sum(fits_ranking), n_trials = n(), .groups = "drop")
stopifnot(all(df_transitive$n_transitive <= df_transitive$n_trials))

write_csv(df_transitive, file.path(artifacts_dir, "transitive_trials.csv"))
write_csv(select(df_trials, prolific_id, block, trial, rt, chose_none, fits_ranking),
          file.path(artifacts_dir, "trial_transitivity.csv"))
