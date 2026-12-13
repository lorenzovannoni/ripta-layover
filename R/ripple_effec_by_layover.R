#' Checks the ripple model against the data, using layover length
#'
#' Groups layovers into buckets based on length and compares the average actual 
#' physical start delay of the next trip with what the model predicts.
#' If the two are close, we have more confidence in the model in the simulation.
#'
#' @param weighted the output data frame from weighted_trips(), has `layover`,
#'   `end_delay` and `next_start_delay` in minutes.
#' @return A tibble with one row per layover bucket (0-5, 5-10, 10-15,
#'   15-20, 20-25, 25-30, >30 minutes) and columns: buckets (layover range),
#'   physical next start (average actual start delay), model_leftover
#'   (average delay that carries over as predicated by model)
#'   n_layovers (the amount of layovers in a bucket)

ripple_effec_by_layover <- function(weighted){
  weighted %>% filter(!is.na(layover), !is.na(next_start_delay)) %>%
    mutate(
      buckets = cut(layover,
          breaks = c(-Inf, 5, 10, 15, 20, 25, 30, Inf),
          labels = c("0-5", "5-10", "10-15", "15-20", "20-25", "25-30", ">30"),
          right = FALSE),
      leftover = pmax(0, end_delay - layover)) %>%
    group_by(buckets) %>%
     summarise(
      physical_next_start = mean(next_start_delay),
      model_leftover = mean(leftover),
      n_layovers = n(),
      .groups = "drop"
    )
} 