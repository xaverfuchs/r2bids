#' Read BIDS-formatted (behavioral) data
#'
#' @param bids_dir The root directory of the BIDS data set.
#' @param data_type A string defining the data_type for the task files. In BIDS it is usually "events" or "beh" (the default) for "behavior".
#'   Use "physio" to read physiological recordings written with [write_physio_tsv()], and "phenotype" to read
#'   questionnaires written with [write_phenotype_tsv()].
#' @param filename_prefixes A character string defining the variables that are contained in the data file name and that should then appear as columns in the data. Default is c("sub-", "ses-") assuming that the file name will at least contain the participant code and the session.
#' @param filename_variables A character string defining how the variables defined in 'filename_prefixes' should be called in the data. Default is c("participant_id", "session"), the same names the check and write functions use.
#' @param strip_prefixes Defines whether or not prefixes like "sub-" should be stripped or maintained. Default is FALSE which would maintain the prefixes.
#' @param keywords A vector of keywords that appear in the file names of the task (or questionnaire) files to identify them. This can be used when there are multiple sessions or tasks that you want to read separately.
#'
#' @return A list containing the participant data and the task data. With `data_type = "physio"`, the second element
#'   is called `physio_data` and contains one row per sample, with a column `time` (seconds relative to the start of
#'   the task, computed from `StartTime` and `SamplingFrequency`) and the recorded values. With
#'   `data_type = "phenotype"`, the second element is called `phenotype` and is a list with one data frame per
#'   questionnaire, named after the files (for example `phenotype$stai`).
#' @export
#'
#' @description
#' This function searches the BIDS directory for all task-related `.tsv` files and reads the data into R.
#' It handles cases where session folders are present as well as cases where there are no session folders.
#' Missing values written as `n/a` (BIDS) or `NA` are read as `NA`. If files contain different columns,
#' they are combined and the missing columns are filled with `NA`.
#'
#' The participant column is called "participant_id" by default, as in the check and write functions, so that data
#' written with this package are read back with the same column names. Use `filename_variables` to choose other names.
#' (Up to version 0.1.0 the default was "participant".)
#'
#' Physiological recordings (`data_type = "physio"`) are read from the compressed `_physio.tsv.gz` files; the column
#' names and the timing are taken from the `_physio.json` file next to each data file. To get the recording label as a
#' column, add it to the file name variables, for example
#' `filename_prefixes = c("sub-", "ses-", "recording-")` and `filename_variables = c("participant_id", "session", "recording")`.
#'
#' @examples
#' example_task_data <- data.frame(participant_id = c("sub-1", "sub-1", "sub-2", "sub-2"),
#'                    session = c("ses-1", "ses-2", "ses-1", "ses-2"),
#'                    run = c("run-1", "run-1", "run-1", "run-1"),
#'                    response_time = c(100, 200, 150, 180))
#'
#' write_task_tsv(example_task_data, bids_dir = "example_bids", filename_prefixes = c("sub-", "ses-", "task-", "run-"),
#'                filename_variables = c("participant_id", "session", "RTTask"="task", "run"))
#'
#' read_bids(bids_dir = "example_bids")
#' #clean up
#' unlink("example_bids/", recursive = TRUE)
#'
#'
#' # it is also possible to write to separate sets of behavioral data
#'
#' example_task_data2 <- data.frame(participant_id = c("sub-1", "sub-1", "sub-2", "sub-2"),
#'                    session = c("ses-1", "ses-2", "ses-1", "ses-2"),
#'                    run = c("run-1", "run-1", "run-1", "run-1"),
#'                    task = c("decisiontask", "decisiontask", "decisiontask", "decisiontask"),
#'                    accuracy = c(0.6, 0.95, 0.98, 0.67))
#'
#' write_task_tsv(example_task_data2, bids_dir = "example_bids", filename_prefixes = c("sub-", "ses-", "task-", "run-"),
#'                filename_variables = c("participant_id", "session", "task", "run"))
#'
#' write_task_tsv(example_task_data, bids_dir = "example_bids", filename_prefixes = c("sub-", "ses-", "task-", "run-"),
#'                filename_variables = c("participant_id", "session", "RTTask"="task", "run"))
#' #and then read individually (using the "keywords" argument)
#' read_bids(bids_dir = "example_bids", keywords="decisiontask")
#'
#' #clean up
#' unlink("example_bids/", recursive = TRUE)

read_bids <- function(bids_dir, data_type="beh", filename_prefixes=c("sub-", "ses-"), filename_variables=c("participant_id", "session"), strip_prefixes=F, keywords=NULL) {

  # Settings for reading BIDS tsv files:
  # - "n/a" is missing (and "NA", which older versions of r2bids wrote)
  # - no quote characters, so values like "don't" are read as they are
  # - no comment character, so values like "item #3" are read as they are
  # - column names are kept exactly as they are
  read_tsv_file <- function(file, header = TRUE, ...) {
    utils::read.table(file, sep = "\t", header = header, na.strings = c("n/a", "NA"),
               quote = "", comment.char = "", check.names = FALSE,
               stringsAsFactors = FALSE, ...)
  }

  # Read one physio file. The column names come from "Columns" in the JSON file, and a column "time"
  # (seconds relative to the start of the task) is computed from "StartTime" and "SamplingFrequency".
  read_physio_file <- function(file) {
    json_file <- sub("\\.tsv\\.gz$", ".json", file)
    if (!file.exists(json_file)) {
      stop(paste("Error: No JSON file found for physio file:", file))
    }
    sidecar <- jsonlite::read_json(json_file, simplifyVector = TRUE)

    physio_data <- tryCatch({
      read_tsv_file(file, header = FALSE, col.names = sidecar$Columns, colClasses = "character")
    }, error = function(e) {
      stop(paste("Error: Failed to read physio file:", file, ". Reason:", e$message))
    })

    time <- sidecar$StartTime + (seq_len(nrow(physio_data)) - 1) / sidecar$SamplingFrequency
    return(data.frame(time = time, physio_data, check.names = FALSE))
  }

  # Read participants.tsv (used for all data types)
  read_participants <- function() {
    participants_file <- file.path(bids_dir, "participants.tsv")
    if (!file.exists(participants_file)) {
      warning("No participants.tsv file found in the BIDS directory.")
      return(list()) # empty object
    }
    participants_data <- tryCatch({
      read_tsv_file(participants_file)
    }, error = function(e) {
      stop(paste("Error: Failed to read participants.tsv file. Reason:", e$message))
    })
    message("Participants data loaded from: ", participants_file)
    return(participants_data)
  }

  # Questionnaires: one file per questionnaire in the phenotype/ folder, returned as a list of data frames
  if (data_type == "phenotype") {
    phenotype_files <- list.files(file.path(bids_dir, "phenotype"), pattern = "\\.tsv$", full.names = TRUE)
    for (i in keywords) {
      phenotype_files <- phenotype_files[grep(i, basename(phenotype_files))]
    }
    if (length(phenotype_files) == 0) {
      warning("No questionnaire files found in the phenotype/ folder.")
    }

    phenotype_data <- list()
    for (file in phenotype_files) {
      measurement_tool <- sub("\\.tsv$", "", basename(file))
      phenotype_data[[measurement_tool]] <- read_tsv_file(file)
    }
    if (length(phenotype_files) > 0) {
      message("Questionnaire data loaded: ", paste(names(phenotype_data), collapse = ", "))
    }

    return(list(
      participants = read_participants(),
      phenotype = phenotype_data
    ))
  }

  # Physiological data are stored differently: compressed files without header,
  # with the column names and the timing in a JSON file next to each data file
  is_physio <- data_type == "physio"

  # Search for all task-related .tsv files recursively
  if (is_physio) {
    file_pattern <- "_physio\\.tsv\\.gz$"
  } else {
    file_pattern <- paste0("_", data_type, "\\.tsv$")
  }
  task_files <- list.files(bids_dir, pattern = file_pattern, recursive = TRUE, full.names = TRUE)

  if (!is.null(keywords)) {
    # recursively check that all filename prefixes are present
    for (i in keywords) {
      task_files <- task_files[grep(i, task_files)]
    }
  }


  # check that there are files, and if so, read them one by one
  if (length(task_files) == 0) {
    warning("No BIDS task files found for the specified task and file suffix.")
    all_task_data <- list() # empty object
  } else {
    # Initialize an empty list to store task data
    task_data_list <- list()
    missing_prefixes <- c()

    # Loop through each task file
    for (file in task_files) {
      # Read the task file. All columns are read as text first; the types are set
      # after combining all files, so that a column gets the same type in all files.
      if (is_physio) {
        task_data <- read_physio_file(file)
      } else {
        task_data <- tryCatch({
          read_tsv_file(file, colClasses = "character")
        }, error = function(e) {
          stop(paste("Error: Failed to read task file:", file, ". Reason:", e$message))
        })
      }

      # Extract participant and session info from the file path
      file_variables <- unlist(strsplit(basename(file), split = "_")) # By convention the variables are separated by _

      # Add variable to the data
      for (i in 1:length(filename_prefixes)) {
        var <- filename_prefixes[i]
        var_name <- filename_variables[i]
        value <- grep(paste0("^", var), file_variables, value = TRUE)[1]
        if (is.na(value)) {
          missing_prefixes <- c(missing_prefixes, var)
        } else if (strip_prefixes==T) {
          value <- sub(paste0("^", var), "", value)
        }
        task_data[, var_name] <- value
      }

      # Append the task data to the list
      task_data_list[[length(task_data_list) + 1]] <- task_data
    }

    if (length(missing_prefixes) > 0) {
      warning(paste("Some file names do not contain the prefix(es)", paste(unique(missing_prefixes), collapse = ", "),
                    "- the corresponding column is set to NA for these files."))
    }

    # Combine all task data into one data frame. Columns missing in some files are filled with NA.
    all_task_data <- as.data.frame(dplyr::bind_rows(task_data_list))

    # Set the column types (numbers become numeric etc.), except for the columns from the file names
    data_columns <- setdiff(names(all_task_data), filename_variables)
    all_task_data[data_columns] <- utils::type.convert(all_task_data[data_columns], as.is = TRUE)

    # Do some rearrangements
    all_task_data <- all_task_data[, c(filename_variables, data_columns), drop = FALSE]

    # Report on progress
    message("Task data loaded from all task files.")

  }

  # Read the participants.tsv file
  participants_data <- read_participants()

  # Return a list with participants data and the task data (or the physio data)
  if (is_physio) {
    return(list(
      participants = participants_data,
      physio_data = all_task_data
    ))
  }
  return(list(
    participants = participants_data,
    task_data = all_task_data
  ))
}
