#' Create BIDS-compliant questionnaire (phenotype) files
#'
#' This function writes questionnaire data, or other assessments with one value per participant, to the `phenotype/`
#' folder of a BIDS data set. Each questionnaire gets its own pair of files:
#' \itemize{
#'   \item `phenotype/<measurement_tool>.tsv`: one row per participant, starting with the column `participant_id`,
#'     followed by one column per item (or score). Missing values are written as `n/a`.
#'   \item `phenotype/<measurement_tool>.json`: the description of the questionnaire and its columns.
#' }
#'
#' Participant identifiers are adjusted like in [check_participant_data()]: the prefix "sub-" is added if it is
#' missing, and characters other than letters and numbers are removed with a warning.
#'
#' If the data set already has a `participants.tsv` file, the questionnaire is compared with it:
#' \itemize{
#'   \item Participants in the questionnaire that are not in `participants.tsv` give a warning, because BIDS requires
#'     every participant to be listed there. Write `participants.tsv` first.
#'   \item Participants in `participants.tsv` without questionnaire data get a row with `n/a`, so that the file lists
#'     all participants (some repositories, such as the Austrian NeuroCloud, ask for this).
#' }
#'
#' Ratings that are given repeatedly within a session (for example after each block of a task) are better stored
#' as task data with one row per rating, see [write_task_tsv()].
#'
#' @param data A data frame with one row per participant: a column `participant_id` and one column per item or score.
#' @param bids_dir The directory where the BIDS data set will be saved.
#' @param measurement_tool Name of the questionnaire, used as file name, for example "stai". Letters, numbers and
#'   underscores are allowed.
#' @param meta_data Optional object of class "metadata" (see [create_meta_data()]) or named list describing the
#'   questionnaire and its columns. A description of the questionnaire as a whole can be added as
#'   `MeasurementToolMetadata` with the fields `Description` and (optionally) `TermURL`, see the examples.
#'   Columns with computed scores can be marked with `Derivative = TRUE`.
#' @param annotations If TRUE (the default), `participant_id` is annotated in the JSON file, as required for example by
#'   the Austrian NeuroCloud (Neurobagel annotation). If it is not described in `meta_data`, it is added.
#' @param session Optional session label (for example "01" or "ses-01") for questionnaires that were given in more
#'   than one session. The file is then called `<measurement_tool>_ses-<label>.tsv`. Default is NULL (no session).
#'
#' @return This function does not return anything but writes files to the output directory.
#' @export
#'
#' @examples
#' questionnaire <- data.frame(participant_id = c("sub-1", "sub-2"),
#'                             item1 = c(3, 4),
#'                             item2 = c(2, NA))
#'
#' meta_data <- create_meta_data()
#' meta_data <- add_meta_data(meta_data, "MeasurementToolMetadata",
#'                            Description = "A short example questionnaire with two items.")
#' meta_data <- add_meta_data(meta_data, "item1", Description = "I feel calm.",
#'                            Levels = list("1" = "not at all", "2" = "a little",
#'                                          "3" = "moderately", "4" = "very much"))
#' meta_data <- add_meta_data(meta_data, "item2", Description = "I feel tense.",
#'                            Levels = list("1" = "not at all", "2" = "a little",
#'                                          "3" = "moderately", "4" = "very much"))
#'
#' write_phenotype_tsv(questionnaire, bids_dir = "example_bids", measurement_tool = "example",
#'                     meta_data = meta_data)
#' #clean up
#' unlink("example_bids/", recursive = TRUE)

write_phenotype_tsv <- function(data, bids_dir, measurement_tool, meta_data = NULL, session = NULL, annotations = TRUE) {

  # Convert data to data frame
  data <- as.data.frame(data)

  # Checks of the input
  if (!"participant_id" %in% names(data)) {
    stop("The data need a column 'participant_id' (see check_participant_data()).")
  }
  if (!grepl("^[a-zA-Z0-9_]+$", measurement_tool)) {
    stop("measurement_tool may only contain letters, numbers and underscores, for example \"stai\".")
  }

  # Participant identifiers: add "sub-" if missing; only letters and numbers are allowed
  ids <- clean_bids_label(gsub("^sub-", "", data$participant_id), "participant")
  data$participant_id <- paste0("sub-", ids)

  # One row per participant
  duplicated_ids <- unique(data$participant_id[duplicated(data$participant_id)])
  if (length(duplicated_ids) > 0) {
    stop(paste("A questionnaire file needs exactly one row per participant. These participants have more than one row:",
               paste(duplicated_ids, collapse = ", ")))
  }

  # participant_id as first column
  data <- data[, c("participant_id", setdiff(names(data), "participant_id")), drop = FALSE]

  # Compare with participants.tsv, if it exists
  participants_file <- file.path(bids_dir, "participants.tsv")
  if (file.exists(participants_file)) {
    participants <- utils::read.table(participants_file, sep = "\t", header = TRUE, quote = "",
                                      comment.char = "", stringsAsFactors = FALSE)
    if (!"participant_id" %in% names(participants)) {
      stop("participants.tsv has no column 'participant_id'.")
    }

    not_listed <- setdiff(data$participant_id, participants$participant_id)
    if (length(not_listed) > 0) {
      warning(paste("These participants are not in participants.tsv, but BIDS requires every participant to be listed there:",
                    paste(not_listed, collapse = ", ")), call. = FALSE)
    }

    # Participants without questionnaire data get a row with n/a
    without_data <- setdiff(participants$participant_id, data$participant_id)
    if (length(without_data) > 0) {
      empty_rows <- data[rep(NA, length(without_data)), , drop = FALSE]
      empty_rows$participant_id <- without_data
      data <- rbind(data, empty_rows)
      message(paste("Added rows with n/a for participants without data:", paste(without_data, collapse = ", ")))
    }
  }

  # File names: phenotype/<measurement_tool>.tsv, or phenotype/<measurement_tool>_ses-<label>.tsv
  file_name <- measurement_tool
  if (!is.null(session)) {
    session_label <- clean_bids_label(gsub("^ses-", "", session), "session")
    file_name <- paste0(measurement_tool, "_ses-", session_label)
  }
  phenotype_dir <- file.path(bids_dir, "phenotype")
  tsv_file <- file.path(phenotype_dir, paste0(file_name, ".tsv"))
  json_file <- file.path(phenotype_dir, paste0(file_name, ".json"))

  # Create the directory
  if (!dir.exists(phenotype_dir)) {
    dir.create(phenotype_dir, recursive = TRUE)
    message(paste("Folder successfully created:", phenotype_dir))
  }

  # Write the data (missing values as "n/a", as required by BIDS)
  utils::write.table(data, file = tsv_file, sep = "\t", row.names = FALSE, quote = FALSE, na = "n/a")
  message(paste("Questionnaire data saved:", tsv_file))

  # Write the description (with the annotation of participant_id, see add_neurobagel_annotations.R)
  if (inherits(meta_data, "metadata")) {
    meta_data <- unclass(meta_data)
  }
  if (annotations) {
    meta_data <- add_neurobagel_annotations(meta_data, type = "phenotype")
  }
  if (!is.null(meta_data)) {
    jsonlite::write_json(meta_data, json_file, pretty = TRUE, auto_unbox = TRUE)
    message(paste("Metadata JSON saved:", json_file))
  }
}
