#' Build a one-row-per-trip table
#'
#' @param otp_clean Data frame from clean_otp().
#' @return One row per trip with first/last scheduled times, last actual
#'   time, start and end delay (min), and number of stops.
make_trip_table <- function(otp_clean) {
  otp_clean %>%
    arrange(Stop.Sequence) %>%
    group_by(Date, Route, Trip, RunId, Direction) %>%
    summarise(
      first_sched = first(Scheduled.Time),
      start_delay = first(delay_min),
      last_sched = last(Scheduled.Time),
      last_actual = last(Actual.Arrival.Time),
      end_delay = last(delay_min),
      n_stops = n(),
      .groups = "drop"
    )
}