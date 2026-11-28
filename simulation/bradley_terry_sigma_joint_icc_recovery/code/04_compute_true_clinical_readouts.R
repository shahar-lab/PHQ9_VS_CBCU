#### COMPUTE TRUE CLINICAL READ-OUTS ####
# reads:  artifacts/<run>/true_subject_session.rds, simulated_data.rds · writes: artifacts/<run>/true_clinical.rds
#
# Clinical read-outs (consistency, utility, burden) from the true utilities, via
# compute_clinical_readouts() in the model .R — same formulas used on posterior draws in step 07.

for (run_index in seq_along(run_names)) {
  run_dir               <- file.path(artifacts_dir, run_names[run_index])
  u_subject_per_session <- readRDS(file.path(run_dir, "true_subject_session.rds"))$u_subject_per_session
  df_simulated          <- readRDS(file.path(run_dir, "simulated_data.rds"))

  true_clinical <- compute_clinical_readouts(
    u_subject_per_session = u_subject_per_session,
    df_trials             = df_simulated,
    n_items               = n_items
  )
  saveRDS(true_clinical, file.path(run_dir, "true_clinical.rds"))
}
