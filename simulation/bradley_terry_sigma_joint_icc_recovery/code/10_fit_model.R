#### FIT MODEL (ONE JOINT FIT PER RUN) ####
# reads:  artifacts/<run>/stan_data.rds, simulated_data.rds, true_values.rds
# writes: artifacts/<run>/draws_population.rds (Stan population quantities, plus session
#         reporting quantities derived below), summary_individual.rds, diagnostics.rds
#
# The fit object is not saved (several GB); its draws are summarised here instead.
# sigma_session, u_sym_session and u_tau_session are not in the .stan. They are derived
# from the population draws with the same formulas as step 05.
# Clinical read-outs are not in the .stan either: they are computed here from each draw
# of u_subject_per_session via compute_clinical_readouts_draws() in the model .R.

model <- cmdstan_model(file.path(models_dir, fitted_model, paste0(fitted_model, ".stan")))

# What the .stan actually exposes. Session locations are added in R after the fit.
population_variables_stan <- c(
  "sigma_location_logscale", "sigma_scale_logscale", "sigma_session_effect_logscale",
  "sigma_icc_consistency", "sigma_icc_agreement",
  "u_location", "u_session_effect",
  "u_sym_icc_consistency", "u_sym_icc_agreement",
  "u_tau_icc_consistency", "u_tau_icc_agreement"
)

# u_tau_subject_per_session is a slice of u_subject_per_session (renamed below).
# Clinical names are appended after that.
individual_variables_stan <- c(
  "sigma_subject_per_session", "u_subject_per_session",
  "sigma_subject", "u_sym_subject", "u_tau_subject"
)

# Which runs to fit (defaults to all run_names if fit_run_names is unset)
if (!exists("fit_run_names")) fit_run_names <- run_names

for (run_name in fit_run_names) {
  run_dir      <- file.path(artifacts_dir, run_name)
  stan_data    <- readRDS(file.path(run_dir, "stan_data.rds"))
  df_simulated <- readRDS(file.path(run_dir, "simulated_data.rds"))
  true_values  <- readRDS(file.path(run_dir, "true_values.rds"))
  n_subjects   <- as.integer(stan_data$n_subjects)

  message("==== Fitting ", run_name, " (N = ", n_subjects, ") ====")
  # init = 0.5: initial values uniform(-0.5, 0.5) on the unconstrained scale
  fit <- model$sample(
    data            = stan_data,
    init            = 0.5,
    chains          = n_chains,
    parallel_chains = n_chains,
    iter_warmup     = n_warmup,
    iter_sampling   = n_sampling,
    refresh         = 100
  )

  draws_population <- fit$draws(population_variables_stan, format = "draws_df")

  #### Session reporting quantities (same formulas as step 05) ####

  location <- draws_population$sigma_location_logscale
  shift    <- draws_population$sigma_session_effect_logscale
  for (j in seq_len(n_sessions)) {
    sigma_j <- exp(location + shift * session_effect_coding[j])
    draws_population[[sprintf("sigma_session[%d]", j)]] <- sigma_j
    for (k in seq_len(n_items)) {
      draws_population[[sprintf("u_sym_session[%d,%d]", j, k)]] <- sigma_j * (
        draws_population[[sprintf("u_location[%d]", k)]] +
          draws_population[[sprintf("u_session_effect[%d]", k)]] * session_effect_coding[j]
      )
    }
    draws_population[[sprintf("u_tau_session[%d]", j)]] <- sigma_j * (
      draws_population[[sprintf("u_location[%d]", none_index)]] +
        draws_population[[sprintf("u_session_effect[%d]", none_index)]] * session_effect_coding[j]
    )
  }
  draws_population <- posterior::as_draws_df(draws_population)

  missing_population <- setdiff(
    true_values$variable[true_values$level == "population"],
    names(draws_population)
  )
  if (length(missing_population) > 0) {
    stop("Population draws missing ", length(missing_population),
         " quantities, e.g. ", paste(head(missing_population, 5), collapse = ", "))
  }

  # ~quantile(...) gives the 2.5% and 97.5% columns
  summary_individual_stan <- fit$summary(
    individual_variables_stan,
    median   = median,
    sd       = sd,
    ~quantile(.x, probs = c(0.025, 0.975)),
    rhat     = posterior::rhat,
    ess_bulk = posterior::ess_bulk
  )

  # None utility per subject per session = u_subject_per_session[i, j, none_index]
  tau_pattern <- paste0(
    "^u_subject_per_session\\[\\s*(\\d+)\\s*,\\s*(\\d+)\\s*,\\s*", none_index, "\\s*\\]$"
  )
  summary_u_tau_subject_per_session <- summary_individual_stan |>
    filter(str_detect(variable, tau_pattern)) |>
    mutate(variable = str_replace(variable, tau_pattern, "u_tau_subject_per_session[\\1,\\2]"))
  stopifnot(nrow(summary_u_tau_subject_per_session) == n_subjects * n_sessions)

  # Save Stan population/individual early so a clinical failure does not discard the fit
  summary_population <- summarise_draws(
    draws_population,
    rhat     = posterior::rhat,
    ess_bulk = posterior::ess_bulk,
    ess_tail = posterior::ess_tail
  )
  time_total   <- fit$time()$total
  time_seconds <- if (is.data.frame(time_total)) time_total$total[[1]] else as.numeric(time_total)
  saveRDS(draws_population, file.path(run_dir, "draws_population.rds"))
  saveRDS(bind_rows(summary_individual_stan, summary_u_tau_subject_per_session),
          file.path(run_dir, "summary_individual_stan_only.rds"))

  #### Clinical read-outs from posterior draws of u_subject_per_session ####

  draws_u <- fit$draws("u_subject_per_session", format = "draws_df")
  u_cols  <- setdiff(names(draws_u), c(".chain", ".iteration", ".draw"))

  # Thin clinical draws (ASSUMED[keep every 4th]): recovery medians/intervals stay usable,
  # and the subject×trial clinical loop finishes inside the overnight window.
  clinical_thin <- 4L
  keep_rows <- seq(1L, nrow(draws_u), by = clinical_thin)
  draws_u <- draws_u[keep_rows, , drop = FALSE]
  message("Clinical read-outs from ", nrow(draws_u), " thinned draws (every ",
          clinical_thin, "th)")

  u_index <- str_match(u_cols, "\\[\\s*(\\d+)\\s*,\\s*(\\d+)\\s*,\\s*(\\d+)\\s*\\]")
  if (anyNA(u_index[, 1])) {
    stop("Could not parse u_subject_per_session draw names, e.g. ",
         u_cols[which(is.na(u_index[, 1]))[1]])
  }
  u_i <- as.integer(u_index[, 2])
  u_j <- as.integer(u_index[, 3])
  u_k <- as.integer(u_index[, 4])
  n_draws <- nrow(draws_u)

  u_array <- array(NA_real_, dim = c(n_draws, n_subjects, n_sessions, n_utilities))
  u_mat   <- as.matrix(draws_u[, u_cols])
  for (col in seq_along(u_cols)) {
    u_array[, u_i[col], u_j[col], u_k[col]] <- u_mat[, col]
  }
  stopifnot(!anyNA(u_array))
  rm(draws_u, u_mat)
  gc()

  clinical_matrix <- compute_clinical_readouts_draws(u_array, df_simulated, n_items)
  rm(u_array)
  gc()

  # Summarise the clinical matrix directly (avoids a ~20k-column draws_df).
  # rhat / ess are left NA here; Stan individual quantities carry diagnostics.
  message("Summarising ", ncol(clinical_matrix), " clinical quantities from ",
          nrow(clinical_matrix), " draws …")
  clinical_matrix[!is.finite(clinical_matrix)] <- NA_real_
  col_quantile <- function(x) {
    if (all(is.na(x))) return(c(`2.5%` = NA_real_, `50%` = NA_real_, `97.5%` = NA_real_))
    stats::quantile(x, probs = c(0.025, 0.5, 0.975), na.rm = TRUE, names = TRUE)
  }
  clinical_q <- apply(clinical_matrix, 2, col_quantile)
  summary_clinical <- tibble(
    variable   = colnames(clinical_matrix),
    median     = clinical_q[2, ],
    sd         = apply(clinical_matrix, 2, stats::sd, na.rm = TRUE),
    `2.5%`     = clinical_q[1, ],
    `97.5%`    = clinical_q[3, ],
    rhat       = NA_real_,
    ess_bulk   = NA_real_
  )
  rm(clinical_matrix, clinical_q)
  gc()

  summary_individual <- bind_rows(
    summary_individual_stan,
    summary_u_tau_subject_per_session,
    summary_clinical
  )

  missing_individual <- setdiff(
    true_values$variable[true_values$level == "individual"],
    summary_individual$variable
  )
  if (length(missing_individual) > 0) {
    stop("Individual summary missing ", length(missing_individual),
         " quantities, e.g. ", paste(head(missing_individual, 5), collapse = ", "))
  }

  diagnostics <- list(
    sampler                 = fit$diagnostic_summary(),
    summary_population      = summary_population,
    max_rhat_individual     = max(summary_individual$rhat, na.rm = TRUE),
    min_ess_bulk_individual = min(summary_individual$ess_bulk, na.rm = TRUE),
    time_seconds            = time_seconds
  )

  print(run_name)
  print(diagnostics$sampler)
  print(summary_population, n = 10)

  saveRDS(draws_population, file.path(run_dir, "draws_population.rds"))
  saveRDS(summary_individual, file.path(run_dir, "summary_individual.rds"))
  saveRDS(diagnostics, file.path(run_dir, "diagnostics.rds"))

  rm(fit, draws_population, summary_individual, summary_individual_stan, summary_clinical)
  gc()
}
