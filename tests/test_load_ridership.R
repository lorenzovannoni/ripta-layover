# Tests for read_ridership() and clean_ridership()

# To run it: Open ripta-layover.Rproj in RStudio, then run
# source("tests/test_load_ridership.R")
# Each test_that() prints "Test passed" if it works, or an error
# saying which check failed and why.

library(tidyverse)
library(testthat)
source("R/load_ridership.R")

# Made up raw data that we are able to check by hand. Expect to see  Row 2 
# is an exact copy of row 1, meaning distinct() should drop it (6 rows to 5).
# Row 5 is missing Trip and row 6 is missing Data meaning is_missing should 
# return TRUE Route, Trip and RunId start as numbers initally in the raw 
fake_raw <- tibble(
  Date = c("2024-01-02", "2024-01-02", "2024-01-02",
           "2024-01-03", "2024-01-03", NA),
  Route = c(1, 1, 1, 2, 2, 1),
  Trip = c(10, 10, 11, 20, NA, 12),
  RunId = c(100, 100, 101, 200, 200, 102),
  Ride.Count = c(1, 1, 2, 1, 1, 1)
)

clean <- clean_ridership(fake_raw)

# read_ridership()

test_that("read_ridership() stops with a clear message if the file is missing", {
  expect_error(read_ridership("no_such_file.csv"), "File not found")
})

test_that("read_ridership() reads every row and column of the CSV", {
  tmp <- tempfile(fileext = ".csv")
  write_csv(fake_raw, tmp)
  raw <- suppressMessages(read_ridership(tmp))
  expect_equal(nrow(raw), 6)
  expect_equal(names(raw), names(fake_raw))
})

# clean_ridership()

test_that("clean_ridership() removes exact duplicate rows", {
  # Row 2 copies row 1, so 6 rows become 5
  expect_equal(nrow(clean), 5)
})

test_that("clean_ridership() keeps every column and adds is_missing", {
  expect_equal(names(clean), c(names(fake_raw), "is_missing"))
})

test_that("clean_ridership() turns Date into a real date", {
  expect_s3_class(clean$Date, "Date")
  expect_equal(clean$Date[1], as.Date("2024-01-02"))
})

test_that("clean_ridership() turns Route, Trip and RunId into text", {
  expect_type(clean$Route, "character")
  expect_type(clean$Trip, "character")
  expect_type(clean$RunId, "character")
})

test_that("clean_ridership() keeps Trip numbers readable as text", {
  expect_true("10" %in% clean$Trip)
})

test_that("clean_ridership() flags rows missing Date, Route or Trip", {
  expect_equal(clean$is_missing, c(FALSE, FALSE, FALSE, TRUE, TRUE))
})

test_that("is_missing is always TRUE or FALSE, never NA", {
  expect_false(any(is.na(clean$is_missing)))
})

test_that("clean_ridership() does not change Ride.Count", {
  expect_equal(sum(clean$Ride.Count), 6)
})

test_that("read then clean works end to end", {
  tmp <- tempfile(fileext = ".csv")
  write_csv(fake_raw, tmp)
  out <- clean_ridership(suppressMessages(read_ridership(tmp)))
  expect_equal(nrow(out), 5)
  expect_s3_class(out$Date, "Date")
})