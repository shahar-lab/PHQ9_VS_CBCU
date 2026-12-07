#### TRIALS IN LINE WITH ONE TRANSITIVE RANKING (MODEL-FREE) ####
# reads:  data/processed/cbcu.csv
# writes: artifacts/transitive_trials.csv
#
# For each participant in report_session: the largest number of trials that any single
# ranking of the 16 options (15 symptoms + None) explains. A trial agrees with a ranking when
# the chosen option ranks above the other two offered. 105/105 = fully transitive choices.
# Exact search: the ranking is built from the top down over subsets of placed options
# (2^16 subsets). Placing option x below the set S gains every trial where x was chosen and
# neither of the other two offered options is in S.

df <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE) |>
  filter(time == report_session) |>
  select(prolific_id, item_number_left, item_number_right, choice)

n_options   <- n_items + 1                    # bit 0..14 = items 1..15, bit 15 = None
none_bit    <- n_items
subsets     <- 0:(2^n_options - 1)
subset_size <- vapply(subsets, function(s) sum(bitwAnd(s, 2^(0:(n_options - 1))) > 0), numeric(1))

max_transitive_trials <- function(df_one) {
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

  best <- rep(-Inf, length(subsets))
  best[1] <- 0
  for (k in 0:(n_options - 1)) {
    layer <- subsets[subset_size == k]
    for (x in 0:(n_options - 1)) {
      from <- layer[bitwAnd(layer, 2^x) == 0]
      to   <- from + 2^x
      best[to + 1] <- pmax(best[to + 1], best[from + 1] + gain[from + 1, x + 1])
    }
  }
  best[length(subsets)]
}

df_transitive <- df |>
  group_by(prolific_id) |>
  summarise(n_transitive = max_transitive_trials(pick(everything())), n_trials = n(), .groups = "drop")
stopifnot(all(df_transitive$n_transitive <= df_transitive$n_trials))

write_csv(df_transitive, file.path(artifacts_dir, "transitive_trials.csv"))
