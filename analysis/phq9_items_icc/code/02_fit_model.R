#### FIT THE PHQ-9 ITEM-PROFILE ICC MODEL ####
# reads: artifacts/df_phq9_items.rds · writes: artifacts/fit_phq9_items_icc.rds
#
#   rating_pok = b_0 + a_k + c_pk + d_ok + e_pok
#   a_k   ~ Normal(0, sd_item^2)               item
#   c_pk  ~ Normal(0, sd_participant:item^2)   participant x item (stable symptom profile)
#   d_ok  ~ Normal(0, sd_occasion:item^2)      occasion x item (an item shifts for everyone)
#   e_pok ~ Normal(0, sigma^2)                 residual (participant x occasion x item)

df <- readRDS(file.path(artifacts_dir, "df_phq9_items.rds"))

# Centred rating scale (within-person SD about 0.7). brms bounds sd and sigma at 0,
# so normal(0, 1) on them is a half-normal.
priors_phq9_items_icc <- c(
  set_prior("normal(0, 1)", class = "Intercept"),                       # b_0
  set_prior("normal(0, 1)", class = "sd", group = "item"),              # sd_item
  set_prior("normal(0, 1)", class = "sd", group = "participant:item"),  # sd_participant:item
  set_prior("normal(0, 1)", class = "sd", group = "occasion:item"),     # sd_occasion:item
  set_prior("normal(0, 1)", class = "sigma")                            # sigma (residual)
)

fit <- brm(
  rating ~ 1 + (1 | item) + (1 | participant:item) + (1 | occasion:item),
  data    = df,
  family  = gaussian(),
  prior   = priors_phq9_items_icc,
  chains  = n_chains,
  cores   = n_chains,
  iter    = n_iter,
  warmup  = n_warmup,
  control = list(adapt_delta = adapt_delta),
  seed    = fit_seed,
  backend = "cmdstanr"
)

saveRDS(fit, file.path(artifacts_dir, "fit_phq9_items_icc.rds"))
