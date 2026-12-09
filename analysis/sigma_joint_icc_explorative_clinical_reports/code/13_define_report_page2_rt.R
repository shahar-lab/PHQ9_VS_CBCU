#### REPORT PAGE 2: RESPONSE TIME BY TRIAL ####
# reads:  nothing (defines functions used by steps 14 and 20)
# writes: nothing
#
# Page 2, "CBCU Trial by Trial" (researcher, 2026-12-08): two full-width plots over the same trial axis, this one
# on top and the model prediction (step 14) under it, with one legend and the same block lines. One dot per trial,
# x = trial in the order shown (1-105). Four kinds of trial:
#   shape  = what was chosen: filled = a symptom, hollow = "None";
#   colour = the model's prediction (researcher 2026-12-08): violet = predicted (fits the burden structure),
#            red-orange "miss" = not predicted (breaks it); model_right from step 01 (validated pair, dataviz checker).
# So the kind is never told by colour alone. Here y = response time on a log axis; RT is exploratory in this
# project: no RT cutoff, no exclusion, no fitted line. Ticks follow the data range.

rt_breaks <- function(limits_s) {
  candidates <- c(0.05, 0.1, 0.2, 0.5, 1, 2, 5, 10, 20, 50, 100, 200, 500)
  candidates[candidates >= min(limits_s) / 1.01 & candidates <= max(limits_s) * 1.01]
}

# Shared by both page-2 plots
rt_kinds <- c("Symptom picked, fits burden structure", "Symptom picked, breaks burden structure",
              "\"None\" picked, fits burden structure", "\"None\" picked, breaks burden structure")
add_trial_kind <- function(df_trials_one) {
  df_kind <- df_trials_one |>
    mutate(kind = case_when(!chose_none & model_right ~ rt_kinds[1], !chose_none ~ rt_kinds[2],
                            model_right ~ rt_kinds[3], .default = rt_kinds[4]),
           kind = factor(kind, levels = rt_kinds))
  stopifnot(sum(df_kind$kind %in% rt_kinds[3:4]) == sum(df_kind$chose_none))   # hollow dots = "None" trials
  df_kind
}
trial_dots <- function(y, legend) {
  list(geom_point(aes(y = {{ y }}, colour = kind, shape = kind, fill = kind), size = 2.4, stroke = 0.8, show.legend = legend),
       scale_colour_manual(values = setNames(pal_report[c("burden", "miss", "burden", "miss")], rt_kinds), drop = FALSE),
       scale_fill_manual(values = setNames(c(alpha(pal_report[["burden"]], 0.55), pal_report[["miss"]], "white", "white"), rt_kinds),
                         drop = FALSE),
       scale_shape_manual(values = setNames(rep(21, 4), rt_kinds), drop = FALSE))
}
trial_blocks <- function(df_trials_one) {
  df_trials_one |> group_by(block) |> summarise(start = min(trial) - 0.5, mid = mean(range(trial)), .groups = "drop")
}
theme_trials <- theme_pub +
  theme(panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_line(colour = pal_report[["rule"]], linewidth = 0.25),
        axis.text  = element_text(size = 9, colour = pal_report[["ink_secondary"]]),
        axis.title = element_text(size = 9.5, colour = pal_report[["ink_secondary"]]),
        plot.title.position = "plot",
        plot.title    = element_text(size = type_pt[["section"]], face = "bold", colour = pal_report[["ink"]]),
        plot.subtitle = element_text(size = type_pt[["sub"]], colour = pal_report[["ink_secondary"]]))

theme_legend_top <- theme(legend.position = "top", legend.justification = "left", legend.location = "plot",
                          legend.title = element_blank(), legend.key.size = unit(4, "mm"),
                          legend.text = element_text(size = 9, colour = pal_report[["ink_secondary"]]),
                          legend.margin = margin(0, 0, 0, 0), legend.box.spacing = unit(1, "mm"))

# Under the model prediction (researcher 2026-12-08): carries the trial axis; the legend and block names are above
make_report_rt_trials <- function(df_trials_one) {
  df_plot   <- mutate(add_trial_kind(df_trials_one), rt_s = rt / 1000)
  df_blocks <- trial_blocks(df_plot)

  ggplot(df_plot, aes(x = trial)) +
    geom_vline(data = filter(df_blocks, start > 0.5), aes(xintercept = start), colour = pal_report[["rule"]], linewidth = 0.5) +
    trial_dots(rt_s, legend = FALSE) +
    scale_x_continuous(breaks = c(df_blocks$start + 0.5, max(df_plot$trial)), expand = expansion(add = 1.5)) +
    scale_y_log10(breaks = rt_breaks, labels = \(x) paste(x, "s"), expand = expansion(mult = 0.06)) +
    theme_trials +
    labs(title = "Response time", subtitle = "One dot per trial, in order. Exploratory; not used in any score.",
         x = "Trial", y = "Response time")   # ticks in real seconds, spaced logarithmically (1, 2, 5, 10 evenly apart)
}
