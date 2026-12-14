#' Predict next-trip lateness under a layover rule
#'
#' @param chains Data frame from weighted_trips() (run chains plus next_boardings).
#' @param rule Text: passed to apply_rule().
#' @param max_layover Passed to apply_rule().
#' @return One row: rule, mean_delay (average predicted next-trip lateness, min)
#'   and weighted_delay (the same average weighted by next-trip riders;
#'   trips with unknown riders get weight 0).
simulate_run <- function(chains, rule = "current", max_layover = 60) {
  apply_rule(chains, rule, max_layover) %>%
    filter(!is.na(layover)) %>%
    mutate(
      old_spill = pmax(0, end_delay - layover),
      base = next_start_delay - old_spill,
      new_spill = pmax(0, end_delay - new_layover),
      predicted_start = base + new_spill,
      late = pmax(0, predicted_start)) %>%
    summarise(
      rule = rule,
      mean_delay = mean(pmax(0, predicted_start)),
      weighted_delay = weighted.mean(late, w = replace_na(next_boardings, 0)))
}

#' Compare layover rules across several shift-break cutoffs
#'
#' @param chains Data frame with next_boardings (weighted_chain).
#' @param cutoffs Shift-break cutoffs (min) to try with the "equal" rule.
#' @return One row per setting, ranked by weighted_delay, with change
#'   vs. the current schedule.
optimize_layover <- function(chains, cutoffs = c(30, 45, 60, 90)) {
  baseline <- simulate_run(chains, "current") %>%
    mutate(max_layover = NA)
  
  results <- list()
  for (i in seq_along(cutoffs)) {
    results[[i]] <- simulate_run(chains, "equal", cutoffs[i]) %>%
      mutate(max_layover = cutoffs[i])
  }
  
  bind_rows(baseline, results) %>%
    mutate(change = weighted_delay - baseline$weighted_delay) %>%
    arrange(weighted_delay)
}

