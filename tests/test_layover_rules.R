# Tests for R/layover_rules.R
library(tidyverse)
library(testthat)
source("R/layover_rules.R")

fake <- tibble(
  Date = as.Date("2024-01-01"), RunId = "5",
  Trip = c("A", "B", "C", "D", "E"),
  layover = c(20, 4, 6, 300, NA)
)

test_that("equal rule spreads normal breaks evenly", {
  result <- apply_rule(fake, "equal")
  expect_equal(result$new_layover, c(10, 10, 10, 300, NA))
})

test_that("current rule leaves layovers unchanged", {
  result <- apply_rule(fake, "current")
  expect_equal(result$new_layover, fake$layover)
})

test_that("an unknown rule gives an error", {
  expect_error(apply_rule(fake, "equl"))
})