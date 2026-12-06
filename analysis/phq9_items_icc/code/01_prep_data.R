#### PREPARE PHQ-9 ITEM DATA ####
# reads: data/processed/phq.csv, data/processed/cbcu.csv · writes: artifacts/df_phq9_items.rds
#
# One row per participant x session x item. Ratings are centred (not scaled) within
# participant x session, so a participant intercept and a participant x session term
# would have variance exactly zero: neither is in the model. Flat profiles (all 9
# ratings equal) are kept; after centring they are all zeros.

df_phq  <- read_csv(file.path(data_path, "phq.csv"), show_col_types = FALSE)
df_cbcu <- read_csv(file.path(data_path, "cbcu.csv"), show_col_types = FALSE)

# Participants in the joint CBCU fit: everyone in cbcu.csv, all with both sessions
ids_cbcu <- df_cbcu |> distinct(prolific_id, time) |> count(prolific_id) |> filter(n == n_sessions) |> pull(prolific_id)
stopifnot(length(ids_cbcu) == n_distinct(df_cbcu$prolific_id))

# Of those, everyone with PHQ-9 at both sessions
ids_phq_both <- df_phq |>
  filter(time %in% session_names) |>
  distinct(prolific_id, time) |>
  count(prolific_id) |>
  filter(n == n_sessions) |>
  pull(prolific_id)
ids_sample <- intersect(ids_cbcu, ids_phq_both)

message("CBCU participants: ", length(ids_cbcu),
        " | with PHQ-9 at both sessions: ", length(ids_sample),
        " | CBCU participants without both PHQ-9: ", length(setdiff(ids_cbcu, ids_sample)))

df <- df_phq |>
  filter(prolific_id %in% ids_sample, time %in% session_names) |>
  select(participant = prolific_id, occasion = time, phq9_1:phq9_9) |>
  pivot_longer(phq9_1:phq9_9, names_to = "item", names_prefix = "phq9_", values_to = "rating_raw") |>
  mutate(item = factor(as.integer(item))) |>
  group_by(participant, occasion) |>
  mutate(rating = rating_raw - mean(rating_raw)) |>
  ungroup() |>
  arrange(occasion, participant, item)

# One PHQ-9 per participant x session, no missing ratings
stopifnot(nrow(df) == length(ids_sample) * n_sessions * 9, !anyNA(df$rating_raw))

# Check: mean 0 in every participant x session; count flat profiles
df |>
  group_by(participant, occasion) |>
  summarise(m = mean(rating), flat = all(rating == 0), .groups = "drop") |>
  summarise(n_cells = n(), max_abs_mean = max(abs(m)), n_flat_profiles = sum(flat)) |>
  print()

saveRDS(df, file.path(artifacts_dir, "df_phq9_items.rds"))
