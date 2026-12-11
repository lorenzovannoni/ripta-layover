# Tests for R/run_boardings.R (run_boardings())

# To run: Open the ripta-layover project in RStudio and then run
# source("tests/test_run_boardings.R")
# Each test_that() prints "test passed" if it works, or an error
# saying which check failed and why. 

library(tidyverse)
library(testthat)
source("R/run_boardings.R") 

# Small examples of ridership data we created with answers
# we can check by hand
# Two days. On Jan 2, trip 10 has 3 riders and trip 11 has 2 rows.
# On Jan 3, trip "10" has 1 rider, so the same trip on a different day, 
# therefore must be counted separately. 
# One rider on trip 11 has Ride.Count = 2,
# so boardings must add up Ride.Count, not just count rows.
fake_ride <- tibble(
  Date = as.Date(c("2024-01-02", "2024-01-02", "2024-01-02",
                   "2024-01-02", "2024-01-02", "2024-01-03")),
  Route = c("1", "1", "1", "1", "1", "1"),
  Trip = c("10", "10", "10", "11", "11", "10"),
  Ride.Count = c(1, 1, 1, 1, 2, 1)
)

# We made a fake trip table like the one make_trip_table() returns.
fake_trips <- tibble(
  Date = as.Date(c("2024-01-02", "2024-01-02", "2024-01-02", "2024-01-03")),
  Route = c("1", "1", "1", "1"),
  Trip = c("10", "11", "12", "10")
)

boardings <- run_boardings(fake_ride)

# run_boardings()

test_that("run_boardings() returns Date, Route, Trip and boardings", {
  # .groups = "drop" must have a dot, or an extra 'groups' column appears
  expect_equal(names(boardings), c("Date", "Route", "Trip", "boardings"))
})

test_that("run_boardings() gives one row per trip per day", {
  # Jan 2 trip 10, Jan 2 trip 11, Jan 3 trip 10 -> 3 rows
  expect_equal(nrow(boardings), 3)
})

test_that("run_boardings() counts the same trip on different days separately", {
  jan2 <- boardings$boardings[boardings$Date == as.Date("2024-01-02") & boardings$Trip == "10"]
  jan3 <- boardings$boardings[boardings$Date == as.Date("2024-01-03") & boardings$Trip == "10"]
  expect_equal(jan2, 3)
  expect_equal(jan3, 1)
})

test_that("run_boardings() adds up Ride.Count, not just the number of rows", {
  # Trip 11 has 2 rows, but Ride.Count is 1 + 2 = 3
  trip11 <- boardings$boardings[boardings$Trip == "11"]
  expect_equal(trip11, 3)
})

test_that("total boardings equals total Ride.Count", {
  expect_equal(sum(boardings$boardings), sum(fake_ride$Ride.Count))
})

test_that("run_boardings() has no more trips than the trip table", {
  expect_lte(nrow(boardings), nrow(fake_trips))
})

test_that("every boardings trip appears in the trip table", {
  # anti_join() keeps boarding rows with no match in trips
  unmatched <- anti_join(boardings, fake_trips, by = c("Date", "Route", "Trip"))
  expect_equal(nrow(unmatched), 0)
})

test_that("run_boardings() returns 0 rows when given 0 riders", {
  expect_equal(nrow(run_boardings(fake_ride[0, ])), 0)
})