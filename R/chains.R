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

#' Link each trip to the next trip in the same run
#'
#' @param trips Data frame from make_trip_table().
#' @return trips plus trip_order, next trip info, layover and slack (min),
#'   and end_status ("Early", "On time" or "Late", from end_delay).
#'   The last trip of each run gets NA for the next-trip columns.
run_chains <- function(trips) {
  trips %>%
    group_by(Date, RunId) %>%
    arrange(first_sched, .by_group = TRUE) %>%
    mutate(
      trip_order = row_number(),
      next_start_delay = lead(start_delay),
      next_route = lead(Route),
      next_trip = lead(Trip),
      next_first_sched = lead(first_sched),
      layover = as.numeric(difftime(next_first_sched,
                                    last_sched,
                                    units = "mins")),
      slack = as.numeric(difftime(next_first_sched,
                                  last_actual,
                                  units = "mins")),
      end_status = case_when(end_delay > 5 ~ "Late",
                             end_delay < -1 ~ "Early",
                             TRUE ~ "On time")) %>%
    ungroup()
}



