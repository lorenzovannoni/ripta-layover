#' Predict next-trip lateness under a layover rule
#'
#' @param chains Data frame from run_chains() (with weight, once added).
#' @param rule Text: passed to apply_rule().
#' @param max_layover Passed to apply_rule().
#' @return Returns one row with the rule and the corresponding average lateness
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