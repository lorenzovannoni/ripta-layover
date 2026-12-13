#' Shift a column up by k amount rows (helper function)
#'
#' @param x A vector, start delays of one run's trips in order.
#' @param k Number of rows to look ahead.
#' @return A vector the same length as `x`.
shift_up <- function(x, k) {
  n <- length(x)
  if (k >= n) return(x[rep(NA_integer_, n)])   
  c(x[-(1:k)], x[rep(NA_integer_, k)])          
}

#' Measure how far a delay ripples down a run
#'
#' @param weighted: output data frame from weighted_trips(), with 
#' `Date`, `RunId`, `start_delay` and `end_delay` (minutes), 
#'  in trip order within each run.
#' @param shock_min A trip ending this many minutes late or greater is a shock.
#' @param n_ahead How many trips ahead to look. 
#' @return A tibble with one row per k and shock vs. no shock: `k`,
#'   `shock`, `mean_start_delay`, `n_trips`, `ci_low`, `ci_high`
#'    (95% Confidence Interval).

events <- function(weighted, shock_min = 5, n_ahead = 3) {
  results <- list()                     
  
  for (k in 1:n_ahead) {
    results[[k]] <- weighted %>%
      group_by(Date, RunId) %>%
      mutate(delay_k = shift_up(start_delay, k)) %>%   
      ungroup() %>%
      filter(!is.na(delay_k), !is.na(end_delay)) %>%
      mutate(shock = end_delay >= shock_min) %>%
      group_by(shock) %>%
      summarise(
        mean_start_delay = mean(delay_k),
        n_trips = n(),
        se = sd(delay_k) / sqrt(n()),
        .groups = "drop"
      ) %>%
      mutate(k = k,
             ci_low  = mean_start_delay - 1.96 * se,
             ci_high = mean_start_delay + 1.96 * se) %>%
      select(k, shock, mean_start_delay, n_trips, ci_low, ci_high)
  }
  
  bind_rows(results)                     
}