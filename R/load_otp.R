#Functions to read and clean the OTP data

#' Read the OTP data
#'
#' @param path Text: file path to the OTP CSV.
#' @return A data frame with one row per trip per timepoint.
read_otp <- function(path) {
  if (!file.exists(path)) {
    stop("File not found: ", path)
  }  
  read_csv(path)
}

#' Clean the OTP data
#'
#' @param otp_raw Data frame from read_otp().
#' @return Cleaned data frame with IDs as text, no duplicate rows,
#'   plus delay_min and status columns.
clean_otp <- function(otp_raw) {
  otp_raw %>%
    mutate(Route = as.character(Route),
           Trip = as.character(Trip),
           RunId = as.character(RunId),
           delay_min = Delay.Sec / 60,
           status = case_when(delay_min > 5 ~ "Late",
                              delay_min < -1 ~ "Early",
                              TRUE ~ "On time")) %>%
    distinct()
}

