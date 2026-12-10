# Tests for R/load_otp.R (read_otp() and clean_otp())
#
# How to run: open the ripta-layover project in RStudio, then run
#   source("tests/test_load_otp.R")
# Each test_that() block prints "Test passed" if it works, or an error
# saying which check failed and why.

library(tidyverse)
library(testthat)
source("R/load_otp.R")

# --- Small made-up OTP data with answers we can check by hand ---
# One trip with 3 timepoints: 2 min early, on time, 10 min late.
# The 4th row is an exact copy of the 3rd, so clean_otp() should drop it.
fake_otp <- tibble(
  Route = c(1, 1, 1, 1),
  Trip = c(10, 10, 10, 10),
  RunId = c(5, 5, 5, 5),
  Stop.Sequence = c(1, 2, 3, 3),
  Delay.Sec = c(-120, 0, 600, 600)
)
cleaned <- clean_otp(fake_otp)

# --- read_otp() ---

test_that("read_otp() stops with a clear error when the file doesn't exist", {
  expect_error(read_otp("not_a_file.csv"), "File not found")
})

# --- clean_otp() ---

test_that("clean_otp() removes exact duplicate rows", {
  # 4 rows in, 1 duplicate -> 3 rows out
  expect_equal(nrow(cleaned), 3)
})

test_that("clean_otp() converts delay from seconds to minutes", {
  # -120 sec = -2 min, 0 sec = 0 min, 600 sec = 10 min
  expect_equal(cleaned$delay_min, c(-2, 0, 10))
})

test_that("clean_otp() labels each timepoint as Early, On time, or Late", {
  # Early = more than 1 min early, Late = more than 5 min late
  expect_equal(cleaned$status, c("Early", "On time", "Late"))
})

test_that("clean_otp() stores ID columns as text, not numbers", {
  # IDs are labels, so they shouldn't be treated as numbers in math or plots
  expect_type(cleaned$Route, "character")
  expect_type(cleaned$Trip, "character")
  expect_type(cleaned$RunId, "character")
})
