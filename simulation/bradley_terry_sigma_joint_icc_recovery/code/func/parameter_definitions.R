#### PARAMETER VALUE TABLES + PDF PAGE HELPERS (code/func) ####
# Name / value only (true values for the run). No "what it is" columns.

a4_portrait <- list(width = 8.27, height = 11.69)

pdf_newpage <- function() {
  grid::grid.newpage()
  grid::pushViewport(grid::viewport(width = 0.88, height = 0.90))
}

pdf_title_page <- function(run_label) {
  pdf_newpage()
  grid::grid.text("Bradley-Terry sigma joint ICC",
                  y = 0.72, gp = grid::gpar(fontsize = 22, fontface = "bold"))
  grid::grid.text("Parameter recovery simulation",
                  y = 0.64, gp = grid::gpar(fontsize = 16))
  grid::grid.text(run_label,
                  y = 0.50, gp = grid::gpar(fontsize = 13))
  grid::grid.text("Generative / fitted model: bradley_terry_sigma_joint_icc",
                  y = 0.28, gp = grid::gpar(fontsize = 10, col = "grey30"))
  grid::grid.text(format(Sys.Date(), "%d %B %Y"),
                  y = 0.12, gp = grid::gpar(fontsize = 10, col = "grey40"))
  grid::popViewport()
}

pdf_contents_page <- function(entries) {
  pdf_newpage()
  grid::grid.text("Contents", y = 0.95, just = "top",
                  gp = grid::gpar(fontsize = 18, fontface = "bold"))
  grid::grid.text(paste(entries, collapse = "\n"),
                  x = 0.05, y = 0.82, just = c("left", "top"),
                  gp = grid::gpar(fontsize = 12, lineheight = 1.45))
  grid::popViewport()
}

pdf_section_title <- function(title, subtitle = NULL) {
  pdf_newpage()
  grid::grid.text(title, y = 0.55,
                  gp = grid::gpar(fontsize = 20, fontface = "bold"))
  if (!is.null(subtitle)) {
    grid::grid.text(subtitle, y = 0.42,
                    gp = grid::gpar(fontsize = 12, col = "grey30"))
  }
  grid::popViewport()
}

ttheme_compact <- function(base_size = 8) {
  gridExtra::ttheme_minimal(
    base_size = base_size,
    padding = grid::unit(c(2, 2), "mm"),
    core = list(fg_params = list(hjust = 0, x = 0.02),
                bg_params = list(fill = c("white", "grey96"))),
    colhead = list(fg_params = list(fontface = "bold", hjust = 0, x = 0.02),
                   bg_params = list(fill = "grey88"))
  )
}

pdf_simple_table_page <- function(caption, df, note = NULL) {
  pdf_newpage()
  grid::grid.text(caption, x = 0.0, y = 0.99, just = c("left", "top"),
                  gp = grid::gpar(fontsize = 13, fontface = "bold"))
  y_top <- 0.94
  if (!is.null(note)) {
    grid::grid.text(paste(strwrap(note, 110), collapse = "\n"),
                    x = 0.0, y = y_top, just = c("left", "top"),
                    gp = grid::gpar(fontsize = 7.5, col = "grey30"))
    y_top <- 0.90
  }
  ncols <- ncol(df)
  base  <- if (ncols > 8) 5.5 else 8
  # First column (Quantity) a bit wider when many utility columns
  widths <- if (ncols == 2) {
    c(0.55, 0.45)
  } else if (ncols > 8) {
    c(0.14, rep(0.86 / (ncols - 1), ncols - 1))
  } else {
    rep(1 / ncols, ncols)
  }
  tg <- gridExtra::tableGrob(df, rows = NULL, theme = ttheme_compact(base),
                             widths = grid::unit(widths, "npc"))
  grid::pushViewport(grid::viewport(y = y_top, height = y_top - 0.02, just = "top", width = 1))
  grid::grid.draw(tg)
  grid::popViewport()
  grid::popViewport()
}

pdf_figure_page <- function(title, plot_obj) {
  pdf_newpage()
  grid::grid.text(title, x = 0.0, y = 0.99, just = c("left", "top"),
                  gp = grid::gpar(fontsize = 12, fontface = "bold"))
  print(plot_obj, vp = grid::viewport(y = 0.46, height = 0.88, width = 1))
  grid::popViewport()
}

pdf_png_page <- function(title, png_path) {
  pdf_newpage()
  grid::grid.text(title, x = 0.0, y = 0.99, just = c("left", "top"),
                  gp = grid::gpar(fontsize = 12, fontface = "bold"))
  img <- png::readPNG(png_path)
  asp <- ncol(img) / nrow(img)
  box_w <- 0.96
  box_h <- 0.86
  if (asp > box_w / box_h) {
    w <- box_w
    h <- box_w / asp
  } else {
    h <- box_h
    w <- box_h * asp
  }
  grid::grid.raster(img, y = 0.46, width = w, height = h)
  grid::popViewport()
}

# Setup + free vs derived tables (scalars and utilities). After step 01 alone.
population_tables <- function(run_name) {
  pop <- readRDS(file.path(artifacts_dir, run_name, "true_population.rds"))

  sigma_mid <- exp(pop$sigma_location_logscale)
  sigma_session <- exp(
    pop$sigma_location_logscale +
      pop$sigma_session_effect_logscale * session_effect_coding
  )
  sigma_icc_agreement <- pop$sigma_icc_consistency * pop$sigma_scale_logscale^2 /
    (pop$sigma_scale_logscale^2 + pop$sigma_session_effect_logscale^2 / 2)
  u_sym_icc_agreement <- pop$u_sym_icc_consistency /
    (1 + mean(pop$u_session_effect[1:n_items]^2) / 2)
  u_tau_icc_agreement <- pop$u_tau_icc_consistency /
    (1 + pop$u_session_effect[none_index]^2 / 2)

  fmt <- function(x) format(round(x, 2), nsmall = 2, scientific = FALSE, trim = TRUE)

  u_div_s1 <- pop$u_location + session_effect_coding[1] * pop$u_session_effect
  u_div_s2 <- pop$u_location + session_effect_coding[2] * pop$u_session_effect
  util_names <- c(sprintf("item %d", seq_len(n_items)), "tau (None)")

  n_subjects_run <- if (exists("n_subjects_runs")) {
    as.integer(n_subjects_runs[[run_name]])
  } else {
    as.integer(n_subjects)
  }
  icc_label <- if (exists("consistency_icc")) {
    sprintf("excellent (%.2f)", consistency_icc)
  } else {
    as.character(consistency_labels[match(run_name, run_names)])
  }

  setup <- tibble::tibble(
    Name = c(
      "n_subjects", "n_sessions", "n_items", "n_utilities", "n_trials",
      "session_effect_coding",
      "u_scale (fixed)",
      "u_sym_location_spread", "u_tau_location", "u_session_effect_spread",
      "consistency ICC",
      "n_chains", "n_warmup", "n_sampling", "init", "parallel_chains"
    ),
    Value = c(
      as.character(n_subjects_run), as.character(n_sessions), as.character(n_items),
      as.character(n_utilities), as.character(n_trials),
      "-1/2, +1/2",
      fmt(pop$u_scale),
      fmt(u_sym_location_spread), fmt(u_tau_location), fmt(u_session_effect_spread),
      icc_label,
      as.character(n_chains), as.character(n_warmup), as.character(n_sampling),
      "0.5", as.character(n_chains)
    )
  )

  # Compact vector as one cell: items 1-15, then tau
  fmt_vec <- function(x) {
    paste0(paste(fmt(x[seq_len(n_items)]), collapse = ", "),
           "; tau = ", fmt(x[none_index]))
  }

  free_scalars <- tibble::tibble(
    Name = c(
      "sigma_location_logscale", "sigma_scale_logscale", "sigma_session_effect_logscale",
      "sigma_icc_consistency",
      "u_sym_icc_consistency", "u_tau_icc_consistency",
      "u_location (items 1-15; tau)",
      "u_session_effect (items 1-15; tau)"
    ),
    Value = c(
      fmt(pop$sigma_location_logscale), fmt(pop$sigma_scale_logscale),
      fmt(pop$sigma_session_effect_logscale),
      fmt(pop$sigma_icc_consistency),
      fmt(pop$u_sym_icc_consistency), fmt(pop$u_tau_icc_consistency),
      fmt_vec(pop$u_location),
      fmt_vec(pop$u_session_effect)
    )
  )

  derived_sigma <- tibble::tibble(
    Name = c("sigma_mid", "sigma_session[1]", "sigma_session[2]"),
    Value = fmt(c(sigma_mid, sigma_session[1], sigma_session[2]))
  )

  derived_icc <- tibble::tibble(
    Name = c("sigma_icc_agreement", "u_sym_icc_agreement", "u_tau_icc_agreement"),
    Value = fmt(c(sigma_icc_agreement, u_sym_icc_agreement, u_tau_icc_agreement))
  )

  # Transposed: rows = scaled readings; columns = utilities (items + tau)
  util_mat <- rbind(
    fmt(sigma_mid * pop$u_location),
    fmt(sigma_session[1] * u_div_s1),
    fmt(sigma_session[2] * u_div_s2)
  )
  colnames(util_mat) <- util_names
  derived_utilities <- dplyr::bind_cols(
    tibble::tibble(Quantity = c("Value scaled", "Value scaled session 1", "Value scaled session 2")),
    tibble::as_tibble(util_mat)
  )

  list(
    setup             = setup,
    free_scalars      = free_scalars,
    derived_sigma     = derived_sigma,
    derived_icc       = derived_icc,
    derived_utilities = derived_utilities
  )
}

df_to_md_table <- function(df) {
  hdr <- paste0("| ", paste(names(df), collapse = " | "), " |")
  sep <- paste0("| ", paste(rep("---", ncol(df)), collapse = " | "), " |")
  rows <- apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |"))
  paste(c(hdr, sep, rows), collapse = "\n")
}
