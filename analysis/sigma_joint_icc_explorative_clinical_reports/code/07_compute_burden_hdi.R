#### 90% HDI ON EACH SYMPTOM'S BURDEN ####
# reads:  analysis/sigma_joint_icc/artifacts/draws_individual.rds, subject_lookup.csv;
#         artifacts/report_items.rds, artifacts/report_selection.csv
# writes: artifacts/report_item_hdi.rds, output/07_burden_hdi.csv
#
# Researcher's request, 2026-12-08: a gentle 90% HDI from the posterior on the symptom panels (step 11).
# Per draw, burden_k = (u_k - tau) / sigma, the quantity step 03 plots as a ratio of medians. The HDI is the
# shortest single interval holding hdi_width of the 1000 thinned draws (one interval, also if the density has
# two humps). Panel A shows z = (burden - mean) / SD with this symptom's population mean and SD (step 03), a
# rising straight-line map, so its HDI is the burden HDI mapped the same way.

hdi_interval <- function(x, width) {
  x    <- sort(as.numeric(x))                                  # as.numeric drops the draw labels
  n_in <- ceiling(width * length(x))                           # draws inside the interval
  gaps <- x[n_in:length(x)] - x[seq_len(length(x) - n_in + 1)]  # width of every window of n_in sorted draws
  i    <- which.min(gaps)
  c(lower = x[i], upper = x[i + n_in - 1])
}

df_selection      <- read_csv(file.path(artifacts_dir, "report_selection.csv"), show_col_types = FALSE)
df_subject_lookup <- read_csv(subject_lookup_path, show_col_types = FALSE)
df_report_items   <- readRDS(file.path(artifacts_dir, "report_items.rds"))
draws             <- unclass(as_draws_matrix(readRDS(draws_individual_path)))  # plain matrix, draws x variables
session_index     <- match(report_session, c("time1", "time2"))                # j in the .stan

# This symptom's population mean and SD of the burden in the report session: the norm of panel A (step 03)
df_norm <- df_report_items |>
  group_by(item_number) |>
  summarise(norm_mean = mean(burden), norm_sd = sd(burden), .groups = "drop")

hdi_one_person <- function(id) {
  s      <- df_subject_lookup$subject[df_subject_lookup$prolific_id == id]
  sigma  <- draws[, sprintf("sigma_subject_per_session[%d,%d]", s, session_index)]
  u      <- draws[, sprintf("u_subject_per_session[%d,%d,%d]", s, session_index, 1:(n_items + 1))]
  burden <- (u[, 1:n_items] - u[, n_items + 1]) / as.vector(sigma)   # None is utility 16
  intervals <- t(apply(burden, 2, hdi_interval, width = hdi_width))  # one row per symptom
  tibble(prolific_id = id, item_number = 1:n_items,
         burden_lower = intervals[, "lower"], burden_upper = intervals[, "upper"])
}

df_hdi <- map(df_selection$prolific_id, hdi_one_person) |>
  list_rbind() |>
  left_join(df_norm, by = "item_number") |>
  mutate(z_lower = (burden_lower - norm_mean) / norm_sd,
         z_upper = (burden_upper - norm_mean) / norm_sd) |>
  select(prolific_id, item_number, burden_lower, burden_upper, z_lower, z_upper)

# Check: the plotted burden (ratio of posterior medians) lies inside its own interval. A wrong participant
# mapping would put it outside.
df_check <- df_hdi |>
  left_join(select(df_report_items, prolific_id, item_number, burden), by = c("prolific_id", "item_number"))
stopifnot(nrow(df_hdi) == nrow(df_selection) * n_items, !anyNA(df_hdi),
          all(df_check$burden >= df_check$burden_lower & df_check$burden <= df_check$burden_upper))

saveRDS(df_hdi, file.path(artifacts_dir, "report_item_hdi.rds"))
df_check |>
  left_join(select(df_report_items, item_number, item_text) |> distinct(), by = "item_number") |>
  mutate(across(c(burden, burden_lower, burden_upper, z_lower, z_upper), \(x) round(x, 2))) |>
  select(prolific_id, item_number, item_text, burden, burden_lower, burden_upper, z_lower, z_upper) |>
  write_csv(file.path(output_dir, "07_burden_hdi.csv"))
