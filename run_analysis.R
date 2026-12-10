# run_analysis.R
# Runs the full RIPTA layover pipeline from raw CSVs to results.
# Before running: put the CSVs in data/ (see README) and open ripta-layover.Rproj.

# ---- Setup ----
library(tidyverse)
library(testthat)
source("R/load_otp.R")
source("R/chains.R")
set.seed(1560)   # makes any random steps repeat exactly

otp_path <- "data/otp_simulated_january.csv"

# ---- Step 1: Load and clean OTP ----

otp       <- read_otp(otp_path)
otp_clean <- clean_otp(otp)

# ---- Step 2: Trip table and run chains ----

trips <- make_trip_table(otp_clean)
chains <- run_chains(trips)

# ---- Pipeline checks ----

test_that("run_chains() doesn't add or remove rows", {
  expect_equal(nrow(trips), nrow(chains))
})

test_that("no layover is ever negative", {
  expect_true(min(chains$layover, na.rm = TRUE) >= 0)
})

test_that("the number of non-NA layovers equals trips minus runs", {
  expect_equal(sum(!is.na(chains$layover)),
               (nrow(trips) - nrow(distinct(trips, Date, RunId))))
})

