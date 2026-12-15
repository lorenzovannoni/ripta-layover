# Tests for R/weighted_trips.R (weighted_trips())
#
# How to run: open the ripta-layover project in RStudio, then run
#   source("tests/test_weighted_trips.R")
# Each test_that() block prints "Test passed" if it works, or an error
# saying which check failed and why.

library(tidyverse)
library(testthat)
source("R/weighted_trips.R")

# --- One run of 3 trips: A -> B -> C ---
fake_chain <- tibble(
  Date = as.Date("2024-01-02"), RunId = "5", Route = "1",
  Trip = c("A", "B", "C"),
  next_route = c("1", "1", NA),
  next_trip = c("B", "C", NA)
)
fake_boardings <- tibble(
  Date = as.Date("2024-01-02"), Route = c("1", "1"),
  Trip = c("A", "B"), boardings = c(30, 12)
)
weighted <- weighted_trips(fake_chains, fake_boardings)

test_that("weighted_trips() keeps the same number of rows", {
  expect_equal(nrow(weighted), nrow(fake_chains))
})

test_that("the next trip's riders land on the row before it", {
  expect_equal(weighted$next_boardings[weighted$Trip == "A"], 12)
})

test_that("a next trip with no ridership records gets NA, not 0", {
  expect_true(is.na(weighted$next_boardings[weighted$Trip == "B"]))
})

test_that("the last trip of a run gets NA", {
  expect_true(is.na(weighted$next_boardings[weighted$Trip == "C"]))
})

test_that("a trip's riders are not used as next-trip riders", {
  expect_false(30 %in% weighted$next_boardings)
})