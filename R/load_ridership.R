# Functions to read and clean the Ridership data

#' Read the Ridership data
#'
#' @param path Text: file path to the Ridership CSV.
#' @return A data frame with one row per boarding (a rider getting on
#'   the bus), and all original columns retained
read_ridership <- function(path) {
  if (!file.exists(path)) {
    stop("File not found: ", path)
  }  
  read_csv(path)
}

#' Cleaning the Ridership data, preserving the columns 
#'
#' @param ridership_raw Data frame from read_ridership().
#' @return Clean data frame, containing all of the same information as 
#' read_ridership. The class of "Date" becomes a date, "Route" and "Trip" 
#' go from numeric to characters, and we add a missing flag if Date, Route,
#' or Trip are missing. 
clean_ridership <- function(ridership_raw) {
  ridership_raw %>%
    distinct() %>%
    mutate(Date = as.Date(Date),
           Trip = as.character(Trip),
           Route = as.character(Route),
           RunId = as.character(RunId),
           is_missing = if_any(c(Date, Route, Trip), is.na))
}

