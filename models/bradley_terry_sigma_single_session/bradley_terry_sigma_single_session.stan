// MODEL: bradley_terry_sigma_single_session
// Fitting direction: choices in, parameters out. One session per fit; nothing links the sessions.
// bradley_terry_sigma_joint_icc with the second session removed: no session index,
// no session effects, no ICCs, no error z-scores. Names, priors and likelihood unchanged.
// Utilities are written without sigma (u_std_subject); sigma is applied only inside the
// softmax, as an inverse temperature (researcher's decision, 2026-12-13). u_subject = sigma * u_std
// is output in generated quantities.
//
// i = subject, k = utility (1-15 symptoms, 16 = None), t = trial.
// sigma: population parameters on the log scale.
// u: population parameters (u_location) describe u_std_subject, the utility before sigma.

data {
  int<lower=1> n_subjects;
  int<lower=2> n_items;                                                         // symptoms, without None
  int<lower=1> n_trials_total;                                                  // all trials

  array[n_trials_total] int<lower=1, upper=n_subjects> subject;
  array[n_trials_total] int<lower=1, upper=n_items>    offer_A;
  array[n_trials_total] int<lower=1, upper=n_items>    offer_B;
  array[n_trials_total] int<lower=1, upper=3>          choice;                  // 1 = A, 2 = B, 3 = None
}

transformed data {
  // counts and constants
  int  n_utilities         = n_items + 1;                                       // symptoms + None
  int  none_index          = n_utilities;                                       // None is the last utility
  real u_scale             = 1;                                                 // fixed for identification
  real sum_to_zero_rescale = sqrt(n_utilities / (n_utilities - 1.0));          // rescales centred values to SD 1
}

parameters {
  // sigma: population (log scale)
  real          sigma_location_logscale;                                        // mean log sigma
  real<lower=0> sigma_scale_logscale;                                           // SD of log sigma between subjects

  // utilities: population
  sum_to_zero_vector[n_utilities] u_location;

  // individual z-scores
  vector[n_subjects]              sigma_subject_z;
  matrix[n_subjects, n_utilities] u_subject_z;
}

transformed parameters {
  vector<lower=0>[n_subjects]     sigma_subject;                                // sigma for the current subject
  matrix[n_subjects, n_utilities] u_std_subject;                                // standardised utilities: before sigma

  for (i in 1:n_subjects) {

    // sigma for the current subject (inverse temperature of the softmax)
    sigma_subject[i] = exp(
                           sigma_location_logscale                              // fixed: intercept
                         + sigma_scale_logscale * sigma_subject_z[i] );         // random: subject

    // standardised utilities for the current subject (no sigma)
    u_std_subject[i] =     u_location'                                          // fixed: intercept
                         + u_scale * sum_to_zero_rescale
                           * (u_subject_z[i] - mean(u_subject_z[i]));           // random: subject, centred
  }
}

model {
  vector[n_trials_total] sigma_trial;                                           // sigma of the subject on trial t
  vector[n_trials_total] u_std_A;
  vector[n_trials_total] u_std_B;
  vector[n_trials_total] u_std_none;
  vector[n_trials_total] u_std_chosen;

  // priors: population
  sigma_location_logscale ~ normal(1.6, 0.75);                                  // median sigma ~ exp(1.6) = 5
  sigma_scale_logscale    ~ normal(0, 1);                                       // half-normal (lower = 0)
  u_location              ~ normal(0, 1 * sum_to_zero_rescale);                 // SD 1 per utility

  // individual z-scores
  sigma_subject_z        ~ std_normal();
  to_vector(u_subject_z) ~ std_normal();

  // choose: softmax over sigma * u_std of offer_A[t], offer_B[t] and None (none_index); sigma enters only here
  // log P(choice) = sigma * u_std_chosen - log(exp(sigma * u_std_A) + exp(sigma * u_std_B) + exp(sigma * u_std_none))
  // same as categorical_logit, vectorised
  for (t in 1:n_trials_total) {
    sigma_trial[t] = sigma_subject[subject[t]];
    u_std_A[t]     = u_std_subject[subject[t], offer_A[t]];
    u_std_B[t]     = u_std_subject[subject[t], offer_B[t]];
    u_std_none[t]  = u_std_subject[subject[t], none_index];
    if (choice[t] == 1)      u_std_chosen[t] = u_std_A[t];
    else if (choice[t] == 2) u_std_chosen[t] = u_std_B[t];
    else                     u_std_chosen[t] = u_std_none[t];
  }
  target += sum(sigma_trial .* u_std_chosen)
            - sum(log_sum_exp(sigma_trial .* u_std_A,
                              log_sum_exp(sigma_trial .* u_std_B, sigma_trial .* u_std_none)));
}

generated quantities {

  // #### Population parameters ####
  // sigma_location_logscale                                                    // parameter
  // sigma_scale_logscale                                                       // parameter
  // u_location                                                                 // parameter

  // #### Individual parameters ####
  // sigma_subject                                                              // transformed parameters
  // u_std_subject                                                              // transformed parameters; = joint u_subject_per_session / sigma_subject_per_session
  // u_std_sym_subject                                                          // in R: u_std_subject[, 1:n_items]
  // u_std_tau_subject                                                          // in R: u_std_subject[, none_index]

  // utilities after sigma, on the logit scale of the choice rule; comparable with the joint model's u_subject_per_session
  matrix[n_subjects, n_utilities] u_subject;
  for (i in 1:n_subjects) {
    u_subject[i] = sigma_subject[i] * u_std_subject[i];
  }
}
