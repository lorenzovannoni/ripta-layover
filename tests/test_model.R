# Tests for R/model.R (shift_up() and events())
#
# How to run: open the ripta-layover project in RStudio, then run
#   source("tests/test_model.R")
# Each test_that() block prints "Test passed" if it works, or an error
# saying which check failed and why.

library(tidyverse)
library(testthat)
source("R/model.R")

# --- events(): one run of 4 trips ---
fake_run <- tibble(
  Date = as.Date("2024-01-02"), RunId = "5",
  start_delay = c(0, 5, 2, 0),
  end_delay   = c(15, 7, 3, 4)
)
ev <- events(fake_run, shock_min = 5, n_ahead = 3)

test_that("events() returns the expected columns", {
  expect_equal(names(ev), c("k", "shock", "mean_start_delay", "n_trips", "ci_low", "ci_high"))
})

test_that("events() marks shocks and finds delay_k by hand-checked values", {
  expect_equal(ev$mean_start_delay[ev$k == 1 & ev$shock], 3.5)
  expect_equal(ev$n_trips[ev$k == 1 & ev$shock], 2)
  expect_equal(ev$mean_start_delay[ev$k == 1 & !ev$shock], 0)
  expect_equal(ev$mean_start_delay[ev$k == 2 & ev$shock], 1)
  expect_equal(ev$mean_start_delay[ev$k == 3 & ev$shock], 0)
})

test_that("events() never looks past the end of a run", {
  expect_equal(sum(ev$n_trips[ev$k == 3]), 1)
})

test_that("events() keeps different runs separate", {
  two_runs <- bind_rows(fake_run, mutate(fake_run, RunId = "6", start_delay = 100))
  ev2 <- events(two_runs, shock_min = 5, n_ahead = 1)
  expect_equal(sum(ev2$n_trips), 2 * 3)
})