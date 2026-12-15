# run_analysis.R
# Runs the full RIPTA layover pipeline from raw CSVs to results.
# Before running: put the CSVs in data/ (see README) and open ripta-layover.Rproj.

# ---- Setup ----
library(tidyverse)
library(testthat)
source("R/load_otp.R")
source("R/chains.R")
source("R/load_ridership.R")
source("R/run_boardings.R")
source("R/weighted_trips.R")
source("R/ripple_by_layover.R")   
source("R/model.R")               
source("R/layover_rules.R")
source("R/simulate.R")
source("R/plots.R")
set.seed(1560)   # makes any random steps repeat exactly

otp_path       <- "data/otp_simulated_january.csv"
ridership_path <- "data/ridership_simulated_january.csv"

# ---- Step 1: Load and clean OTP ----
otp       <- read_otp(otp_path)
otp_clean <- clean_otp(otp)

# ---- Step 2: Trip table and run chains ----
trips  <- make_trip_table(otp_clean)
chains <- run_chains(trips)

# ---- Step 3: Load and clean ridership ----
ridership <- read_ridership(ridership_path)
rid_clean <- clean_ridership(ridership)

# ---- Step 4: Boardings per trip ----
boardings <- run_boardings(rid_clean)

# ---- Step 5: Weight each trip by next-trip riders ----
weighted_chain <- weighted_trips(chains, boardings)

# ---- Step 6: Ripple results ----                                     
ripple <- ripple_by_layover(weighted_chain)                            
ripple_events <- events(weighted_chain)                                
ripple                                                                 
ripple_events  

# ---- Step 7: Simulate layover rules ----
results <- optimize_layover(weighted_chain)
results

# ---- Step 8: Plots ----
dir.create("figures", showWarnings = FALSE)
results_plot <- plot_results_fancy(results)
results_plot
ggsave("figures/results.png", results_plot, width = 9, height = 5, dpi = 300)

ripple_plot <- plot_ripple(ripple)
ripple_plot
ggsave("figures/ripple.png", ripple_plot, width = 9, height = 5, dpi = 300)

fade_plot <- plot_fade(ripple_events)
fade_plot
ggsave("figures/fade.png", fade_plot, width = 9, height = 5, dpi = 300)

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

test_that("weighted_trips() doesn't add or remove rows", {
  expect_equal(nrow(weighted_chain), nrow(chains))
})

test_that("next_boardings is never negative", {                       
  expect_true(all(weighted_chain$next_boardings >= 0, na.rm = TRUE))   
})

weighted_chain %>%
  summarise(n_na = sum(is.na(next_boardings))) %>%
  print()

test_that("mean_delay matches reality", {
  expect_equal(results$mean_delay[results$rule == "current"],
               mean(pmax(0, chains$next_start_delay), na.rm = TRUE))
})