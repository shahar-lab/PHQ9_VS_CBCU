#### COMPILE RECOVERY PDF ####
# reads:  artifacts/figure_1.rds ... figure_4.rds · writes: artifacts/17_recovery_figures.pdf (one figure per page, vector)

pdf(file.path(artifacts_dir, "17_recovery_figures.pdf"), width = 12, height = 10, onefile = TRUE)
for (figure_number in 1:4) {
  print(readRDS(file.path(artifacts_dir, sprintf("figure_%d.rds", figure_number))))
}
dev.off()
