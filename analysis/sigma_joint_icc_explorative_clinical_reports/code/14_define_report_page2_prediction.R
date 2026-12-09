#### REPORT PAGE 2: MODEL PREDICTION BY TRIAL ####
# reads:  nothing (defines functions used by step 20; uses the shared pieces of step 13)
# writes: nothing
#
# Researcher's request, 2026-12-08: above the response-time plot (on top, same height), over the same trial axis,
# with the block names: did the model predict each choice? One lane of dots above the probability scale, one dot
# per trial; its colour says whether the chosen option was the model's most probable one (model_right, step 01):
# violet = correct, red-orange = incorrect (researcher: one lane, the colour is enough). Same dot kinds as the
# response-time plot. Below the lane, faint and transparent, the continuous prediction: the probability the model
# gave the chosen option (p_chosen, step 01; its mean is the page-1 "mean choice predictability"), with chance
# (1/3) dashed and labelled "chance level" on the axis.
# The key is its own boxed row above the plot (title left, key right), apart from the block names; its columns
# are headed "Correct" / "Incorrect", its rows "Symptom picked" / "None" picked; no explanatory subtitle.
# ASSUMED[the lane just above 100% on the same axis, so lane and probability scale share one panel].

lane_y <- 1.22

make_prediction_header <- function() {
  grey   <- pal_report[["ink_secondary"]]
  col_x  <- c(0.865, 0.955)                              # Correct, Incorrect
  row_y  <- c(0.47, 0.18)                                # Symptom picked, "None" picked
  df_key <- tibble(x = rep(col_x, 2), y = rep(row_y, each = 2),
                   colour = pal_report[c("burden", "miss", "burden", "miss")],
                   fill   = c(alpha(pal_report[["burden"]], 0.55), pal_report[["miss"]], "white", "white"))
  ggplot() +
    scale_x_continuous(limits = c(0, 1), expand = c(0, 0)) +
    scale_y_continuous(limits = c(0, 1), expand = c(0, 0)) +
    coord_cartesian(clip = "off") +
    round_box(0.70, 1, 0.01, 0.99, fill = "white", colour = "#bdbdbd", lwd = 0.8) +
    annotate("text", x = 0, y = 0.80, label = "Model prediction", hjust = 0, family = "Arial", fontface = "bold",
             size = pt(type_pt[["section"]]), colour = pal_report[["ink"]]) +
    annotate("text", x = col_x, y = 0.78, label = c("Correct", "Incorrect"), family = "Arial", fontface = "bold",
             size = pt(9), colour = pal_report[["ink"]]) +
    annotate("text", x = 0.715, y = row_y, label = c("Symptom picked", "\"None\" picked"), hjust = 0, family = "Arial",
             size = pt(9), colour = grey) +
    annotate("point", x = df_key$x, y = df_key$y, shape = 21, size = 2.4, stroke = 0.8, colour = df_key$colour, fill = df_key$fill) +
    theme_void(base_family = "Arial")
}

make_report_prediction_trials <- function(df_trials_one) {
  df_plot   <- add_trial_kind(df_trials_one)
  df_blocks <- trial_blocks(df_plot)
  grey      <- pal_report[["ink_secondary"]]

  ggplot(df_plot, aes(x = trial)) +
    geom_vline(data = filter(df_blocks, start > 0.5), aes(xintercept = start), colour = pal_report[["rule"]], linewidth = 0.5) +
    annotate("rect", xmin = -Inf, xmax = Inf, ymin = lane_y - 0.11, ymax = lane_y + 0.11, fill = "#f6f6f6") +
    geom_hline(yintercept = 1 / 3, colour = grey, linewidth = 0.35, linetype = "22") +
    geom_line(aes(y = p_chosen), colour = alpha(pal_report[["ink"]], 0.28), linewidth = 0.4) +   # the continuous prediction
    geom_point(aes(y = p_chosen), colour = alpha(pal_report[["ink"]], 0.28), size = 0.7) +
    annotate("text", x = df_blocks$mid, y = lane_y + 0.30, label = paste("Block", df_blocks$block),
             family = "Arial", size = pt(9), colour = grey) +
    trial_dots(lane_y, legend = FALSE) +                 # the key is the header row above (make_prediction_header)
    scale_x_continuous(breaks = c(df_blocks$start + 0.5, max(df_plot$trial)), expand = expansion(add = 1.5)) +
    scale_y_continuous(breaks = c(0, 1 / 3, 1, lane_y), labels = c("0%", "chance level", "100%", "Prediction"),
                       limits = c(-0.08, lane_y + 0.40), expand = c(0, 0)) +
    theme_trials +
    theme(panel.grid.major.y = element_blank(),
          axis.text.x = element_blank(), axis.title.x = element_blank()) +   # the trial axis is under the response-time plot
    labs(y = "Probability of the chosen option")
}
