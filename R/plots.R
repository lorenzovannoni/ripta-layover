#' Rider-weighted lateness for each setting, shown as labeled points
#'
#' @param results Data frame from optimize_layover().
#' @return A ggplot with one labeled point per setting.
plot_results <- function(results) {
  results <- results %>%
    mutate(setting = ifelse(rule == "current", "Current", max_layover))
  
  ggplot(results) +
    geom_label(aes(x = weighted_delay, y = setting,
                   label = round(weighted_delay, 2), color = rule)) +
    scale_y_discrete(limits = c("90", "60", "45", "30", "Current"),
                     labels = c("Equal, 90-min cutoff", "Equal, 60-min cutoff",
                                "Equal, 45-min cutoff", "Equal, 30-min cutoff",
                                "Current schedule")) +
    scale_color_brewer(palette = "Dark2", guide = "none") +
    labs(x = "Avg. next-trip lateness per rider (min)", y = "",
         title = "Rider-weighted lateness under each schedule") +
    theme_minimal()
}


#' Arrow chart: how far each cutoff moves rider lateness from the current schedule
#'
#' @param results Data frame from optimize_layover().
#' @return A ggplot with one arrow per cutoff, starting at the current
#'   schedule's lateness; the 60-min cutoff (our main choice) is highlighted.
plot_results_fancy <- function(results) {
  current <- results$weighted_delay[results$rule == "current"]
  
  plot_df <- results %>%
    filter(rule != "current") %>%
    mutate(
      saved    = current - weighted_delay,
      pct      = saved / current * 100,
      setting  = fct_reorder(paste0(max_layover, "-min cutoff"), max_layover,
                             .desc = TRUE),
      our_pick = max_layover == 60,
      label    = sprintf("%.2f min  (-%.1f%%)", weighted_delay, pct)
    )
  
  ggplot(plot_df) +
    geom_vline(xintercept = current, linetype = "dashed", color = "grey45") +
    annotate("text", x = current, y = Inf, vjust = 1.5, hjust = -0.08,
             label = paste0("Current schedule\n", round(current, 2), " min"),
             color = "grey30", size = 3.8, lineheight = 0.9) +
    geom_segment(aes(x = current, xend = weighted_delay,
                     y = setting, yend = setting, color = our_pick),
                 arrow = arrow(length = unit(0.22, "cm"), type = "closed"),
                 linewidth = 1.3) +
    geom_text(aes(x = weighted_delay, y = setting, label = label,
                  color = our_pick),
              hjust = 1.12, size = 4, fontface = "bold") +
    scale_color_manual(values = c("TRUE" = "#1B6CA8", "FALSE" = "grey60"),
                       guide = "none") +
    scale_x_continuous(expand = expansion(mult = c(0.55, 0.35))) +
    labs(
      title = "Spreading breaks evenly cuts rider lateness at every cutoff",
      subtitle = paste0("Each shift keeps the same total layover minutes; only the split changes.\n",
                        "Blue = our main choice (breaks over 60 min are shift breaks and stay put)."),
      x = "Avg. next-trip lateness per rider (min)",
      y = NULL,
      caption = "Simulated RIPTA data, January 2024"
    ) +
    theme_minimal(base_size = 13) +
    theme(
      panel.grid.major.y = element_blank(),
      panel.grid.minor   = element_blank(),
      plot.title         = element_text(face = "bold", size = 15),
      plot.subtitle      = element_text(color = "grey35"),
      plot.caption       = element_text(color = "grey50", hjust = 0),
      plot.title.position = "plot",
      axis.text.y        = element_text(face = "bold")
    )
}

#' Ripple chart - actual next-trip lateness vs. the simple leftover model,
#' by layover length
#'
#' @param ripple Data frame from ripple_by_layover().
#' @return A ggplot with two bars per layover group (actual & model).
plot_ripple <- function(ripple) {
  plot_df <- ripple %>%
    select(layover_bucket, actual_delay, model_delay) %>%
    pivot_longer(c(actual_delay, model_delay),
                 names_to = "source", values_to = "delay") %>%
    mutate(
      layover_bucket = fct_inorder(as.character(layover_bucket)),
      source = recode(source,
                      actual_delay = "Actual",
                      model_delay  = "Simple model (end delay - layover)")
    )
  
  ggplot(plot_df, aes(x = layover_bucket, y = delay, fill = source)) +
    geom_col(position = position_dodge(width = 0.75), width = 0.7) +
    geom_text(aes(label = sprintf("%.1f", delay)),
              position = position_dodge(width = 0.75),
              vjust = -0.4, size = 3.6) +
    scale_fill_manual(values = c("Actual" = "#1B6CA8",
                                 "Simple model (end delay - layover)" = "grey70"),
                      name = NULL) +
    scale_y_continuous(expand = expansion(mult = c(0, 0.12))) +
    labs(
      title    = "Shorter layovers mean later next trips",
      subtitle = "The simple leftover model is too low in every group, so simulate_run() adds a baseline term",
      x        = "Layover before next trip (min)",
      y        = "Next trip start delay (min)",
      caption  = "Simulated RIPTA data, January 2024"
    ) +
    theme_minimal(base_size = 13) +
    theme(
      legend.position     = "top",
      legend.justification = "left",
      panel.grid.major.x  = element_blank(),
      panel.grid.minor    = element_blank(),
      plot.title          = element_text(face = "bold", size = 15),
      plot.subtitle       = element_text(color = "grey35"),
      plot.caption        = element_text(color = "grey50", hjust = 0),
      plot.title.position = "plot"
    )
}


#' Spread chart - average start delay on the next 1-3 trips, after a late
#' trip vs. after a normal trip (added 95% confidence)
#'
#' @param ripple_events Data frame from events().
#' @return A ggplot with two lines and confidence bands.
plot_fade <- function(ripple_events) {
  plot_df <- ripple_events %>%
    filter(k >= 1, k <= 3) %>%
    mutate(group = if_else(shock, "After a late trip (5+ min)",
                           "After a normal trip")) %>%
    group_by(group, k) %>%
    summarise(
      mean_delay = mean(delay_k, na.rm = TRUE),
      se         = sd(delay_k, na.rm = TRUE) / sqrt(sum(!is.na(delay_k))),
      .groups = "drop"
    ) %>%
    mutate(lo = mean_delay - 1.96 * se,
           hi = mean_delay + 1.96 * se)
  
  colors <- c("After a late trip ( >5 min)" = "#1B6CA8",
              "After a normal trip"        = "grey55")
  
  ggplot(plot_df, aes(x = k, y = mean_delay, color = group, fill = group)) +
    geom_ribbon(aes(ymin = lo, ymax = hi), alpha = 0.15, color = NA) +
    geom_line(linewidth = 1.3) +
    geom_point(size = 3) +
    geom_text(aes(label = sprintf("%.1f", mean_delay)),
              vjust = -1.1, size = 3.8, show.legend = FALSE) +
    scale_color_manual(values = colors, name = NULL) +
    scale_fill_manual(values = colors, name = NULL) +
    scale_x_continuous(breaks = 1:3,
                       labels = c("1 trip later", "2 trips later", "3 trips later")) +
    scale_y_continuous(limits = c(0, NA),
                       expand = expansion(mult = c(0, 0.15))) +
    labs(
      title    = "A late trip's delay carries forward and slowly fades",
      subtitle = "The gap between the lines shrinks but doesn't close",
      x        = NULL,
      y        = "Avg. start delay (min)",
      caption  = "Shaded bands = 95% confidence intervals. Simulated RIPTA data, January 2024"
    ) +
    theme_minimal(base_size = 13) +
    theme(
      legend.position      = "top",
      legend.justification = "left",
      panel.grid.minor     = element_blank(),
      plot.title           = element_text(face = "bold", size = 15),
      plot.subtitle        = element_text(color = "grey35"),
      plot.caption         = element_text(color = "grey50", hjust = 0),
      plot.title.position  = "plot"
    )
}

