# ripta-layover Final Project 
Lorenzo Vannoni and Daniel Killian - Stat 1560 Final Project


## Do short layovers cause RIPTA buses to start the next trip late, and how many riders does that affect?

## Results 
TBD Once we complete the final analysis 

## Requirements

- RStudio
- Packages

| Package | Used for |
| --- | --- |
| `tidyverse` | Reading the CSVs, cleaning our data, joins and visual plots (`readr`, `dplyr`, `tidyr`, `ggplot2`) |
| `testthat` | Tests in `tests/` and checks in `run_analysis.R` |

Can be installed by

```r
install.packages(c("tidyverse", "testthat"))
```
## How to Run 

1. Put `otp_simulated_january.csv` and `ridership_simulated_january.csv` in a `data/` folder in the project. The folder is git-ignored, so the data is never pushed.
2. Open `ripta-layover.Rproj` in RStudio.
3. Run:

```r
source("run_analysis.R")
```

This loads and cleans the data, builds the run chains, measures the ripple effect, compares layover rules, saves the plot to `figures/results.png`, and runs the pipeline checks.

## Data
The analysis uses two simulated January 2024 datasets provided by Professor Paul which aren't stored in this repo. 

| File | Rows | One row per | Columns used |
| --- | --- | --- | --- |
| `data/otp_simulated_january.csv` | 460,624 | trip per timepoint | `Date`, `Route`, `Trip`, `RunId`, `Direction`, `Stop.Sequence`, `Scheduled.Time`, `Actual.Arrival.Time`, `Delay.Sec` |
| `data/ridership_simulated_january.csv` | 646,831 | boarding | `Date`, `Route`, `Trip`, `RunId`, `Ride.Count` |

## Helpful Definitions 

| Term | Meaning |
| --- | --- |
| Trip | One bus trip on one day, key identifiers are `Date` + `Route` + `Trip`. The same trip numbers repeat across days. |
| Run | All the trips a single bus drives in a day, identified by `Date` + `RunId`. |
| Layover | Number of minutes from a trip's last scheduled stop to the next trip's first scheduled stop in the same run. |
| Slack | Number of minutes from the bus's physical arrival to the next trip's scheduled start. Negative slack means the bus arrived late (after the next trip was due to leave). |
| Start delay | How late a trip left its first stop, in minutes. |
| Late | Greater than 5 minutes behind schedule. |
| Early | Less than 1 minute ahead of schedule. |
| Shock | A trip that ends at least 5 minutes late (used in `events()`). |
| Leftover | Delay the model predicts carries into the next trip: max(0, end delay - layover). |
| Boardings | Total number of riders on a trip (the sum of `Ride.Count`). |
| Next-trip boardings | Riders on the next trip in the same run (people actually affected). |

## General Approach/Pseudocode
Project inputs: OTP data with one row for every trip per point of time
                Ridership data with one row per boarding
1. clean_otp(): cleans the OTP data, sets IDs as text, and computes delays in minutes
2. make_trip_table(): takes the clean OTP data and makes a table with one row per trip
3. run_chains(): orders trips within each run and adds the next trip, the layover (next scheduled start - scheduled end) and slack (next scheduled start - actual end)
4. clean_ridership(): cleans the ridership data, sets IDs as text, and flags missing keys
5. run_boardings(): sums the Ride.Count column for each Date, Route, Trip combination
6. weighted_trips(): adds the number of riders on the next trip in the run
7. ripple_by_layover(): compares actual next-trip delay with the model's leftover, max(0, end delay - layover), by layover length
8. events(): measures how far a late trip's delay carries 1, 2 and 3 trips ahead
9. apply_rule() / simulate_run() / optimize_layover(): reassign layover minutes within each run under different rules and compare the predicted rider-weighted delay
   


## Plan Order 

`run_analysis.R` runs our steps in order. Each single step is a function in `R/` with a corresponding test that is in `tests/`.

| Step | Function | File | Output |
| --- | --- | --- | --- |
| 1. Load OTP | `read_otp()`, `clean_otp()` | `R/load_otp.R` | One row per trip per timepoint, with `delay_min` and `status` |
| 2. Build trips | `make_trip_table()` | `R/chains.R` | One row per trip with scheduled and actual times, start and end delay |
| 3. Chain trips into runs | `run_chains()` | `R/chains.R` | Each trip linked to the next trip in its run, with `layover`, `slack` and `next_start_delay` |
| 4. Load ridership | `read_ridership()`, `clean_ridership()` | `R/load_ridership.R` | One row per boarding, with an `is_missing` flag |
| 5. Count boardings | `run_boardings()` | `R/run_boardings.R` | One row per trip with total `boardings` |
| 6. Weight by riders | `weighted_trips()` | `R/weighted_trips.R` | The chains table plus `next_boardings` |

## Testing
Each function has tests in `tests/`, built on small made-up data with answers we checked by hand. Open the project and run any file, for example:

```r
source("tests/test_chains.R")
```

| Test file | Tests |
| --- | --- |
| `tests/test_load_otp.R` | `read_otp()`, `clean_otp()` |
| `tests/test_chains.R` | `make_trip_table()`, `run_chains()` |
| `tests/test_load_ridership.R` | `read_ridership()`, `clean_ridership()` |
| `tests/test_run_boardings.R` | `run_boardings()` |
| `tests/test_weighted_trips.R` | `weighted_trips()` |
| `tests/test_ripple_by_layover.R` | `ripple_by_layover()` |
| `tests/test_model.R` | `shift_up()`, `events()` |
| `tests/test_layover_rules.R` | `apply_rule()` |
| `tests/test_simulate.R` | `simulate_run()`, `optimize_layover()` |

`run_analysis.R` also runs checks on the real data at the end, for example that no step adds or drops trips and that no layover is negative.

## Repository structure

| Folder / file | What's in it |
| --- | --- |
| `R/` | One file per step; each holds the functions for that step |
| `tests/` | Tests for every function |
| `run_analysis.R` | Runs the whole pipeline in order |
| `explore/` | Early exploration scripts (not part of the pipeline) |
| `figures/` | Plots made by `run_analysis.R` (git-ignored; rerun to recreate) |
| `data/` | The CSVs (git-ignored; not in the repo) |


