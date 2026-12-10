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