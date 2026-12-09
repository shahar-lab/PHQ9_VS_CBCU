#### PER-DRAW PARAMETERS AND GROUP MEANS ####
# reads:  analysis/sigma_joint_icc/artifacts/draws_individual.rds, participant_parameters.csv; artifacts/df_groups.rds
# writes: artifacts/df_group_draws.rds
#
# For every posterior draw, each participant's three parameters, defined as on the clinical reports:
#   global burden = -tau / sigma;   sigma;   noticeable = number of the 15 items with (u - tau) / sigma > threshold.
# The utilities are already multiplied by sigma, and u_subject_per_session[s, j, 16] is "None" (tau).
# Then, per draw, the mean over each group and the difference Yes - No. Averaging inside each draw carries every
# participant's uncertainty into the group difference.

df_groups      <- readRDS(file.path(artifacts_dir, "df_groups.rds"))
df_fit_medians <- read_csv(fit_estimates_path, show_col_types = FALSE)
draws          <- unclass(as_draws_matrix(readRDS(draws_individual_path)))  # plain matrix, draws x variables

s_index <- df_groups$subject
is_yes  <- df_groups$diagnosis == group_levels[1]

group_draws_one_session <- function(session) {
  j     <- match(session, sessions)
  sigma <- draws[, sprintf("sigma_subject_per_session[%d,%d]", s_index, j)]   # draws x participants
  tau   <- draws[, sprintf("u_subject_per_session[%d,%d,%d]", s_index, j, n_items + 1)]

  n_noticeable <- matrix(0, nrow = nrow(draws), ncol = length(s_index))
  for (k in 1:n_items) {
    u_k          <- draws[, sprintf("u_subject_per_session[%d,%d,%d]", s_index, j, k)]
    n_noticeable <- n_noticeable + ((u_k - tau) / sigma > burden_threshold)
  }

  # Check the subject mapping: each participant's median sigma here matches the fit's saved median
  fit_sigma <- df_fit_medians$sigma[match(paste(df_groups$prolific_id, session),
                                          paste(df_fit_medians$prolific_id, df_fit_medians$time))]
  stopifnot(cor(apply(sigma, 2, median), fit_sigma) > 0.99)

  per_participant <- list(global_burden = -tau / sigma, sigma = sigma, n_noticeable = n_noticeable)
  map(per_participant, \(m) tibble(draw     = seq_len(nrow(m)),
                                   mean_yes = rowMeans(m[, is_yes]),
                                   mean_no  = rowMeans(m[, !is_yes]))) |>
    list_rbind(names_to = "parameter") |>
    mutate(session = session, difference = mean_yes - mean_no)
}

df_group_draws <- map(sessions, group_draws_one_session) |> list_rbind()

stopifnot(nrow(df_group_draws) == nrow(draws) * length(sessions) * length(parameter_labels), !anyNA(df_group_draws))

saveRDS(df_group_draws, file.path(artifacts_dir, "df_group_draws.rds"))
