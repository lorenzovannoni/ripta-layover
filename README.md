# ripta-layover Final Project 
Lorenzo Vannoni and Daniel Killian - Stat 1560 Final Project


## Purpose

A RIPTA driver's shift (a **run**) is several bus trips in a row. The scheduled break between two trips, the **layover**, is the only cushion when a trip ends late; any delay the layover can't absorb spills into the next trip.

**Research question:** if we move layover minutes around within each driver's run, keeping the run's total layover time the same, do fewer riders end up on late buses?

Along the way we check two things the idea depends on:
1. Does a short layover go along with a late start on the next trip?
2. After a late trip, how many trips later is the driver still behind?

## Results

1. **Shorter layovers go with later next trips.** After a 0-5 min layover the next trip starts 3.9 min late on average; after 25+ min, about 1.5. The simple spill model, max(0, end delay - layover), is far too low in every group, so the simulation keeps each trip's real delay and only swaps the spill (`figures/ripple.png`).
2. **A late trip's delay follows the driver.** After a trip ends 5+ min late, the next trip starts 4.3 min late vs. 2.1 after a normal trip; three trips later it is still 3.4 vs. 2.4, with non-overlapping 95% confidence intervals (`figures/fade.png`).
3. **Spreading layovers evenly cuts rider lateness about 6%.** With the same total layover minutes per run, average next-trip lateness per rider drops from 3.16 to 2.98 min (60-min cutoff). Every cutoff we tried helps (`figures/results.png`):

| Rule | Shift-break cutoff | Avg. next-trip lateness per rider (min) | Change |
| --- | --- | --- | --- |
| Current schedule | - | 3.16 | - |
| Equal | 90 min | 2.97 | -0.18 |
| Equal | **60 min (main)** | **2.98** | **-0.18 (-5.6%)** |
| Equal | 45 min | 2.99 | -0.17 |
| Equal | 30 min | 3.03 | -0.13 |

Only about 5% of trips get a different predicted start, because a layover only matters when the trip before it ends later than the layover.

**Limitations:** simulated data for one month; the model passes delay only one trip ahead; trips with unknown ridership get zero weight; Results 1 and 2 show that short layovers and late trips go together, not that one causes the other.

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

This loads and cleans the data, builds the run chains, measures the ripple effect, compares layover rules, saves three plots to `figures/` (`ripple.png`, `fade.png`, `results.png`), and runs the pipeline checks. It takes about 10 seconds.

### What a run looks like

The console prints the result tables, then one line per pipeline check. The layover-rule comparison (`results`) looks like this:

```
  rule    mean_delay weighted_delay max_layover change
1 equal         3.05           2.97          90 -0.182
2 equal         3.05           2.98          60 -0.175
3 equal         3.05           2.99          45 -0.171
4 equal         3.09           3.03          30 -0.127
5 current       3.18           3.16          NA  0
```

`weighted_delay` is the average next-trip lateness per rider in minutes (early counts as 0), `mean_delay` is the same without rider weights, and `change` is the difference from the current schedule. Each pipeline check prints `Test passed` when it works.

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
| Early | More than 1 minute ahead of schedule. |
| On time | Anywhere from 1 minute early to 5 minutes late. |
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
| 6. Weight by riders | `weighted_trips()` | `R/weighted_trips.R` | The chains table plus `next_boardings` (NA when the next trip has no ridership records or there is no next trip) |
| 7. Ripple by layover | `ripple_by_layover()` | `R/ripple_by_layover.R` | One row per layover bucket: actual next-trip delay vs. the simple spill model |
| 8. Delay over later trips | `shift_up()`, `events()` | `R/model.R` | Average start delay 1-3 trips after a late trip vs. a normal trip, with 95% confidence intervals |
| 9. Layover rules | `apply_rule()` | `R/layover_rules.R` | The chains table plus `new_layover` under the current or equal rule |
| 10. Simulate and compare | `simulate_run()`, `optimize_layover()` | `R/simulate.R` | One row per rule and cutoff with predicted lateness and change vs. current |
| 11. Plots | `plot_ripple()`, `plot_fade()`, `plot_results()` | `R/plots.R` | The three figures in `figures/` |

### Key design decisions

- **Layovers over 60 minutes stay put.** About 1% of layovers are four hours or more (lunch or shift breaks). Without a cutoff, the equal rule would spread those hours across the whole run. Every cutoff from 30 to 90 minutes still lowers lateness.
- **Unknown riders are NA, not 0.** 18,040 next trips have no ridership records. A 0 would claim those buses were empty, so they stay NA and get weight 0 in the average.
- **The simulation keeps each trip's real delay** and only swaps the part that spills through the layover, because the spill alone badly under-predicts lateness (Result 1).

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

There are 52 tests across the 9 files, and all pass. To run every test file at once:

```r
for (f in list.files("tests", pattern = "^test_.*\\.R$", full.names = TRUE)) source(f)
```

`run_analysis.R` also runs checks on the real data at the end, every time it runs:

- `run_chains()` and `weighted_trips()` keep all 67,852 trips (no rows added or dropped)
- no layover is negative
- the number of layovers equals trips minus runs (60,256 = 67,852 - 7,596)
- next-trip boardings are never negative
- under the current schedule, the model gives back the real average lateness (3.18 min)

## Repository structure

| Folder / file | What's in it |
| --- | --- |
| `R/` | One file per step; each holds the functions for that step |
| `tests/` | Tests for every function |
| `run_analysis.R` | Runs the whole pipeline in order |
| `explore/`, `first_look.R` | Early exploration scripts (not part of the pipeline) |
| `figures/` | Plots made by `run_analysis.R` (git-ignored; rerun to recreate) |
| `data/` | The CSVs (git-ignored; not in the repo) |


## Collaboration and contributions

We chose the question, wrote the workplan and designed the pipeline together before writing code, agreeing on what each step takes in and hands to the next (one row per trip, one row per run) so the two halves would fit. We then split the work by data set, worked on GitHub, and reviewed each other's pushes. Decisions that touched both halves, like keeping unknown riders as NA, we made together.

| Who | Built (each with its tests) |
| --- | --- |
| Lorenzo Vannoni | OTP side: `load_otp.R`, `chains.R`; `layover_rules.R`, `simulate.R`; `plot_results()`; `run_analysis.R` pipeline checks |
| Daniel Killian | Ridership side: `load_ridership.R`, `run_boardings.R`, `weighted_trips.R`; `ripple_by_layover.R`, `model.R`; `plot_ripple()`, `plot_fade()`; README |
