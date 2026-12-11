# Tests for R/chains.R (make_trip_table() and run_chains())
#
# How to run: open the ripta-layover project in RStudio, then run
#   source("tests/test_chains.R")
# Each test_that() block prints "Test passed" if it works, or an error
# saying which check failed and why.

library(tidyverse)
library(testthat)
source("R/chains.R")

# --- make_trip_table(): two trips, stops shuffled on purpose ---
# Trip 10 has 3 stops (delays 1, 3, 5 min) and trip 20 has 2 stops.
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

test_that("make_trip_table() gives one row per trip", {
  expect_equal(nrow(trips), 2)
})

test_that("make_trip_table() uses Stop.Sequence order, not row order", {
  expect_equal(trip10$start_delay, 1)   # stop 1, even though it wasn't first in the data
  expect_equal(trip10$end_delay, 5)     # stop 3
})

test_that("make_trip_table() counts the stops on each trip", {
  expect_equal(trip10$n_stops, 3)
})

# --- run_chains(): trips A, B, C in one run, shuffled on purpose ---
# A ends 7 min late, B 1 min late, C 3 min early.
# Planned layovers: A -> B is 10 min, B -> C is 5 min, C is the last trip.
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

test_that("run_chains() puts trips in time order within a run", {
  expect_equal(chains$Trip, c("A", "B", "C"))
  expect_equal(chains$trip_order, c(1, 2, 3))
})

test_that("run_chains() computes the planned layover in minutes", {
  expect_equal(chains$layover, c(10, 5, NA))
})

test_that("run_chains() computes slack from the actual end time", {
  expect_equal(chains$slack, c(3, 4, NA))
})

test_that("run_chains() gives the last trip of a run NA for the next trip", {
  expect_equal(chains$next_start_delay, c(2, 1, NA))
})

test_that("run_chains() labels how each trip ended", {
  expect_equal(chains$end_status, c("Late", "On time", "Early"))
})
