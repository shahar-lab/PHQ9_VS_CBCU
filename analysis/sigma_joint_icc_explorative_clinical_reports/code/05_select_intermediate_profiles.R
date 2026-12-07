#### SELECT PROFILES BETWEEN 0 AND 15 NOTICEABLE SYMPTOMS ####
# reads:  artifacts/report_participants.rds, artifacts/report_items.rds, artifacts/report_selection_contrasts.csv
# writes: artifacts/report_selection.csv (the four contrasts from step 04, then the profiles added here)
#
# 1. Few but pronounced: few_noticeable_range noticeable symptoms, highest mean burden among them.
# 2. One themed profile per entry of symptom_clusters (main.R): some symptoms noticeable
#    (some_noticeable_range), and the top-k burden symptoms all in the cluster (k = 3, or the
#    cluster's size if smaller). Among those, the largest gap between the cluster's mean burden
#    and the mean burden of the other symptoms. If nobody qualifies, the top symptom alone must be in the cluster.
# ASSUMED[readable profiles]: consistency Moderate or better, so the symptom order can be read.

df_report_participants <- readRDS(file.path(artifacts_dir, "report_participants.rds"))
df_report_items        <- readRDS(file.path(artifacts_dir, "report_items.rds"))
df_contrasts           <- read_csv(file.path(artifacts_dir, "report_selection_contrasts.csv"), show_col_types = FALSE)

pool <- df_report_participants |>
  filter(!prolific_id %in% df_contrasts$prolific_id,
         consistency_tier %in% c("Very high", "High", "Moderate"))

# 1. Few but pronounced
df_few <- df_report_items |>
  filter(active) |>
  group_by(prolific_id) |>
  summarise(mean_active_burden = mean(burden), .groups = "drop")
few <- pool |>
  filter(n_active %in% few_noticeable_range) |>
  left_join(df_few, by = "prolific_id") |>
  slice_max(mean_active_burden, n = 1, with_ties = FALSE) |>
  mutate(role = sprintf("Few but pronounced symptoms (%d noticeable)", n_active))
stopifnot(nrow(few) == 1)
pool <- filter(pool, prolific_id != few$prolific_id)

# 2. Themed profiles: how much each participant's symptoms lead with each cluster
score_cluster <- function(cluster_items) {
  k <- min(3, length(cluster_items))
  df_report_items |>
    group_by(prolific_id) |>
    summarise(top_k_in_cluster = all(item_number[order(-burden)][1:k] %in% cluster_items),
              top_in_cluster   = item_number[which.max(burden)] %in% cluster_items,
              cluster_gap      = mean(burden[item_number %in% cluster_items]) -
                                 mean(burden[!item_number %in% cluster_items]), .groups = "drop")
}

df_themed <- tibble()
for (cluster_name in names(symptom_clusters)) {
  candidates <- pool |>
    filter(n_active %in% some_noticeable_range) |>
    left_join(score_cluster(symptom_clusters[[cluster_name]]), by = "prolific_id")
  qualified <- filter(candidates, top_k_in_cluster)
  role      <- paste(cluster_name, "profile")
  if (nrow(qualified) == 0) {                 # relax: only the top symptom has to be in the cluster
    qualified <- filter(candidates, top_in_cluster)
    role      <- paste(role, "(top symptom only)")
  }
  stopifnot(nrow(qualified) > 0)
  pick <- qualified |> slice_max(cluster_gap, n = 1, with_ties = FALSE) |> mutate(role = role)
  message(sprintf("%s: %d qualified; picked %s (%d noticeable, gap %.2f)",
                  cluster_name, nrow(qualified), pick$prolific_id, pick$n_active, pick$cluster_gap))
  df_themed <- bind_rows(df_themed, pick)
  pool      <- filter(pool, prolific_id != pick$prolific_id)
}

df_added     <- if (is.null(report_ids)) bind_rows(few, df_themed) else tibble()
df_selection <- bind_rows(df_contrasts, select(df_added, any_of(names(df_contrasts))))
write_csv(df_selection, file.path(artifacts_dir, "report_selection.csv"))
