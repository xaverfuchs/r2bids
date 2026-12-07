#' Skin temperature, ratings and questionnaire data from the experiment B082
#'
#' Data of three participants from the experiment B082. The file `B082Data.rda` contains five data sets, which are
#' loaded together with `data(B082Data)`:
#' \itemize{
#'   \item `TemperatureData`: the skin temperature recordings, in long format (one row per sample and sensor).
#'   \item `StartTimes`: the start time of the experiment for each participant, taken from the time stamps of
#'     the PsychoPy program that ran the experiment.
#'   \item `Ratings`: ratings of ongoing hand pain and of hand (dis)ownership, before the experiment and after each
#'     block, in long format (one row per rating).
#'   \item `HADS`: the items of the Hospital Anxiety and Depression Scale (HADS), one row per participant.
#'   \item `Demo`: age and sex of the participants.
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
#' Before the experiment and before any tactile stimulation, participants rated their ongoing hand pain separately
#' for each hand on an 11-point numerical rating scale (0 = no pain, 10 = worst imaginable pain), in response to the
#' question "How severe is the pain in your hand?". They then rated hand (dis)ownership with the question "Do you
#' experience your hand as strange or as not belonging to your body?" (0 = completely part of my body,
#' 10 = completely like a foreign body). Both ratings were repeated after each block.
#'
#' The HADS (Zigmond & Snaith, 1983) has 14 items, seven for anxiety and seven for depression, each scored from 0 to
#' 3. The values are scored so that higher values always mean more symptoms (items with reversed wording are already
#' recoded), so the items of a subscale can simply be added up.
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
#' `Ratings`: a tibble with 60 rows and 5 variables:
#' \describe{
#'   \item{participant}{Participant identifier}
#'   \item{timepoint}{When the rating was given: "baseline" (before the experiment) or after the block with the
#'     condition "uncrossed", "crossed", "bothleft" or "bothright"}
#'   \item{scale}{What was rated: "pain" or "disownership"}
#'   \item{hand}{The rated hand: "LH" (left) or "RH" (right)}
#'   \item{rating}{The rating from 0 to 10 (stored as text)}
#' }
#'
#' `HADS`: a tibble with 3 rows and 15 variables:
#' \describe{
#'   \item{participant}{Participant identifier}
#'   \item{hads01_a_tense, ..., hads14_d_leisure}{The 14 HADS items, scored 0 to 3, in the original order. The
#'     letter after the item number gives the subscale: "a" = anxiety, "d" = depression. One participant did not
#'     fill in the questionnaire (all values missing).}
#' }
#'
#' `Demo`: a tibble with 3 rows and 3 variables:
#' \describe{
#'   \item{participant}{Participant identifier}
#'   \item{sex}{Sex of the participant ("female")}
#'   \item{age}{Age in years}
#' }
#'
#' @source Data collected in a behavioral neuroscience experiment by Xaver Fuchs.
#' @name B082Data
#' @aliases TemperatureData StartTimes Ratings HADS Demo
#' @docType data
#' @keywords datasets
#' @references Zigmond, A. S., & Snaith, R. P. (1983). The Hospital Anxiety and Depression Scale.
#'   Acta Psychiatrica Scandinavica, 67(6), 361-370.
#' @seealso [write_physio_tsv()], [write_phenotype_tsv()] and the vignettes "C_Example_with_physiology_data" and
#'   "D_Example_with_ratings_and_questionnaires".
NULL
