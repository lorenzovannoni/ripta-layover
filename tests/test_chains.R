# Tests for R/chains.R
# Run from the project folder. Prints "All tests passed" if everything works.

library(tidyverse)
source("R/chains.R")

#     make_trip_table(): two trips, stops shuffled on purpose 
fake_stops <- tibble(
  Date = as.Date("2024-01-01"),
  Route = "1", Trip = c("10", "10", "10", "20", "20"),
  RunId = "5", Direction = "North",
  Stop.Sequence = c(2, 1, 3, 1, 2),
  Scheduled.Time = as.POSIXct(c("2024-01-01 08:20", "2024-01-01 08:00", "2024-01-01 08:40",
                                "2024-01-01 08:50", "2024-01-01 09:30")),
  Actual.Arrival.Time = as.POSIXct(c("2024-01-01 08:23", "2024-01-01 08:01", "2024-01-01 08:45",
                                     "2024-01-01 08:52", "2024-01-01 09:31")),
  delay_min = c(3, 1, 5, 2, 1)
)
trips <- make_trip_table(fake_stops)
trip10 <- filter(trips, Trip == "10")

stopifnot(nrow(trips) == 2)                 # one row per trip
stopifnot(trip10$start_delay == 1)          # stop 1, even though it wasn't first in the data
stopifnot(trip10$end_delay == 5)            # stop 3
stopifnot(trip10$n_stops == 3)

#     run_chains(): trips A, B, C in one run, shuffled on purpose 
fake_trips <- tibble(
  Date = as.Date("2024-01-01"), RunId = "5",
  Route = "1", Trip = c("C", "A", "B"),
  first_sched = as.POSIXct(c("2024-01-01 09:35", "2024-01-01 08:00", "2024-01-01 08:50")),
  last_sched  = as.POSIXct(c("2024-01-01 10:10", "2024-01-01 08:40", "2024-01-01 09:30")),
  last_actual = as.POSIXct(c("2024-01-01 10:07", "2024-01-01 08:47", "2024-01-01 09:31")),
  start_delay = c(1, 0, 2),
  end_delay   = c(-3, 7, 1)    # last_actual minus last_sched, in minutes
)
chains <- run_chains(fake_trips)

stopifnot(identical(chains$Trip, c("A", "B", "C")))           # sorted by time
stopifnot(identical(chains$layover, c(10, 5, NA)))            # planned breaks
stopifnot(identical(chains$next_start_delay, c(2, 1, NA)))    # last trip has no next
stopifnot(identical(chains$end_status, c("Late", "On time", "Early")))  # 7 late, 1 late, 3 early

cat("All tests passed\n")