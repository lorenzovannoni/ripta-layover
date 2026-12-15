# Tests for R/ripple_by_layover.R (ripple_by_layover())
#
# How to run: open the ripta-layover project in RStudio, then run
#   source("tests/test_ripple_by_layover.R")
# Each test_that() block prints "Test passed" if it works, or an error
# saying which check failed and why.

library(tidyverse)
library(testthat)
source("R/ripple_by_layover.R")

# --- Four layovers with answers we can work out by hand ---
# Layover 3 min,  trip ended 6 late  -> bucket 0-5,   leftover max(0, 6 - 3)   = 3
# Layover 10 min, trip ended 7 late  -> bucket 10-15, leftover max(0, 7 - 10)  = 0
# Layover 12 min, trip ended 15 late -> bucket 10-15, leftover max(0, 15 - 12) = 3
# Layover 40 min, trip ended 2 late  -> bucket >30,   leftover max(0, 2 - 40)  = 0
# The last row is the last trip of a run so it has no layover and is left out.
fake_weighted <- tibble(
  layover          = c(3, 10, 12, 40, NA),
  end_delay        = c(6, 7, 15, 2, 4),
  next_start_delay = c(2, 0, 4, 0, NA)
)
ripple <- ripple_by_layover(fake_weighted)

test_that("ripple_by_layover() leaves out trips with no layover", {
  expect_equal(sum(ripple$n_layovers), 4)
})

test_that("a layover lands in the right bucket", {
  expect_equal(ripple$n_layovers[ripple$buckets == "0-5"], 1)
  # exactly 10 min goes in 10-15, not 5-10 (right = FALSE)
  expect_equal(ripple$n_layovers[ripple$buckets == "10-15"], 2)
  expect_equal(ripple$n_layovers[ripple$buckets == ">30"], 1)
})

test_that("leftover is max(0, end delay - layover)", {
  expect_equal(ripple$model_leftover[ripple$buckets == "0-5"], 3)
  expect_equal(ripple$model_leftover[ripple$buckets == "10-15"], (0 + 3) / 2)
  expect_equal(ripple$model_leftover[ripple$buckets == ">30"], 0)
})

test_that("physical_next_start is the average actual next start delay", {
  expect_equal(ripple$physical_next_start[ripple$buckets == "10-15"], (0 + 4) / 2)
})