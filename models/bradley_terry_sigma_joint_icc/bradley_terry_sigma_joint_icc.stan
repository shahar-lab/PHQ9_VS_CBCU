// MODEL: bradley_terry_sigma_joint_icc
// Fitting direction: choices in, parameters out. Both sessions in one fit; the ICCs are parameters.
//
// i = subject, j = session, k = utility (1-15 symptoms, 16 = None), t = trial.
// sigma: population parameters on the log scale.
// u: population parameters describe the utility before it is multiplied by sigma.

data {
  int<lower=1>          n_subjects;
  int<lower=2, upper=2> n_sessions;                                             // the -1/2, +1/2 coding needs two sessions
  int<lower=2>          n_items;                                                // symptoms, without None
  int<lower=1>          n_trials_total;                                         // all trials

  array[n_trials_total] int<lower=1, upper=n_subjects> subject;
  array[n_trials_total] int<lower=1, upper=n_sessions> session;
  array[n_trials_total] int<lower=1, upper=n_items>    offer_A;
  array[n_trials_total] int<lower=1, upper=n_items>    offer_B;
  array[n_trials_total] int<lower=1, upper=3>          choice;                  // 1 = A, 2 = B, 3 = None
}

transformed data {
  // counts and constants
  int        n_utilities          = n_items + 1;                                // symptoms + None
  int        none_index           = n_utilities;                                // None is the last utility
  vector[2]  session_effect_coding = [-0.5, 0.5]';                              // location = session midpoint
  real       u_scale               = 1;                                         // fixed for identification
  real       sum_to_zero_rescale   = sqrt(n_utilities / (n_utilities - 1.0));   // rescales centred values to SD 1
}

parameters {
  // sigma: population (log scale)
  real                   sigma_location_logscale;                               // mean log sigma
  real<lower=0>          sigma_scale_logscale;                                  // SD of the random effects, combined
  real                   sigma_session_effect_logscale;                         // session 2 - session 1
  real<lower=0, upper=1> sigma_icc_consistency;

  // utilities: population
  sum_to_zero_vector[n_utilities] u_location;
  sum_to_zero_vector[n_utilities] u_session_effect;                             // session 2 - session 1
  real<lower=0, upper=1>          u_sym_icc_consistency;                        // shared by the 15 symptoms (Hypothesis 1)
  real<lower=0, upper=1>          u_tau_icc_consistency;                        // None

  // individual z-scores
  vector[n_subjects]                                sigma_subject_z;            // per subject, same in both sessions
  matrix[n_subjects, n_sessions]                    sigma_error_z;              // per subject per session
  matrix[n_subjects, n_utilities]                   u_subject_z;                // per subject, same in both sessions
  array[n_subjects] matrix[n_sessions, n_utilities] u_error_z;                  // per subject per session
}

transformed parameters {

  vector[n_utilities] u_icc_consistency_per_utility = append_row(rep_vector(u_sym_icc_consistency, n_items),
                                                                            u_tau_icc_consistency);          // ICCs for the 15 symptoms and None
  matrix<lower=0>[n_subjects, n_sessions]           sigma_subject_per_session;                               // sigma for the current subject in the current session
  array[n_subjects] matrix[n_sessions, n_utilities] u_subject_per_session;                                   // utilities for the current subject in the current session

  // parameters per each subject and each session

  for (i in 1:n_subjects) {
    for (j in 1:n_sessions) {
      row_vector[n_utilities] u_subject_per_session_z;

      // sigma for the current subject in the current session
      sigma_subject_per_session[i, j] = exp(
                                            sigma_location_logscale             // fixed: intercept
                                          + sigma_session_effect_logscale * session_effect_coding[j]  // fixed: session
                                          + sigma_scale_logscale * sqrt(sigma_icc_consistency)     * sigma_subject_z[i]  // random: subject
                                          + sigma_scale_logscale * sqrt(1 - sigma_icc_consistency) * sigma_error_z[i, j] );  // random: subject x session

      // utilities for the current subject in the current session
      u_subject_per_session_z         =     sqrt(u_icc_consistency_per_utility')     .* u_subject_z[i]  // random: subject
                                          + sqrt(1 - u_icc_consistency_per_utility') .* u_error_z[i, j];  // random: subject x session
      u_subject_per_session[i, j]     = sigma_subject_per_session[i, j] * (
                                            u_location'                         // fixed: intercept
                                          + u_session_effect' * session_effect_coding[j]  // fixed: session
                                          + u_scale * sum_to_zero_rescale
                                            * (u_subject_per_session_z - mean(u_subject_per_session_z)) );  // random: both, centred
    }
  }
}

model {
  vector[n_trials_total] u_A;
  vector[n_trials_total] u_B;
  vector[n_trials_total] u_none;
  vector[n_trials_total] u_chosen;

  // priors: population
  sigma_location_logscale  ~ normal(1.6, 0.75);                                 // median sigma ~ exp(1.6) = 5
  sigma_scale_logscale     ~ normal(0, 1);                                      // half-normal (lower = 0)
  sigma_session_effect_logscale ~ normal(0, 0.5);
  sigma_icc_consistency    ~ beta(1, 1);
  u_location               ~ normal(0, 1 * sum_to_zero_rescale);                // SD 1 per utility
  u_session_effect         ~ normal(0, 0.5 * sum_to_zero_rescale);              // SD 0.5 per utility
  u_sym_icc_consistency    ~ beta(1, 1);
  u_tau_icc_consistency    ~ beta(1, 1);

  // individual z-scores
  sigma_subject_z          ~ std_normal();
  to_vector(sigma_error_z) ~ std_normal();
  to_vector(u_subject_z)   ~ std_normal();
  for (i in 1:n_subjects) {
    to_vector(u_error_z[i]) ~ std_normal();
  }

  // choose: softmax over u[A], u[B], u[None]
  // log P(choice) = u_chosen - log(exp(u_A) + exp(u_B) + exp(u_none)); same as categorical_logit, vectorised
  for (t in 1:n_trials_total) {
    u_A[t]    = u_subject_per_session[subject[t], session[t], offer_A[t]];
    u_B[t]    = u_subject_per_session[subject[t], session[t], offer_B[t]];
    u_none[t] = u_subject_per_session[subject[t], session[t], none_index];
    if (choice[t] == 1)      u_chosen[t] = u_A[t];
    else if (choice[t] == 2) u_chosen[t] = u_B[t];
    else                     u_chosen[t] = u_none[t];
  }
  target += sum(u_chosen) - sum(log_sum_exp(u_A, log_sum_exp(u_B, u_none)));
}

generated quantities {

  // #### Consistency ICCs #### (already computed in Transformed Parameters)
  // sigma_icc_consistency
  // u_sym_icc_consistency
  // u_tau_icc_consistency

  // #### Agreement ICCs ####
  real sigma_icc_agreement = sigma_icc_consistency * square(sigma_scale_logscale)
                             / (square(sigma_scale_logscale) + square(sigma_session_effect_logscale) / 2);
  real u_sym_icc_agreement = u_sym_icc_consistency / (1 + mean(square(u_session_effect[1:n_items])) / 2);  // eq. [2]
  real u_tau_icc_agreement = u_tau_icc_consistency / (1 + square(u_session_effect[none_index]) / 2);

  // #### Population parameters ####
  // sigma_location_logscale                                                      // parameter
  // sigma_scale_logscale                                                         // parameter
  // sigma_session_effect_logscale                                                // parameter
  // u_location                                                                   // parameter
  // u_session_effect                                                             // parameter
  // u_scale                                                                      // fixed at 1


  // #### Individual parameters ####
  // sigma_subject_per_session                                                    // transformed parameters
  // u_subject_per_session                                                        // transformed parameters
  // u_sym_subject_per_session                                                    // in R: u_subject_per_session[,, 1:n_items]
  // u_tau_subject_per_session                                                    // in R: u_subject_per_session[,, none_index]
  vector[n_subjects]          sigma_subject;                                      // session part = 0, session midpoint
  matrix[n_subjects, n_items] u_sym_subject;                                      // session part = 0; the 15 symptoms
  vector[n_subjects]          u_tau_subject;                                      // session part = 0; None
  for (i in 1:n_subjects) {
    row_vector[n_utilities] u_subject_weighted_z = sqrt(u_icc_consistency_per_utility') .* u_subject_z[i];
    row_vector[n_utilities] u_subject_centred    = u_scale * sum_to_zero_rescale
                                                   * (u_subject_weighted_z - mean(u_subject_weighted_z));
    sigma_subject[i] = exp(
                           sigma_location_logscale                              // fixed: intercept
                         + sigma_scale_logscale * sqrt(sigma_icc_consistency) * sigma_subject_z[i] );  // random: subject
    u_sym_subject[i] = sigma_subject[i] * (
                           u_location[1:n_items]'                               // fixed: intercept
                         + u_subject_centred[1:n_items] );                      // random: subject, centred
    u_tau_subject[i] = sigma_subject[i] * (
                           u_location[none_index]                               // fixed: intercept
                         + u_subject_centred[none_index] );                     // random: subject, centred
  }

  // ** Clinical read-outs ** (in R from u_subject_per_session)
  // u_subject_per_session_sd
  // choice_prediction
  // choice_prediction_symptoms
  // u_sym_overall_probability
  // u_sym_pairwise_probability
  // u_tau_none_probability
  // u_sym_above_tau_count
}
