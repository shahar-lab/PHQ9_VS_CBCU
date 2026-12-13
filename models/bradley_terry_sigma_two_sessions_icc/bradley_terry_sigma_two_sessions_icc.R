#### MODEL: bradley_terry_sigma_two_sessions_icc ####
# Generating direction for one subject in one session: true values in, choices out.
# Same model as bradley_terry_sigma_two_sessions_icc.stan; names in model_parameters_summary.md.
# bradley_terry_sigma_joint_icc.R with one change: the utilities are written WITHOUT sigma
#   u_std_subject_per_session[i, j, k] = old u_subject_per_session[i, j, k] / sigma_subject_per_session[i, j]
# and sigma enters only inside the softmax, as an inverse temperature.
# ASSUMED[generating function only]: the clinical read-out functions stay in the old model's .R;
# they take utilities after sigma, i.e. this model's u_subject_per_session (generated quantities).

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

  # sigma for the current subject in the current session (inverse temperature of the softmax)
  sigma_subject_per_session <- exp(
                                   sigma_location_logscale                                                     # fixed: intercept
                                 + sigma_session_effect_logscale * session_effect_coding                       # fixed: session
                                 + sigma_scale_logscale * sqrt(sigma_icc_consistency)     * sigma_subject_z    # random: subject
                                 + sigma_scale_logscale * sqrt(1 - sigma_icc_consistency) * sigma_error_z )    # random: subject x session

  # utilities before sigma for the current subject in the current session
  u_std_subject_per_session_z <- (   sqrt(u_icc_consistency_per_utility)     * u_subject_z                     # random: subject
                                   + sqrt(1 - u_icc_consistency_per_utility) * u_error_z )                     # random: subject x session
  u_std_subject_per_session   <- (   u_location                                                                # fixed: intercept
                                   + u_session_effect * session_effect_coding                                  # fixed: session
                                   + u_scale * sum_to_zero_rescale
                                     * (u_std_subject_per_session_z - mean(u_std_subject_per_session_z)) )     # random: both, centred

  # utilities after sigma, for comparison with the old model
  u_subject_per_session       <- sigma_subject_per_session * u_std_subject_per_session

  # symptom and None utilities before sigma, separately
  u_std_sym <- u_std_subject_per_session[1:n_items]                                                            # the 15 symptoms
  u_std_tau <- u_std_subject_per_session[none_index]                                                           # None

  #### SIMULATE BEHAVIOUR ####

  # task design: every pair of items once, in random order
  item_pairs <- t(combn(n_items, 2))   # one row per pair of items
  n_trials   <- nrow(item_pairs)
  pair_order <- sample(n_trials)                                                                               # random trial order

  # preallocation
  offer_A    <- rep(NA, n_trials)
  offer_B    <- rep(NA, n_trials)
  u_std_A    <- rep(NA, n_trials)
  u_std_B    <- rep(NA, n_trials)
  u_std_none <- rep(NA, n_trials)
  choice     <- rep(NA, n_trials)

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

    # utilities before sigma of the three options: A, B and None
    u_std_A[trial]    <- u_std_sym[offer_A[trial]]
    u_std_B[trial]    <- u_std_sym[offer_B[trial]]
    u_std_none[trial] <- u_std_tau

    # choose: softmax over sigma * utilities, then one draw (same rule as the .stan likelihood)
    u_std_offered <- c(u_std_A[trial], u_std_B[trial], u_std_none[trial])
    probability   <- exp(sigma_subject_per_session * u_std_offered) / sum(exp(sigma_subject_per_session * u_std_offered))
    choice[trial] <- sample(1:3, size = 1, prob = probability)      # 1 = A, 2 = B, 3 = None
  }

  # combining data: one row per trial
  trials <- tibble(trial = 1:n_trials, offer_A, offer_B, u_std_A, u_std_B, u_std_none, choice)

  #### RETURN ####

  return(list(sigma_subject_per_session = sigma_subject_per_session,
              u_std_subject_per_session = u_std_subject_per_session,
              u_subject_per_session     = u_subject_per_session,
              trials                    = trials))
}
