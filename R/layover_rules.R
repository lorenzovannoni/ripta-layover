#' Reassign layover minutes within each run under a rule
#'
#' @param chains Data frame from run_chains().
#' @param rule Text: "current" or "equal".
#' @param max_layover Layovers longer than this (min) are shift breaks
#'   and keep their original length.
#' @return chains plus new_layover (min). Total layover per run is unchanged.
apply_rule <- function(chains, rule = "current", max_layover = 60) {
  if (rule == "current") {
    return(chains %>% mutate(new_layover = layover))
  } else if (rule == "equal") {
    result <- chains %>%
      group_by(Date, RunId) %>%
      mutate(in_shuffle = !is.na(layover) & layover <= max_layover,
             shuffle_avg = mean(layover[in_shuffle]),
             new_layover = if_else(in_shuffle, shuffle_avg, layover)) %>%
      ungroup()
    return(result)
  }
  stop("Unknown rule: ", rule)
}