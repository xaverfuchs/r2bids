#' Write BIDS JSON Metadata
#'
#' This function creates a BIDS-compliant JSON metadata file for the task data or the participant data.
#' For participant data, `participant_id`, `age` and `sex` are annotated with standard terms
#' (see the argument `annotations`).
#'
#' @param meta_data A named list containing metadata about the behavioral task.
#' @param bids_dir The directory where the BIDS metadata file will be saved.
#' @param task_name The name of the task to include in the task JSON filename. Default is NULL, which will not add a "task-task_name" prefix. It must be exactly the task label used in the data file names (for example "RTTask" for files named "..._task-RTTask_beh.tsv"); otherwise the JSON file does not apply to these files.
#' @param data_type The data type to include in the JSON filename. Can be "beh" (the default), "participants" or any other prefix.
#' @param annotations Only for `data_type = "participants"`: if TRUE (the default), annotations are added to the
#'   descriptions of `participant_id`, `age` and `sex`, so that the data set can be searched by participant
#'   characteristics (Neurobagel annotations, used for example by the Austrian NeuroCloud). Descriptions, units and
#'   levels you give are kept; existing annotations are not changed. `participant_id` is added if it is not described.
#'
#' @return This function does not return anything but writes a JSON file to the output directory.
#' @export
#'
#' @examples
#' meta_data <- list(response_time = list(Description = "Response time in milliseconds", Units = "ms"))
#' write_meta_data(meta_data = meta_data, bids_dir = "example_bids", task_name = "RTTask", data_type = "beh")
#'
#' #clean up
#' unlink("example_bids/", recursive = TRUE)
#'
write_meta_data <- function(meta_data, bids_dir, task_name=NULL, data_type = c("beh", "participants"), annotations = TRUE) {

  # Create the main BIDS directory if it does not exist
  if (!dir.exists(bids_dir)) {
    dir.create(bids_dir, recursive = TRUE)
    message(paste("Main BIDS directory successfully created:", bids_dir))
  }

  # Use the first data_type if none was chosen (the default is "beh")
  data_type <- data_type[1]

  if (!is.null(task_name)) {
    json_file <- file.path(bids_dir, sprintf("task-%s_%s.json", task_name, data_type))
  }
  if (is.null(task_name)) {
    json_file <- file.path(bids_dir, sprintf("%s.json", data_type))
  }

  # In case the meta_data is an object of class "metadata", remove class to make it writable
  if (inherits(meta_data, "metadata")) {
    meta_data <- unclass(meta_data)
  }

  # participants.json: add the annotations for participant_id, age and sex (see add_neurobagel_annotations.R)
  if (data_type == "participants" && annotations) {
    meta_data <- add_neurobagel_annotations(meta_data, type = "participants")
  }

  # Try to write metadata as a JSON file
  tryCatch({
    jsonlite::write_json(meta_data, json_file, pretty = TRUE, auto_unbox = TRUE)
    message(paste("Metadata JSON saved:", json_file))
  }, error = function(e) {
    stop(paste("Error: Failed to create metadata JSON file. Reason:", e$message))
  })
}
