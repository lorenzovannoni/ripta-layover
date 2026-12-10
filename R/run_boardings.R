#' Counts boarding per trip
#'
#' Adds up the rides for each trip. Summarizing before joining keeps each
#' trip one row. 
#'
#' @param rid_clean The clean Data frame from clean_ridership().
#' @return A table that has one row per trip with columns `Date`,
#'   `Route`, `Trip` and `boardings` 
run_boardings <- function(rid_clean) {
  rid_clean %>%
    group_by(Date, Route, Trip) %>%
    summarize(boardings = sum(Ride.Count), .groups = "drop")
}