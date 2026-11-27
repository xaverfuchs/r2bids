#' Skin temperature data from the experiment B082
#'
#' Skin temperature recordings of three participants from the experiment B082. The file `B082Data.rda` contains
#' two data sets, which are loaded together with `data(B082Data)`:
#' \itemize{
#'   \item `TemperatureData`: the temperature recordings, in long format (one row per sample and sensor).
#'   \item `StartTimes`: the start time of the experiment for each participant, taken from the time stamps of
#'     the PsychoPy program that ran the experiment.
#' }
#'
#' Skin temperature was recorded continuously throughout the experiment using three cableless temperature loggers
#' (iButton DS1922L; Maxim Integrated Products, San Jose, CA, USA) with a resolution of 0.0625 degrees Celsius. Two loggers were
#' attached to the dorsum of each hand, close to the wrist; a third logger was positioned on the posterior neck over
#' the spinous process of the seventh cervical vertebra (C7) as a reference. The loggers were attached during the
#' instruction phase, before the experiment began, to allow for sufficient skin temperature equilibration.
#'
#' The loggers were started by hand one after the other, so each logger has its own start time.
#' The loggers recorded one sample every 5 seconds (0.2 Hz).
#'
#' @format `TemperatureData`: a tibble with 10775 rows and 4 variables:
#' \describe{
#'   \item{participant}{Participant identifier}
#'   \item{bodypart}{Position of the logger: "left hand", "right hand" or "neck"}
#'   \item{temp}{Skin temperature in degrees Celsius}
#'   \item{timestamp}{Date and time of the sample (POSIXct)}
#' }
#'
#' `StartTimes`: a data frame with 3 rows and 2 variables:
#' \describe{
#'   \item{participant}{Participant identifier}
#'   \item{starttime}{Date and time of the start of the experiment (POSIXct)}
#' }
#'
#' @source Data collected in a behavioral neuroscience experiment by Xaver Fuchs.
#' @name B082Data
#' @aliases TemperatureData StartTimes
#' @docType data
#' @keywords datasets
#' @seealso [write_physio_tsv()] and the vignette "C_Example_with_physiology_data".
NULL
