#### LAUNCHER: full N-recovery pipeline (excellent ICC; N = 200/400/600) ####
.args <- commandArgs(trailingOnly = FALSE)
.file_arg <- grep("^--file=", .args, value = TRUE)
.script_path <- if (length(.file_arg)) {
  normalizePath(sub("^--file=", "", .file_arg), winslash = "/", mustWork = TRUE)
} else NA_character_
.job_dir_boot <- if (!is.na(.script_path)) dirname(dirname(.script_path)) else getwd()
.artifacts_boot <- file.path(.job_dir_boot, "artifacts")
dir.create(.artifacts_boot, showWarnings = FALSE, recursive = TRUE)
.stdout_path <- file.path(.artifacts_boot, "overnight_stdout.txt")
.stderr_path <- file.path(.artifacts_boot, "overnight_stderr.txt")
.con_out <- file(.stdout_path, open = "wt")
.con_err <- file(.stderr_path, open = "wt")
sink(.con_out, type = "output", split = TRUE)
sink(.con_err, type = "message")
on.exit({
  try(sink(type = "message"), silent = TRUE)
  try(sink(type = "output"), silent = TRUE)
  try(close(.con_out), silent = TRUE)
  try(close(.con_err), silent = TRUE)
}, add = TRUE)
cat("Launcher started at ", format(Sys.time()), "\n", sep = "")
source(file.path(.job_dir_boot, "main.R"))
cat("Launcher finished at ", format(Sys.time()), "\n", sep = "")
