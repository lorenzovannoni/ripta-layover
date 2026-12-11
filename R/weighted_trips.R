#' Add the next trip's boarding to each trip in a run chain
#' @param chains Data frame from run_chains().
#' @param boardings Data frame from run_boardings().
#' @return chains and next_boardings. Riders on the next trip in the run, 0 
#' when no riders or last part of trip.

weighted_trips <- function(chains, boardings){
  chains %>% 
    left_join(boardings, by = c("Date", "next_route" = "Route", 
                                "next_trip" = "Trip" ), na_matches = "never") %>%
    rename("next_boardings" = boardings) %>% mutate(next_boardings = 
                                            replace_na(next_boardings, 0))
}



