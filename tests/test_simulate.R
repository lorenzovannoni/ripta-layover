# Tests for R/simulate.R
library(tidyverse)
library(testthat)
source("R/layover_rules.R")
source("R/simulate.R")

# One driver's day: A ends 7 late before a 4-min break,
# B ends 12 late before a 16-min break, C is the last trip.
fake <- tibble(
  Date = as.Date("2024-01-01"), RunId = "5",
  Trip = c("A", "B", "C"),
  end_delay = c(7, 12, 0),
  layover = c(4, 16, NA),
  next_start_delay = c(4.5, 2, NA),
  next_boardings = c(10, NA, NA)
)

test_that("equal rule gives the hand-computed average", {
  # Breaks become 10 and 10.
  # A: spill 3 -> 0, base 1.5, predicted 1.5
  # B: spill 0 -> 2, base 2,   predicted 4
  # average = (1.5 + 4) / 2 = 2.75
  result <- simulate_run(fake, "equal")
  expect_equal(result$mean_delay, 2.75)
})

test_that("current rule reproduces the actual delays", {
  # Breaks stay 4 and 16, so predicted = actual: 4.5 and 2
  # average = (4.5 + 2) / 2 = 3.25
  result <- simulate_run(fake, "current")
  expect_equal(result$mean_delay, 3.25)
})

test_that("weighted delay skips trips with unknown ridership", {
  # Under "equal": A predicted 1.5 with 10 riders, B predicted 4 with unknown riders.
  # B gets weight 0, so only A counts: weighted = 1.5
  result <- simulate_run(fake, "equal")
  expect_equal(result$weighted_delay, 1.5)
})

test_that("optimize_layover ranks rules and computes change vs current", {
  # With cutoffs = 60: one "current" row + one "equal" row.
  # Weighted delay (only trip A has known riders):
  #   current: A starts 4.5 late -> 4.5
  #   equal:   A starts 1.5 late -> 1.5
  # change for equal = 1.5 - 4.5 = -3, so equal ranks first.
  result <- optimize_layover(fake, cutoffs = 60)
  
  expect_equal(nrow(result), 2)
  expect_equal(result$rule[1], "equal")
  expect_equal(result$change[result$rule == "equal"], -3)
  expect_equal(result$change[result$rule == "current"], 0)
})
