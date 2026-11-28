#### MODEL: bradley_terry_sigma_joint_icc ####
# Generating direction for one subject in one session: true values in, choices out.
# Clinical read-outs: compute_clinical_readouts() below (same formulas the .stan used to hold in GQ).
# Same model as bradley_terry_sigma_joint_icc.stan; names in model_parameters_summary.md.

generate_subject_session <- function(population, individual, session_effect_coding, n_items) {

  #### PARAMETERS ####

  # unpacking the population parameters
  sigma_location_logscale       <- population$sigma_location_logscale
  sigma_scale_logscale          <- population$sigma_scale_logscale
  sigma_session_effect_logscale <- population$sigma_session_effect_logscale
  sigma_icc_consistency         <- population$sigma_icc_consistency

  u_location                    <- population$u_location
  u_scale                       <- population$u_scale
  u_session_effect              <- population$u_session_effect
  u_sym_icc_consistency         <- population$u_sym_icc_consistency
  u_tau_icc_consistency         <- population$u_tau_icc_consistency
  u_icc_consistency_per_utility <- c(rep(u_sym_icc_consistency, n_items), u_tau_icc_consistency)

  # unpacking the individual z-scores (this subject, this session)
  sigma_subject_z               <- individual$sigma_subject_z
  sigma_error_z                 <- individual$sigma_error_z

  u_subject_z                   <- individual$u_subject_z
  u_error_z                     <- individual$u_error_z

  # unpacking counts and constants
  n_utilities                   <- n_items + 1
  none_index                    <- n_utilities
  sum_to_zero_rescale           <- sqrt(n_utilities / (n_utilities - 1))

  # sigma for the current subject in the current session
  sigma_subject_per_session <- exp(
                                   sigma_location_logscale                                                     # fixed: intercept
                                 + sigma_session_effect_logscale * session_effect_coding                       # fixed: session
                                 + sigma_scale_logscale * sqrt(sigma_icc_consistency)     * sigma_subject_z    # random: subject
                                 + sigma_scale_logscale * sqrt(1 - sigma_icc_consistency) * sigma_error_z )    # random: subject x session

  # utilities for the current subject in the current session
  u_subject_per_session_z   <- (   sqrt(u_icc_consistency_per_utility)     * u_subject_z                       # random: subject
                                 + sqrt(1 - u_icc_consistency_per_utility) * u_error_z )                       # random: subject x session
  u_subject_per_session     <- sigma_subject_per_session * (
                                   u_location                                                                  # fixed: intercept
                                 + u_session_effect * session_effect_coding                                    # fixed: session
                                 + u_scale * sum_to_zero_rescale
                                   * (u_subject_per_session_z - mean(u_subject_per_session_z)) )               # random: both, centred

  # symptom and None utilities, separately
  u_sym                     <- u_subject_per_session[1:n_items]                                                # the 15 symptoms
  u_tau                     <- u_subject_per_session[none_index]                                               # None

  #### SIMULATE BEHAVIOUR ####

  # task design: every pair of items once, in random order
  item_pairs <- t(combn(n_items, 2))   # one row per pair of items
  n_trials   <- nrow(item_pairs)
  pair_order <- sample(n_trials)                                                                               # random trial order

  # preallocation
  offer_A <- rep(NA, n_trials)
  offer_B <- rep(NA, n_trials)
  u_A     <- rep(NA, n_trials)
  u_B     <- rep(NA, n_trials)
  u_none  <- rep(NA, n_trials)
  choice  <- rep(NA, n_trials)

  # running the task
  for (trial in 1:n_trials) {

    # offer the pair, with random sides: which item is shown as A
    pair <- item_pairs[pair_order[trial], ]
    if (runif(1) < 0.5) {
      offer_A[trial] <- pair[1]
      offer_B[trial] <- pair[2]
    } else {
      offer_A[trial] <- pair[2]
      offer_B[trial] <- pair[1]
    }

    # utilities of the three options: A, B and None
    u_A[trial]    <- u_sym[offer_A[trial]]
    u_B[trial]    <- u_sym[offer_B[trial]]
    u_none[trial] <- u_tau

    # choose: softmax over the three utilities, then one draw
    u_offered     <- c(u_A[trial], u_B[trial], u_none[trial])
    probability   <- exp(u_offered) / sum(exp(u_offered))
    choice[trial] <- sample(1:3, size = 1, prob = probability)      # 1 = A, 2 = B, 3 = None
  }

  # combining data: one row per trial
  trials <- tibble(trial = 1:n_trials, offer_A, offer_B, u_A, u_B, u_none, choice)

  #### RETURN ####

  return(list(sigma_subject_per_session = sigma_subject_per_session,
              u_subject_per_session     = u_subject_per_session,
              trials                    = trials))
}


#### CLINICAL READ-OUTS (was generated quantities) ####
# From one draw's (or the true) utilities [i, j, k] and the trial choices.
# Same formulas as the old .stan GQ; nothing here enters the likelihood.

compute_clinical_readouts <- function(u_subject_per_session, df_trials, n_items) {

  n_subjects  <- dim(u_subject_per_session)[1]
  n_sessions  <- dim(u_subject_per_session)[2]
  n_utilities <- dim(u_subject_per_session)[3]
  none_index  <- n_utilities
  item_pairs  <- t(combn(n_items, 2))

  u_subject_per_session_sd   <- matrix(NA_real_, n_subjects, n_sessions)
  u_tau_none_probability     <- matrix(NA_real_, n_subjects, n_sessions)
  u_sym_above_tau_count      <- matrix(NA_real_, n_subjects, n_sessions)
  choice_prediction          <- matrix(NA_real_, n_subjects, n_sessions)
  choice_prediction_symptoms <- matrix(NA_real_, n_subjects, n_sessions)
  u_sym_overall_probability  <- array(NA_real_, dim = c(n_subjects, n_sessions, n_items))
  u_sym_pairwise_probability <- array(NA_real_, dim = c(n_subjects, n_sessions, n_items))

  probability_sum          <- matrix(0, n_subjects, n_sessions)
  probability_symptoms_sum <- matrix(0, n_subjects, n_sessions)
  n_trials_mat             <- matrix(0, n_subjects, n_sessions)
  n_trials_symptom_chosen  <- matrix(0, n_subjects, n_sessions)

  for (i in seq_len(n_subjects)) {
    for (j in seq_len(n_sessions)) {
      u_all <- u_subject_per_session[i, j, ]
      u_sym <- u_all[seq_len(n_items)]
      u_tau <- u_all[none_index]

      u_subject_per_session_sd[i, j] <- stats::sd(u_all)

      u_sym_exp <- exp(u_sym)
      u_sym_overall_probability[i, j, ] <- u_sym_exp / sum(u_sym_exp)

      for (k in seq_len(n_items)) {
        u_sym_pairwise_probability[i, j, k] <- mean(stats::plogis(u_sym[k] - u_sym[-k]))
      }

      u_tau_none_probability[i, j] <- mean(
        exp(u_tau) / (exp(u_sym[item_pairs[, 1]]) + exp(u_sym[item_pairs[, 2]]) + exp(u_tau))
      )
      u_sym_above_tau_count[i, j] <- sum(u_sym > u_tau)
    }
  }

  # choice prediction: model probability of the option that was chosen
  subject_t <- df_trials$subject
  session_t <- df_trials$session
  offer_A_t <- df_trials$offer_A
  offer_B_t <- df_trials$offer_B
  choice_t  <- df_trials$choice

  for (t in seq_len(nrow(df_trials))) {
    i      <- subject_t[t]
    j      <- session_t[t]
    u_A    <- u_subject_per_session[i, j, offer_A_t[t]]
    u_B    <- u_subject_per_session[i, j, offer_B_t[t]]
    u_none <- u_subject_per_session[i, j, none_index]
    u_chosen <- if (choice_t[t] == 1) u_A else if (choice_t[t] == 2) u_B else u_none

    m_three <- max(u_A, u_B, u_none)
    probability_sum[i, j] <- probability_sum[i, j] +
      exp(u_chosen - (m_three + log(exp(u_A - m_three) + exp(u_B - m_three) + exp(u_none - m_three))))
    n_trials_mat[i, j] <- n_trials_mat[i, j] + 1

    if (choice_t[t] != 3) {
      m_two <- max(u_A, u_B)
      probability_symptoms_sum[i, j] <- probability_symptoms_sum[i, j] +
        exp(u_chosen - (m_two + log(exp(u_A - m_two) + exp(u_B - m_two))))
      n_trials_symptom_chosen[i, j] <- n_trials_symptom_chosen[i, j] + 1
    }
  }

  choice_prediction          <- probability_sum / n_trials_mat
  choice_prediction_symptoms <- probability_symptoms_sum / n_trials_symptom_chosen

  list(
    u_subject_per_session_sd   = u_subject_per_session_sd,
    choice_prediction          = choice_prediction,
    choice_prediction_symptoms = choice_prediction_symptoms,
    u_sym_overall_probability  = u_sym_overall_probability,
    u_sym_pairwise_probability = u_sym_pairwise_probability,
    u_tau_none_probability     = u_tau_none_probability,
    u_sym_above_tau_count      = u_sym_above_tau_count
  )
}


# Stan-style variable names for the clinical read-outs (order matches flatten_clinical_readouts).
clinical_variable_names <- function(n_subjects, n_sessions, n_items) {
  ij  <- expand_grid(i = seq_len(n_subjects), j = seq_len(n_sessions))
  ijk <- expand_grid(i = seq_len(n_subjects), j = seq_len(n_sessions), k = seq_len(n_items))
  c(
    sprintf("u_subject_per_session_sd[%d,%d]",         ij$i,  ij$j),
    sprintf("choice_prediction[%d,%d]",                ij$i,  ij$j),
    sprintf("choice_prediction_symptoms[%d,%d]",       ij$i,  ij$j),
    sprintf("u_tau_none_probability[%d,%d]",           ij$i,  ij$j),
    sprintf("u_sym_above_tau_count[%d,%d]",            ij$i,  ij$j),
    sprintf("u_sym_overall_probability[%d,%d,%d]",  ijk$i, ijk$j, ijk$k),
    sprintf("u_sym_pairwise_probability[%d,%d,%d]", ijk$i, ijk$j, ijk$k)
  )
}

# Flatten one clinical list into a numeric vector (order = clinical_variable_names()).
flatten_clinical_readouts <- function(clinical) {
  n_subjects <- nrow(clinical$u_subject_per_session_sd)
  n_sessions <- ncol(clinical$u_subject_per_session_sd)
  n_items    <- dim(clinical$u_sym_overall_probability)[3]
  ij  <- expand_grid(i = seq_len(n_subjects), j = seq_len(n_sessions))
  ijk <- expand_grid(i = seq_len(n_subjects), j = seq_len(n_sessions), k = seq_len(n_items))
  c(
    clinical$u_subject_per_session_sd[cbind(ij$i, ij$j)],
    clinical$choice_prediction[cbind(ij$i, ij$j)],
    clinical$choice_prediction_symptoms[cbind(ij$i, ij$j)],
    clinical$u_tau_none_probability[cbind(ij$i, ij$j)],
    clinical$u_sym_above_tau_count[cbind(ij$i, ij$j)],
    clinical$u_sym_overall_probability[cbind(ijk$i, ijk$j, ijk$k)],
    clinical$u_sym_pairwise_probability[cbind(ijk$i, ijk$j, ijk$k)]
  )
}


# Same clinical read-outs, vectorised over draws.
# u_array: [draw, subject, session, utility]. Returns a draws x variable matrix
# with columns named as clinical_variable_names().
compute_clinical_readouts_draws <- function(u_array, df_trials, n_items) {

  n_draws     <- dim(u_array)[1]
  n_subjects  <- dim(u_array)[2]
  n_sessions  <- dim(u_array)[3]
  n_utilities <- dim(u_array)[4]
  none_index  <- n_utilities
  item_pairs  <- t(combn(n_items, 2))

  sd_arr        <- array(NA_real_, dim = c(n_draws, n_subjects, n_sessions))
  none_arr      <- array(NA_real_, dim = c(n_draws, n_subjects, n_sessions))
  above_arr     <- array(NA_real_, dim = c(n_draws, n_subjects, n_sessions))
  overall_arr   <- array(NA_real_, dim = c(n_draws, n_subjects, n_sessions, n_items))
  pairwise_arr  <- array(NA_real_, dim = c(n_draws, n_subjects, n_sessions, n_items))
  prob_sum      <- array(0,        dim = c(n_draws, n_subjects, n_sessions))
  prob_sym_sum  <- array(0,        dim = c(n_draws, n_subjects, n_sessions))
  n_trials_arr  <- matrix(0, n_subjects, n_sessions)
  n_sym_arr     <- matrix(0, n_subjects, n_sessions)

  row_sd <- function(M) {
    # sample SD across columns, one row per draw
    n <- ncol(M)
    sqrt(rowMeans((M - rowMeans(M))^2) * (n / (n - 1)))
  }

  for (i in seq_len(n_subjects)) {
    for (j in seq_len(n_sessions)) {
      U     <- u_array[, i, j, ]                 # draws x utilities
      u_sym <- U[, seq_len(n_items), drop = FALSE]
      u_tau <- U[, none_index]

      sd_arr[, i, j] <- row_sd(U)

      u_sym_exp <- exp(u_sym)
      overall_arr[, i, j, ] <- u_sym_exp / rowSums(u_sym_exp)

      for (k in seq_len(n_items)) {
        pairwise_arr[, i, j, k] <- rowMeans(stats::plogis(u_sym[, k] - u_sym[, -k, drop = FALSE]))
      }

      pair_A <- u_sym[, item_pairs[, 1], drop = FALSE]
      pair_B <- u_sym[, item_pairs[, 2], drop = FALSE]
      none_arr[, i, j] <- rowMeans(exp(u_tau) / (exp(pair_A) + exp(pair_B) + exp(u_tau)))
      above_arr[, i, j] <- rowSums(u_sym > u_tau)
    }
  }

  subject_t <- df_trials$subject
  session_t <- df_trials$session
  offer_A_t <- df_trials$offer_A
  offer_B_t <- df_trials$offer_B
  choice_t  <- df_trials$choice

  for (t in seq_len(nrow(df_trials))) {
    i      <- subject_t[t]
    j      <- session_t[t]
    u_A    <- u_array[, i, j, offer_A_t[t]]
    u_B    <- u_array[, i, j, offer_B_t[t]]
    u_none <- u_array[, i, j, none_index]
    u_chosen <- if (choice_t[t] == 1) u_A else if (choice_t[t] == 2) u_B else u_none

    m_three <- pmax(u_A, u_B, u_none)
    prob_sum[, i, j] <- prob_sum[, i, j] +
      exp(u_chosen - (m_three + log(exp(u_A - m_three) + exp(u_B - m_three) + exp(u_none - m_three))))
    n_trials_arr[i, j] <- n_trials_arr[i, j] + 1

    if (choice_t[t] != 3) {
      m_two <- pmax(u_A, u_B)
      prob_sym_sum[, i, j] <- prob_sym_sum[, i, j] +
        exp(u_chosen - (m_two + log(exp(u_A - m_two) + exp(u_B - m_two))))
      n_sym_arr[i, j] <- n_sym_arr[i, j] + 1
    }
  }

  choice_arr     <- sweep(prob_sum,     c(2, 3), n_trials_arr, "/")
  choice_sym_arr <- sweep(prob_sym_sum, c(2, 3), n_sym_arr,    "/")

  # Flatten to draws x variables in clinical_variable_names() / expand_grid order:
  # [d, i, j]     -> aperm (d, j, i) so j varies fastest within i
  # [d, i, j, k]  -> aperm (d, k, j, i) so k, then j, then i
  flatten_dij <- function(arr) {
    matrix(aperm(arr, c(1, 3, 2)), nrow = n_draws)
  }
  flatten_dijk <- function(arr) {
    matrix(aperm(arr, c(1, 4, 3, 2)), nrow = n_draws)
  }

  clinical_matrix <- cbind(
    flatten_dij(sd_arr),
    flatten_dij(choice_arr),
    flatten_dij(choice_sym_arr),
    flatten_dij(none_arr),
    flatten_dij(above_arr),
    flatten_dijk(overall_arr),
    flatten_dijk(pairwise_arr)
  )
  colnames(clinical_matrix) <- clinical_variable_names(n_subjects, n_sessions, n_items)
  clinical_matrix
}
