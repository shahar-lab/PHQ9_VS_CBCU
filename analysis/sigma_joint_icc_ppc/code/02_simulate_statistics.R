#### SIMULATE CHOICES FROM EACH POSTERIOR DRAW ####
# reads: artifacts/df_trials.rds, artifacts/df_participant_session.rds, <fit job>/artifacts/draws_individual.rds
# writes: artifacts/statistics.rds
#
# Per draw: every trial gets P(A), P(B), P(None) = softmax(u[left], u[right], u[None]), as in
# the .stan likelihood (u is already multiplied by sigma), and one response is drawn.
# Trials are independent given the parameters, so all trials of a draw are drawn at once.

df_trials              <- readRDS(file.path(artifacts_dir, "df_trials.rds"))
df_participant_session <- readRDS(file.path(artifacts_dir, "df_participant_session.rds"))
u_matrix               <- unclass(as_draws_matrix(readRDS(file.path(fit_artifacts_dir, "draws_individual.rds"))))

n_ps     <- nrow(df_participant_session)
n_trials <- nrow(df_trials)
n_draws  <- nrow(u_matrix)

# Column of u_matrix holding u[subject, session, k] for each trial's left, right and None
u_column <- function(k) {
  match(sprintf("u_subject_per_session[%d,%d,%d]", df_trials$subject, df_trials$session, k), colnames(u_matrix))
}
col_left  <- u_column(df_trials$item_left)
col_right <- u_column(df_trials$item_right)
col_none  <- u_column(none_index)
stopifnot(!anyNA(c(col_left, col_right, col_none)))

# Statistics are stored per cell: one cell per participant-session (skip rate), or per
# participant-session x symptom (choice share), cell = (ps - 1) * n_items + k
cell_left   <- (df_trials$ps - 1) * n_items + df_trials$item_left
cell_right  <- (df_trials$ps - 1) * n_items + df_trials$item_right
n_offered   <- tabulate(c(cell_left, cell_right), nbins = n_ps * n_items)
n_trials_ps <- tabulate(df_trials$ps, nbins = n_ps)

# Same computation for the observed and for every simulated choice vector
compute_statistics <- function(choice_int) {
  cell_chosen <- c(cell_left[choice_int == 1], cell_right[choice_int == 2])
  list(
    share = tabulate(cell_chosen, nbins = n_ps * n_items) / n_offered,
    skip  = tabulate(df_trials$ps[choice_int == 3], nbins = n_ps) / n_trials_ps
  )
}

observed <- compute_statistics(df_trials$choice_int)

simulated_share <- matrix(NA_real_, nrow = n_draws, ncol = n_ps * n_items)
simulated_skip  <- matrix(NA_real_, nrow = n_draws, ncol = n_ps)

set.seed(simulation_seed)
for (d in seq_len(n_draws)) {
  u_a <- u_matrix[d, col_left]
  u_b <- u_matrix[d, col_right]
  u_n <- u_matrix[d, col_none]

  # softmax, shifted by the largest utility to avoid overflow
  u_max <- pmax(u_a, u_b, u_n)
  w_a   <- exp(u_a - u_max)
  w_b   <- exp(u_b - u_max)
  w_n   <- exp(u_n - u_max)
  p_a   <- w_a / (w_a + w_b + w_n)
  p_b   <- w_b / (w_a + w_b + w_n)

  # one uniform per trial: below p_a -> A (1), below p_a + p_b -> B (2), else None (3)
  r          <- runif(n_trials)
  choice_sim <- 1L + (r >= p_a) + (r >= p_a + p_b)

  stats <- compute_statistics(choice_sim)
  simulated_share[d, ] <- stats$share
  simulated_skip[d, ]  <- stats$skip
}

message("Simulated ", n_draws, " datasets of ", n_trials, " trials")

saveRDS(
  list(observed_share = observed$share, observed_skip = observed$skip,
       simulated_share = simulated_share, simulated_skip = simulated_skip),
  file.path(artifacts_dir, "statistics.rds")
)
