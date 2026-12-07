#### CHOICE AUC VS SIGMA ####
# reads:  artifacts/<run>/simulated_data.rds, true_subject_session.rds
# writes: output/PNG/23_auc_vs_sigma.png, artifacts/23_auc_by_subject_session.csv
#
# One AUC per subject per session. Each trial gives three (probability, chosen) pairs:
# A, B and None, with the softmax probability from the true utilities and 1 for the
# option chosen. AUC = P(a chosen option's probability > an unchosen one's), ties = 1/2.

pal_session <- c("Session 1" = "#4477AA", "Session 2" = "#EE6677")

# Mann-Whitney AUC; no package needed
compute_auc <- function(prediction, outcome) {
  ranks   <- rank(prediction)
  n_pos   <- sum(outcome == 1)
  n_neg   <- sum(outcome == 0)
  (sum(ranks[outcome == 1]) - n_pos * (n_pos + 1) / 2) / (n_pos * n_neg)
}

df_auc <- tibble()
for (run_name in run_names) {
  run_dir              <- file.path(artifacts_dir, run_name)
  df_simulated         <- readRDS(file.path(run_dir, "simulated_data.rds"))
  true_subject_session <- readRDS(file.path(run_dir, "true_subject_session.rds"))

  # Softmax over A, B and None, then one row per option
  df_options <- df_simulated |>
    mutate(u_max  = pmax(u_A, u_B, u_none),
           norm   = exp(u_A - u_max) + exp(u_B - u_max) + exp(u_none - u_max),
           p_A    = exp(u_A - u_max) / norm,
           p_B    = exp(u_B - u_max) / norm,
           p_none = exp(u_none - u_max) / norm) |>
    select(subject, session, trial, choice, p_A, p_B, p_none) |>
    pivot_longer(c(p_A, p_B, p_none), names_to = "option", values_to = "prediction") |>
    mutate(option_code = match(option, c("p_A", "p_B", "p_none")),
           chosen      = as.integer(option_code == choice))

  df_run <- df_options |>
    group_by(subject, session) |>
    summarise(auc = compute_auc(prediction, chosen), .groups = "drop") |>
    mutate(run           = run_name,
           run_label     = consistency_labels[[run_name]],
           session_label = paste("Session", session),
           sigma         = true_subject_session$sigma_subject_per_session[cbind(subject, session)])

  df_auc <- bind_rows(df_auc, df_run)
}
df_auc$run_label <- factor(df_auc$run_label, levels = consistency_labels)

# Pearson r per run and session, printed in each panel
df_r <- df_auc |>
  group_by(run_label, session_label) |>
  summarise(r = cor(sigma, auc), .groups = "drop") |>
  group_by(run_label) |>
  summarise(label = paste(sprintf("%s [r = %.2f]", session_label, r), collapse = "\n"), .groups = "drop")

p_auc <- ggplot(df_auc, aes(x = sigma, y = auc, colour = session_label)) +
  geom_point(alpha = 0.45, size = 0.8) +
  geom_smooth(method = "loess", formula = y ~ x, se = FALSE, linewidth = 0.6) +
  geom_text(data = df_r, aes(x = Inf, y = -Inf, label = label), inherit.aes = FALSE,
            hjust = 1.05, vjust = -0.4, size = 2.4, colour = "grey30", lineheight = 0.95) +
  facet_wrap(~ run_label, nrow = 1) +
  scale_colour_manual(values = pal_session, name = NULL) +
  theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), aspect.ratio = 1, legend.position = "top") +
  labs(x = "True sigma", y = "Choice AUC (A, B, None vs chosen)",
       title = "Choice AUC from true utilities vs true sigma (loess)",
       subtitle = "One point per subject per session")

ggsave(file.path(output_png_dir, "23_auc_vs_sigma.png"),
       plot = p_auc, width = 10, height = 4.2, dpi = 300, bg = "white")
write_csv(df_auc, file.path(artifacts_dir, "23_auc_by_subject_session.csv"))
