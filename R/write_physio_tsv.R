#' Create BIDS-compliant physiological data files
#'
#' This function writes continuous recordings (for example skin temperature, heart rate or respiration)
#' as BIDS physiological data files. For each file, two files are written:
#' \itemize{
#'   \item `..._physio.tsv.gz`: the samples, compressed, without a header row (as required by BIDS).
#'     Missing values are written as `n/a`.
#'   \item `..._physio.json`: the description of the file, with the sampling frequency, the start time
#'     and the column names.
#' }
#'
#' The data are expected in long format, with one row per sample, as they usually come from a recording device.
#' Which rows go into which file is defined by the file name variables, exactly as in [write_task_tsv()].
#' If several sensors were recorded independently (for example each with its own start time), give each sensor
#' its own file by using a "recording" variable in the file name (for example "recording-lefthand").
#'
#' The sampling frequency is computed from the time stamps of each file. The samples within one file must be
#' evenly spaced; different files may have different sampling frequencies.
#'
#' The start time (`StartTime` in BIDS) is the time of the first sample in seconds, relative to the start of the
#' task. It is negative if the recording started before the task. If no task start is given, it is set to 0
#' (the start of the recording).
#'
#' @param data A data frame in long format with one row per sample.
#' @param bids_dir The directory where the BIDS data set will be saved.
#' @param value_cols Character vector with the names of the columns containing the recorded values,
#'   for example "temp". These become the columns of the physio file.
#' @param time_col Name of the column with the time of each sample: either date-times (POSIXct) or numbers
#'   in seconds. Default is "timestamp".
#' @param task_start_col Name of a column with the start time of the task, in the same format as `time_col`
#'   (date-times or seconds). It must have one value per file. Default is NULL (no task start, StartTime is 0).
#' @param meta_data Optional object of class "metadata" (see [create_meta_data()]) with descriptions that are
#'   added to every JSON file, for example the description and units of the value columns or the name of the device.
#' @param data_type The folder the files are written to. Default is "beh" (physiological recordings in
#'   behavioral experiments).
#' @param filename_prefixes Prefixes of the variables in the file names. Default is
#'   c("sub-", "ses-", "task-", "recording-"). See [write_task_tsv()].
#' @param filename_variables Variables providing the labels for the file names. Default is
#'   c("participant_id", "session", "task", "recording"). As in [write_task_tsv()], a named vector can give a value
#'   for variables that are not in the data, for example c("participant_id", "session", "tactile"="task", "recording").
#' @param path_prefixes Prefixes of the folders. Default is c("sub-", "ses-"). Without "ses-", a warning reminds you
#'   that some repositories require a session folder.
#' @param path_variables Variables providing the folder labels. Default is c("participant_id", "session").
#'
#' @return This function does not return anything but writes files to the output directory.
#' @export
#'
#' @examples
#' example_physio_data <- data.frame(participant_id = "sub-1", session = "ses-01",
#'                                   recording = rep(c("lefthand", "righthand"), each = 5),
#'                                   time = rep(0:4, 2),
#'                                   temp = c(30.1, 30.2, 30.2, 30.3, 30.3, 29.8, 29.8, 29.9, 30.0, 30.0),
#'                                   task_start = 2)
#'
#' meta_data <- create_meta_data()
#' meta_data <- add_meta_data(meta_data, "temp", Description = "Skin temperature", Units = "degC")
#'
#' write_physio_tsv(example_physio_data, bids_dir = "example_bids", value_cols = "temp",
#'                  time_col = "time", task_start_col = "task_start", meta_data = meta_data,
#'                  filename_variables = c("participant_id", "session", "RTTask"="task", "recording"))
#' #clean up
#' unlink("example_bids/", recursive = TRUE)

write_physio_tsv <- function(data, bids_dir, value_cols, time_col = "timestamp", task_start_col = NULL,
                             meta_data = NULL, data_type = "beh",
                             filename_prefixes = c("sub-", "ses-", "task-", "recording-"),
                             filename_variables = c("participant_id", "session", "task", "recording"),
                             path_prefixes = c("sub-", "ses-"),
                             path_variables = c("participant_id", "session")) {

  # Convert data to data frame
  data <- as.data.frame(data)

  # Check that the columns exist
  for (col in c(value_cols, time_col, task_start_col)) {
    if (!col %in% names(data)) {
      stop(sprintf("Column '%s' does not exist in the data.", col))
    }
  }

  # In case the meta_data is an object of class "metadata", remove class to make it writable
  if (inherits(meta_data, "metadata")) {
    meta_data <- unclass(meta_data)
  }

  # Work out the folder and file name of each row (see make_bids_names.R).
  # Labels in file names may only contain letters and numbers; other characters are removed with a warning.
  bids_names <- make_bids_names(data, filename_prefixes, filename_variables, path_prefixes, path_variables)
  data <- bids_names$data

  if (is.null(task_start_col)) {
    message("No task_start_col given: StartTime is set to 0 (the time of the first sample) in all files.")
  }

  for (file_name in unique(bids_names$names)) {
    # Select the rows of this file and sort them by time
    selected_rows <- bids_names$names == file_name
    data_selected <- data[selected_rows, , drop = FALSE]
    data_selected <- data_selected[order(data_selected[[time_col]]), , drop = FALSE]

    # Sampling frequency: computed from the time stamps. The samples must be evenly spaced.
    times <- as.numeric(data_selected[[time_col]]) # date-times become seconds
    if (length(times) < 2) {
      stop(sprintf("File %s has fewer than two samples, so no sampling frequency can be computed.", file_name))
    }
    intervals <- diff(times)
    interval <- stats::median(intervals)
    if (any(abs(intervals - interval) > 0.01 * interval)) {
      stop(sprintf(paste("The samples in %s are not evenly spaced (intervals between %s and %s seconds).",
                         "BIDS physio files need a constant sampling frequency."),
                   file_name, min(intervals), max(intervals)))
    }
    sampling_frequency <- 1 / interval

    # Start time: first sample relative to the start of the task, in seconds
    if (is.null(task_start_col)) {
      start_time <- 0
    } else {
      task_start <- unique(data_selected[[task_start_col]])
      if (length(task_start) != 1 || is.na(task_start)) {
        stop(sprintf("File %s needs exactly one task start time in column '%s'.", file_name, task_start_col))
      }
      start_time <- times[1] - as.numeric(task_start)
    }

    # Directory and file names
    dir_name <- file.path(bids_dir, unique(bids_names$paths[selected_rows]), data_type)
    tsv_file <- file.path(dir_name, paste0(file_name, "_physio.tsv.gz"))
    json_file <- file.path(dir_name, paste0(file_name, "_physio.json"))

    # Create the directory
    if (!dir.exists(dir_name)) {
      dir.create(dir_name, recursive = TRUE)
      message(paste("Folder successfully created:", dir_name))
    }

    # Write the samples: compressed, no header, missing values as "n/a"
    connection <- gzfile(tsv_file, "w")
    utils::write.table(data_selected[, value_cols, drop = FALSE], file = connection, sep = "\t",
                       row.names = FALSE, col.names = FALSE, quote = FALSE, na = "n/a")
    close(connection)

    # Write the description. I() keeps "Columns" a list in the JSON, even with only one column.
    sidecar <- list(SamplingFrequency = sampling_frequency,
                    StartTime = start_time,
                    Columns = I(value_cols))
    sidecar <- c(sidecar, meta_data)
    jsonlite::write_json(sidecar, json_file, pretty = TRUE, auto_unbox = TRUE, digits = NA)

    message(paste("Physio data saved:", tsv_file))
  }
}
