#### RUN REPORT HELPERS (code/func) ####
# refresh_run_markdown(): output/run_<n>.md — setup, free/derived tables, figures
# compile_run_pdfs():     output/run_<n>.pdf — same content, portrait A4
# Re-source after new PNGs; PDF compile is the last step of main.R.

source(file.path(code_dir, "func", "parameter_definitions.R"))

figure_title_from_stub <- function(figure_stub) {
  switch(
    figure_stub,
    "figure_parameters_densities"                        = "True parameter densities (sigma, tau)",
    "figure_parameters_sessions"                         = "Session 1 vs session 2 (sigma, tau)",
    "figure_parameters_utilities_sessions"               = "Session 1 vs session 2 by utility",
    "figure_clinical_consistency"         = "Clinical consistency vs true sigma",
    "figure_clinical_utilities_sessions"  = "Item clinical readouts: Session 1 vs Session 2",
    "figure_clinical_burden_sessions"     = "Person-level burden: Session 1 vs Session 2",
    figure_stub
  )
}

png_title_from_file <- function(png_name) {
  if (grepl("13_population_sigma", png_name))
    return("Recovery: population sigma (location, scale, session effect)")
  if (grepl("14_icc_posteriors", png_name))
    return("Recovery: ICC posteriors (consistency and agreement)")
  if (grepl("15_icc_recovery", png_name))
    return("Recovery: ICC true vs posterior median")
  if (grepl("21_free_population", png_name))
    return("Recovery: free population parameters")
  if (grepl("21_derived_population", png_name))
    return("Recovery: derived population parameters")
  if (grepl("22_individual_subject", png_name))
    return("Recovery: subject-level sigma and utilities")
  if (grepl("16_population_u_location", png_name))
    return("Recovery: population u_location (one panel per utility)")
  if (grepl("17_individual_u_recovery", png_name))
    return("Recovery: individual utilities (true vs posterior)")
  if (grepl("18_clinical_recovery", png_name))
    return("Recovery: clinical read-outs (true vs posterior)")
  if (grepl("clinical_consistency", png_name))
    return("Clinical consistency vs true sigma")
  if (grepl("clinical_burden", png_name))
    return("Person-level burden: Session 1 vs Session 2")
  if (grepl("clinical_utilities", png_name))
    return("Item clinical readouts: Session 1 vs Session 2")
  if (grepl("utilities_sessions", png_name))  return("Session 1 vs session 2 by utility")
  if (grepl("parameters_sessions", png_name)) return("Session 1 vs session 2 (sigma, tau)")
  if (grepl("parameters_", png_name))         return("True parameter densities (sigma, tau)")
  tools::file_path_sans_ext(png_name)
}

is_clinical_png <- function(png_name) {
  # True-parameter clinical figures from steps 07–08 only (not recovery 18_*)
  grepl("^0[78]_clinical_", png_name)
}

is_parameter_png <- function(png_name) {
  grepl("parameters_", png_name) && !grepl("clinical_", png_name)
}

md_anchor <- function(title) {
  anchor <- tolower(title)
  anchor <- gsub("[^a-z0-9 -]", "", anchor)
  anchor <- gsub(" +", "-", trimws(anchor))
  anchor
}

# Collapsible section: portable HTML <details> (GitHub, browsers, Obsidian Reading view).
# Plain <strong> in <summary> + body wrapped in <div> — headings inside <summary> break Obsidian.
# open = TRUE → expanded by default
md_section <- function(title, body_lines, level = 2, open = FALSE) {
  open_attr <- if (isTRUE(open)) " open" else ""
  id        <- md_anchor(title)
  c(
    paste0('<details id="', id, '"', open_attr, ">"),
    paste0("<summary><strong>", title, "</strong></summary>"),
    "<div>",
    "",
    body_lines,
    "",
    "</div>",
    "</details>",
    ""
  )
}

# Two markdown tables side by side (HTML flex)
md_two_tables <- function(left_df, right_df, left_caption, right_caption) {
  paste(
    c(
      '<div style="display:flex; gap:1.5em; align-items:flex-start;">',
      '<div style="flex:1;">',
      "",
      paste0("**", left_caption, "**"),
      "",
      df_to_md_table(left_df),
      "",
      "</div>",
      '<div style="flex:0 0 40%;">',
      "",
      paste0("**", right_caption, "**"),
      "",
      df_to_md_table(right_df),
      "",
      "</div>",
      "</div>"
    ),
    collapse = "\n"
  )
}

pdf_free_derived_page <- function(caption, free_df, derived_df,
                                  free_label, derived_label, note = NULL) {
  pdf_newpage()
  grid::grid.text(caption, x = 0.0, y = 0.99, just = c("left", "top"),
                  gp = grid::gpar(fontsize = 13, fontface = "bold"))
  y_top <- 0.94
  if (!is.null(note)) {
    grid::grid.text(paste(strwrap(note, 110), collapse = "\n"),
                    x = 0.0, y = y_top, just = c("left", "top"),
                    gp = grid::gpar(fontsize = 7.5, col = "grey30"))
    y_top <- 0.88
  }

  # Wrap long free-parameter value cells for the PDF
  free_show <- free_df
  if ("Value" %in% names(free_show)) {
    free_show$Value <- vapply(free_show$Value, function(s) {
      paste(strwrap(s, width = 42), collapse = "\n")
    }, character(1), USE.NAMES = FALSE)
  }

  tg_free <- gridExtra::tableGrob(
    free_show, rows = NULL, theme = ttheme_compact(7),
    widths = grid::unit(c(0.38, 0.62), "npc")
  )
  tg_der <- gridExtra::tableGrob(
    derived_df, rows = NULL, theme = ttheme_compact(7.5),
    widths = grid::unit(c(0.65, 0.35), "npc")
  )

  grid::grid.text(free_label, x = 0.0, y = y_top, just = c("left", "top"),
                  gp = grid::gpar(fontsize = 9, fontface = "bold"))
  grid::grid.text(derived_label, x = 0.58, y = y_top, just = c("left", "top"),
                  gp = grid::gpar(fontsize = 9, fontface = "bold"))

  grid::pushViewport(grid::viewport(x = 0.0, y = y_top - 0.03, width = 0.56, height = 0.82,
                                    just = c("left", "top")))
  grid::grid.draw(tg_free)
  grid::popViewport()

  grid::pushViewport(grid::viewport(x = 0.58, y = y_top - 0.03, width = 0.42, height = 0.82,
                                    just = c("left", "top")))
  grid::grid.draw(tg_der)
  grid::popViewport()
  grid::popViewport()
}

# Recovery tables for one run (NULL if artifacts/recovery.rds missing this run)
recovery_tables_for_run <- function(run_name) {
  recovery_path <- file.path(artifacts_dir, "recovery.rds")
  if (!file.exists(recovery_path)) return(NULL)
  recovery <- readRDS(recovery_path) |> filter(run == run_name)
  if (nrow(recovery) == 0) return(NULL)

  clinical_params <- c(
    "u_subject_per_session_sd", "choice_prediction", "choice_prediction_max",
    "choice_prediction_symptoms", "disc_max_q1", "disc_max_median", "disc_max_q3",
    "disc_max_q4", "u_tau_none_probability", "u_sym_above_tau_count",
    "u_sym_overall_probability", "u_sym_pairwise_probability", "u_sym_offer_choice_rate"
  )

  # Indexes sort as numbers (1, 2, …, 16), not as text (1, 10, 11, …, 2).
  fmt_pop <- function(df) {
    df |>
      transmute(
        Name = variable,
        True = sprintf("%.3f", true_value),
        Median = sprintf("%.3f", median),
        `95% CI` = sprintf("[%.3f, %.3f]", lower, upper),
        Covered = ifelse(covered, "yes", "no"),
        .idx = suppressWarnings(as.integer(str_extract(variable, "(?<=\\[)\\d+")))
      )
  }
  free_names <- c(
    "sigma_location_logscale", "sigma_scale_logscale", "sigma_session_effect_logscale",
    "sigma_icc_consistency", "u_sym_icc_consistency", "u_tau_icc_consistency"
  )
  derived_names <- c("sigma_icc_agreement", "u_sym_icc_agreement", "u_tau_icc_agreement")
  pop <- recovery |> filter(level == "population")
  free_scalars <- pop |>
    filter(variable %in% free_names) |>
    fmt_pop() |>
    mutate(.ord = match(Name, free_names)) |>
    arrange(.ord) |>
    select(-.ord, -.idx)
  free_population <- pop |>
    filter(parameter == "u_location") |>
    fmt_pop() |>
    arrange(.idx) |>
    select(-.idx)
  derived <- pop |>
    filter(variable %in% derived_names) |>
    fmt_pop() |>
    mutate(.ord = match(Name, derived_names)) |>
    arrange(.ord) |>
    select(-.ord, -.idx)

  summarise_family <- function(df) {
    df |>
      group_by(parameter) |>
      summarise(
        n = n(),
        pearson_r = {
          ok <- is.finite(true_value) & is.finite(median)
          if (sum(ok) > 2 && stats::sd(true_value[ok]) > 0)
            stats::cor(true_value[ok], median[ok])
          else NA_real_
        },
        mean_bias = mean(median - true_value, na.rm = TRUE),
        coverage_95 = mean(covered, na.rm = TRUE),
        .groups = "drop"
      ) |>
      mutate(
        Parameter = parameter,
        n = as.character(n),
        `Pearson r` = ifelse(is.na(pearson_r), "—", sprintf("%.3f", pearson_r)),
        Bias = sprintf("%.3f", mean_bias),
        Coverage = sprintf("%.3f", coverage_95)
      ) |>
      select(Parameter, n, `Pearson r`, Bias, Coverage)
  }

  subject_params <- c("sigma_subject", "u_sym_subject", "u_tau_subject")
  individual <- recovery |>
    filter(level == "individual", parameter %in% subject_params) |>
    summarise_family() |>
    mutate(Parameter = factor(Parameter, levels = subject_params)) |>
    arrange(Parameter) |>
    mutate(Parameter = as.character(Parameter))

  clinical <- recovery |>
    filter(level == "individual", parameter %in% clinical_params) |>
    summarise_family()

  list(
    free_scalars = free_scalars,
    free_population = free_population,
    derived = derived,
    individual = individual,
    clinical = clinical
  )
}

refresh_run_markdown <- function(run_name) {
  run_label <- run_labels[[run_name]]
  md_path   <- file.path(output_dir, paste0(run_name, ".md"))
  pop_tbls  <- population_tables(run_name)
  recovery_tbls <- recovery_tables_for_run(run_name)

  png_files <- sort(list.files(
    output_png_dir,
    pattern = paste0("_", run_name, "\\.png$"),
    full.names = FALSE
  ))
  parameter_pngs <- png_files[vapply(png_files, is_parameter_png, logical(1))]
  clinical_pngs  <- png_files[vapply(png_files, is_clinical_png, logical(1))]
  # Preferred order: consistency → item grid → person-level burden
  clinical_order <- c(
    grep("clinical_consistency", clinical_pngs, value = TRUE),
    grep("clinical_utilities", clinical_pngs, value = TRUE),
    grep("clinical_burden", clinical_pngs, value = TRUE)
  )
  clinical_pngs <- unique(c(clinical_order, setdiff(clinical_pngs, clinical_order)))
  clinical_section_title <- "Clinical readouts association with true values"

  recovery_section_title <- "Recovery (true vs posterior)"
  contents <- c(
    paste0("1. [Setup](#", md_anchor("Setup"), ")"),
    paste0("2. [Population parameters](#", md_anchor("Population parameters"), ")"),
    if (length(parameter_pngs) > 0)
      paste0("3. [Individual parameters](#", md_anchor("Individual parameters"), ")") else NULL,
    if (length(clinical_pngs) > 0)
      paste0("4. [", clinical_section_title, "](#", md_anchor(clinical_section_title), ")") else NULL,
    if (!is.null(recovery_tbls))
      paste0(if (length(clinical_pngs) > 0) "5" else if (length(parameter_pngs) > 0) "4" else "3",
             ". [", recovery_section_title, "](#", md_anchor(recovery_section_title), ")") else NULL
  )

  setup_body <- c(
    "Study size, fixed constants, and the simulator settings used to draw the true utilities for this run.",
    "",
    df_to_md_table(pop_tbls$setup)
  )

  pop_body <- c(
    "True population parameters used to generate the data. Free parameters are estimated by the model; derived parameters are not part of the setup but follow directly from the free parameters and are meaningful for reporting.",
    "",
    "### Free parameters",
    "",
    df_to_md_table(pop_tbls$free_scalars),
    "",
    md_section("Derived", c(
      "#### Derived sigma",
      "",
      df_to_md_table(pop_tbls$derived_sigma),
      "",
      "#### Derived ICC agreement",
      "",
      df_to_md_table(pop_tbls$derived_icc),
      "",
      "#### Derived utilities",
      "",
      "Scaled readings (rows = quantity; columns = utility).",
      "",
      df_to_md_table(pop_tbls$derived_utilities)
    ), level = 3, open = FALSE)
  )

  figure_block <- function(png_names, intro) {
    body <- c(intro, "")
    for (png_name in png_names) {
      title <- png_title_from_file(png_name)
      body <- c(
        body,
        paste0("### ", title),
        "",
        paste0("[Open PNG](PNG/", png_name, ")"),
        "",
        paste0("![", title, "](PNG/", png_name, ")"),
        ""
      )
    }
    body
  }

  lines <- c(
    "---",
    'title: "Bradley-Terry sigma joint ICC"',
    'subtitle: "Parameter recovery simulation"',
    paste0('run: "', run_label, '"'),
    paste0('date: "', format(Sys.Date(), "%d %B %Y"), '"'),
    "---",
    "",
    paste0("# ", run_label),
    "",
    "Model: [`bradley_terry_sigma_joint_icc`](../../models/bradley_terry_sigma_joint_icc/)",
    "",
    "## Contents",
    "",
    contents[!vapply(contents, is.null, logical(1))],
    "",
    md_section("Setup", setup_body),
    md_section("Population parameters", pop_body)
  )

  if (length(parameter_pngs) > 0) {
    lines <- c(lines, md_section(
      "Individual parameters",
      figure_block(
        parameter_pngs,
        "True individual-level draws for this run (session densities and session-1 vs session-2 scatters)."
      )
    ))
  }

  if (length(clinical_pngs) > 0) {
    lines <- c(lines, md_section(
      clinical_section_title,
      figure_block(
        clinical_pngs,
        "True clinical read-outs: consistency vs sigma (sessions overlaid); per-item Session 1 vs Session 2 of utility, pairwise, overall, and offer-conditional choice rate; person-level burden."
      )
    ))
  }

  if (!is.null(recovery_tbls)) {
    embed_png <- function(png_name) {
      if (!file.exists(file.path(output_png_dir, png_name))) return(character(0))
      title <- png_title_from_file(png_name)
      c(
        "",
        paste0("[Open PNG](PNG/", png_name, ")"),
        "",
        paste0("![", title, "](PNG/", png_name, ")"),
        ""
      )
    }

    diagnostics_path <- file.path(artifacts_dir, run_name, "diagnostics.rds")
    diagnostics_md <- character(0)
    if (file.exists(diagnostics_path)) {
      diagnostics <- readRDS(diagnostics_path)
      sampler <- diagnostics$sampler
      diag_tbl <- tibble::tibble(
        Quantity = c(
          "Divergences (sum over chains)",
          "Max treedepth hits (sum)",
          "Min E-BFMI",
          "Max R-hat (population)",
          "Min ESS bulk (population)",
          "Min ESS tail (population)",
          "Max R-hat (individual, Stan)",
          "Min ESS bulk (individual, Stan)",
          "Wall time (hours)"
        ),
        Value = c(
          as.character(sum(sampler$num_divergent)),
          as.character(sum(sampler$num_max_treedepth)),
          sprintf("%.3f", min(sampler$ebfmi)),
          sprintf("%.3f", max(diagnostics$summary_population$rhat, na.rm = TRUE)),
          sprintf("%.0f", min(diagnostics$summary_population$ess_bulk, na.rm = TRUE)),
          sprintf("%.0f", min(diagnostics$summary_population$ess_tail, na.rm = TRUE)),
          sprintf("%.3f", diagnostics$max_rhat_individual),
          sprintf("%.0f", diagnostics$min_ess_bulk_individual),
          sprintf("%.2f", diagnostics$time_seconds / 3600)
        )
      )
      diagnostics_md <- c(
        "### Chain diagnostics",
        "",
        "Sampler diagnostics for this run (cmdstanr).",
        "",
        df_to_md_table(diag_tbl),
        ""
      )
    }

    recovery_body <- c(
      "Posterior recovery for this run: true generative values vs posterior summaries.",
      "",
      diagnostics_md,
      "### Free parameters",
      "",
      "Estimated free parameters: true value, posterior median, 95% interval, and whether the interval covers the truth.",
      "",
      df_to_md_table(recovery_tbls$free_scalars),
      "",
      "### Free population parameters",
      "",
      "u_location for items 1–15, then None (utility 16). Session effects are not reported.",
      "",
      df_to_md_table(recovery_tbls$free_population),
      embed_png(paste0("21_free_population_", run_name, ".png")),
      "### Derived population parameters",
      "",
      "Agreement ICCs, derived from the free consistency ICCs and the session effects.",
      "",
      df_to_md_table(recovery_tbls$derived),
      embed_png(paste0("21_derived_population_", run_name, ".png")),
      "### Subject-level sigma and utilities",
      "",
      "Subject level only (sigma, the 15 item utilities, and tau). Per-session quantities are not reported. Pearson r (true vs median), mean bias (median − true), and 95% coverage.",
      "",
      df_to_md_table(recovery_tbls$individual),
      embed_png(paste0("22_individual_subject_", run_name, ".png")),
      "### Clinical estimates",
      "",
      "Same summaries for clinical read-outs (consistency, discriminability, utility probabilities, burden, offer rates).",
      "",
      df_to_md_table(recovery_tbls$clinical),
      embed_png(paste0("18_clinical_recovery_", run_name, ".png"))
    )
    lines <- c(lines, md_section(recovery_section_title, recovery_body))
  }

  writeLines(lines, md_path, useBytes = TRUE)
  invisible(md_path)
}

refresh_all_run_markdown <- function() {
  for (run_name in run_names) refresh_run_markdown(run_name)
}

compile_run_pdfs <- function() {
  png_if <- function(title, png_name) {
    png_path <- file.path(output_png_dir, png_name)
    if (file.exists(png_path)) pdf_png_page(title, png_path)
  }

  for (run_name in run_names) {
    pop_tbls <- population_tables(run_name)
    recovery_tbls <- recovery_tables_for_run(run_name)

    pdf(file.path(output_dir, paste0(run_name, ".pdf")),
        width = a4_portrait$width, height = a4_portrait$height, onefile = TRUE)

    pdf_title_page(run_labels[[run_name]])
    pdf_contents_page(c(
      "1. Population parameters",
      "2. Individual parameters",
      "3. Clinical readouts",
      "4. Recovery"
    ))

    pdf_section_title(
      "Population parameters",
      "Setup, free parameters, and quantities derived from them."
    )
    pdf_simple_table_page("Setup", pop_tbls$setup,
                          "Counts, constants, and simulator settings.")
    pdf_simple_table_page("Free parameters", pop_tbls$free_scalars,
                          "Estimated free parameters used to generate the data.")
    pdf_simple_table_page("Derived sigma", pop_tbls$derived_sigma,
                          "Follow directly from the free sigma parameters.")
    pdf_simple_table_page("Derived ICC agreement", pop_tbls$derived_icc,
                          "Follow directly from the free consistency ICCs and the session effects.")
    pdf_simple_table_page("Derived utilities", pop_tbls$derived_utilities,
                          "Scaled readings (rows) by utility (columns).")

    pdf_section_title(
      "Individual parameters",
      "True individual-level draws: densities and session-1 vs session-2."
    )
    png_if("True parameter densities (sigma, tau)", paste0("02_parameters_", run_name, ".png"))
    png_if("Session 1 vs session 2 (sigma, tau)", paste0("02_parameters_sessions_", run_name, ".png"))
    png_if("Session 1 vs session 2 by utility", paste0("02_parameters_utilities_sessions_", run_name, ".png"))

    pdf_section_title(
      "Clinical readouts",
      "True clinical read-outs against the utilities that generated them."
    )
    png_if("Clinical consistency vs true sigma", paste0("07_clinical_consistency_", run_name, ".png"))
    png_if("Item clinical readouts: Session 1 vs Session 2", paste0("08_clinical_utilities_sessions_", run_name, ".png"))
    png_if("Person-level burden: Session 1 vs Session 2", paste0("08_clinical_burden_sessions_", run_name, ".png"))

    pdf_section_title(
      "Recovery",
      "True value against the posterior. Each block is the table, then its figure."
    )
    diagnostics_path <- file.path(artifacts_dir, run_name, "diagnostics.rds")
    if (file.exists(diagnostics_path)) {
      diagnostics <- readRDS(diagnostics_path)
      sampler <- diagnostics$sampler
      pdf_simple_table_page(
        "Chain diagnostics",
        tibble::tibble(
          Quantity = c("Divergences", "Max treedepth hits", "Min E-BFMI",
                       "Max R-hat (population)", "Min ESS bulk (population)",
                       "Min ESS tail (population)", "Max R-hat (individual)",
                       "Min ESS bulk (individual)", "Wall time (hours)"),
          Value = c(as.character(sum(sampler$num_divergent)),
                    as.character(sum(sampler$num_max_treedepth)),
                    sprintf("%.3f", min(sampler$ebfmi)),
                    sprintf("%.3f", max(diagnostics$summary_population$rhat, na.rm = TRUE)),
                    sprintf("%.0f", min(diagnostics$summary_population$ess_bulk, na.rm = TRUE)),
                    sprintf("%.0f", min(diagnostics$summary_population$ess_tail, na.rm = TRUE)),
                    sprintf("%.3f", diagnostics$max_rhat_individual),
                    sprintf("%.0f", diagnostics$min_ess_bulk_individual),
                    sprintf("%.2f", diagnostics$time_seconds / 3600))
        ),
        "Sampler diagnostics for this run."
      )
    }
    if (!is.null(recovery_tbls)) {
      pdf_simple_table_page("Free parameters", recovery_tbls$free_scalars,
                            "True value, posterior median, 95% interval, and coverage.")
      pdf_simple_table_page("Free population parameters", recovery_tbls$free_population,
                            "u_location for items 1–15, then None. Session effects are not reported.")
      png_if("Free population parameters", paste0("21_free_population_", run_name, ".png"))
      pdf_simple_table_page("Derived population parameters", recovery_tbls$derived,
                            "Agreement ICCs.")
      png_if("Derived population parameters", paste0("21_derived_population_", run_name, ".png"))
      pdf_simple_table_page("Subject-level sigma and utilities", recovery_tbls$individual,
                            "Pearson r, mean bias, and 95% coverage. Per-session quantities are not reported.")
      png_if("Subject-level sigma and utilities", paste0("22_individual_subject_", run_name, ".png"))
      pdf_simple_table_page("Clinical estimates", recovery_tbls$clinical,
                            "True vs posterior for the clinical read-outs.")
      png_if("Clinical estimates", paste0("18_clinical_recovery_", run_name, ".png"))
    }

    dev.off()
  }
}
