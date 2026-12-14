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
plot_results(results)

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

plot_results_fancy(results)
