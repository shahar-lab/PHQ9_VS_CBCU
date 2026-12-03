#### FIT: PHQ-9 ITEM ANSWER ~ CBCU BURDEN, PER SESSION ####
# reads:  artifacts/df_long.rds
# writes: artifacts/fit_ord_time1.rds, fit_ord_time2.rds, fit_lin_time1.rds, fit_lin_time2.rds,
#         output/02_priors_used.csv
#
# Formula (both families): phq_item ~ B_phq9 + (1 + B_phq9 | prolific_id)
#   ord: cumulative("logit") on phq_item_ord (ordered 0 < 1 < 2 < 3)   -- primary model
#   lin: gaussian on phq_item (0-3)                                     -- sensitivity check
# Priors: brms defaults (researcher's decision, 2026-12-03); no prior argument is passed.

df_long <- readRDS(file.path(artifacts_dir, "df_long.rds"))

fit_one_model <- function(model, session) {
  df_session <- filter(df_long, time == session)
  if (model == "ord") {
    model_formula <- bf(phq_item_ord ~ B_phq9 + (1 + B_phq9 | prolific_id))
    model_family  <- cumulative("logit")
  } else {
    model_formula <- bf(phq_item ~ B_phq9 + (1 + B_phq9 | prolific_id))
    model_family  <- gaussian()
  }
  message("Fitting ", model, " / ", session, ": ", nrow(df_session), " rows, ",
          n_distinct(df_session$prolific_id), " participants")
  brm(
    formula = model_formula,
    data    = df_session,
    family  = model_family,
    chains  = n_chains,
    iter    = n_iter,
    warmup  = n_warmup,
    cores   = n_cores,
    backend = "cmdstanr"
  )
}

for (row in seq_len(nrow(fit_specs))) {
  fit <- fit_one_model(fit_specs$model[row], fit_specs$time[row])
  saveRDS(fit, file.path(artifacts_dir, paste0(fit_specs$fit_name[row], ".rds")))
}

# The default priors actually used, for the record
df_priors <- map_dfr(fit_specs$fit_name, function(name) {
  fit <- readRDS(file.path(artifacts_dir, paste0(name, ".rds")))
  as_tibble(prior_summary(fit)) |> mutate(fit_name = name, .before = 1)
})
write_csv(df_priors, file.path(output_dir, "02_priors_used.csv"))
