#### MODEL: bradley_terry_sigma_single_session ####
# Generating direction for one subject in one session: true values in, choices out.
# Same model as bradley_terry_sigma_single_session.stan; names in model_parameters_summary.md.
# bradley_terry_sigma_joint_icc.R with the second session removed (no session effects,
# no ICCs, no error z-scores). Utilities are written without sigma (u_std_subject); sigma is
# applied only inside the softmax, as an inverse temperature (researcher's decision, 2026-12-13).
# ASSUMED[generating function only]: the joint .R's clinical read-out functions are not copied.

generate_subject <- function(population, individual, n_items) {

  #### PARAMETERS ####

  # unpacking the population parameters
  sigma_location_logscale <- population$sigma_location_logscale
  sigma_scale_logscale    <- population$sigma_scale_logscale

  u_location              <- population$u_location
  u_scale                 <- population$u_scale

  # unpacking the individual z-scores (this subject)
  sigma_subject_z         <- individual$sigma_subject_z
  u_subject_z             <- individual$u_subject_z

  # unpacking counts and constants
  n_utilities             <- n_items + 1
  none_index              <- n_utilities
  sum_to_zero_rescale     <- sqrt(n_utilities / (n_utilities - 1))

  # sigma for the current subject: inverse temperature of the softmax (agrees with the .stan)
  sigma_subject <- exp(
                       sigma_location_logscale                                   # fixed: intercept
                     + sigma_scale_logscale * sigma_subject_z )                  # random: subject

  # standardised utilities for the current subject: before sigma
  u_std_subject <- (   u_location                                                # fixed: intercept
                     + u_scale * sum_to_zero_rescale
                       * (u_subject_z - mean(u_subject_z)) )                     # random: subject, centred

  # utilities after sigma, for comparison with the joint model's u_subject_per_session
  u_subject     <- sigma_subject * u_std_subject

  # symptom and None standardised utilities, separately
  u_std_sym     <- u_std_subject[1:n_items]                                      # the 15 symptoms
  u_std_tau     <- u_std_subject[none_index]                                     # None

  #### SIMULATE BEHAVIOUR ####

  # task design: every pair of items once, in random order
  item_pairs <- t(combn(n_items, 2))   # one row per pair of items
  n_trials   <- nrow(item_pairs)
  pair_order <- sample(n_trials)                                                 # random trial order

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

    # standardised utilities of the three options: A, B and None
    u_std_A[trial]    <- u_std_sym[offer_A[trial]]
    u_std_B[trial]    <- u_std_sym[offer_B[trial]]
    u_std_none[trial] <- u_std_tau

    # choose: softmax over sigma * utilities, then one draw (same rule as the .stan likelihood)
    u_std_offered <- c(u_std_A[trial], u_std_B[trial], u_std_none[trial])
    probability   <- exp(sigma_subject * u_std_offered) / sum(exp(sigma_subject * u_std_offered))
    choice[trial] <- sample(1:3, size = 1, prob = probability)      # 1 = A, 2 = B, 3 = None
  }

  # combining data: one row per trial
  trials <- tibble(trial = 1:n_trials, offer_A, offer_B, u_std_A, u_std_B, u_std_none, choice)

  #### RETURN ####

  return(list(sigma_subject = sigma_subject,
              u_std_subject = u_std_subject,
              u_subject     = u_subject,
              trials        = trials))
}
