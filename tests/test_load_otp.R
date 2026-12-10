# Tests for R/load_otp.R
# Run from the project folder. Prints "All tests passed" if everything works.

library(tidyverse)
source("R/load_otp.R")

# --- clean_otp(): tiny example with known answers ---
fake <- tibble(
  Route = c(1, 1, 1, 1),
  Trip = c(10, 10, 10, 10),
  RunId = c(5, 5, 5, 5),
  Stop.Sequence = c(1, 2, 3, 3),
  Delay.Sec = c(-120, 0, 600, 600)   # last row is a duplicate on purpose
)
result <- clean_otp(fake)

stopifnot(nrow(result) == 3)                       # duplicate removed
stopifnot(result$delay_min == c(-2, 0, 10))        # seconds -> minutes
stopifnot(is.character(result$Route))              # IDs are text

# --- read_otp(): a wrong path should give an error ---
stopifnot(inherits(try(read_otp("not_a_file.csv"), silent = TRUE), "try-error"))
stopifnot(result$status == c("Early", "On time", "Late"))

cat("All tests passed\n")

