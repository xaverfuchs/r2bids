#' Validate metadata
#'
#' This function compares the entries within metadata objects with variables in the data and reports mismatches.
#' Only entries that describe a variable (lists with fields like Description, Levels or Units) are compared;
#' general fields with a single value, like TaskName or TaskDescription, are skipped.
#'
#' @param meta_data An object of class "metadata" (see [create_meta_data()]) or a plain named list with one entry per variable.
#' @param ... Any number of data sets provided as data.frames. Usually this would be task data and participant data.
#' @param ignore_variables A character vector of variables to explicitly exclude from the checks. Default is c("session", "task") because they are usually implemented in the file and folder names.
#'
#' @return This function does not return anything but prints a summary of correctly declared and mismatching variables to the console.
#' @export
#'
#' @examples
#' meta_data <- create_meta_data()
#' meta_data <- add_meta_data(meta_data, variable_name = "participant_id", Description = "Identifier for participants in the form of sub-XXX") #add an existing variable
#' meta_data <- add_meta_data(meta_data = meta_data, variable_name = "condition", Levels = list("experimental"="500 ml of pure alcohol", "control"="a sober session"))
#' meta_data <- add_meta_data(meta_data = meta_data, variable_name = "session", Description = "Identifier of the session") #add an ignored variable
#' example_participant_data <- data.frame(participant_id = c("sub-001", "sub-002"), age = c(24, 45), sex=c("male", "female"))
#' example_task_data <- data.frame(participant_id = c("sub-001", "sub-002"), dv_var=c(0.564, 2.123))
#' check_meta_data(meta_data, example_task_data, example_participant_data)
#'

check_meta_data <- function(meta_data, ..., ignore_variables=c("session", "task")) {
  # The meta data can be an object created with create_meta_data() or a plain named list
  if (!is.list(meta_data)) {
    stop("meta_data must be an object created with create_meta_data() or a named list.")
  }
  data_list <- list(...)

  # Collect all variable names from all data frames
  all_data_vars <- unique(unlist(lapply(data_list, names)))

  # Variables declared in meta_data. Only entries that describe a variable (a list with Description, Levels, ...)
  # are compared with the data. Plain values like TaskName = "LID" describe the task, not a variable, and are skipped.
  describes_variable <- sapply(meta_data, is.list)
  meta_vars <- names(meta_data)[describes_variable]

  # Ignore ignore_variables
  all_data_vars <- all_data_vars[!all_data_vars %in% ignore_variables]
  meta_vars <- meta_vars[!meta_vars %in% ignore_variables]

  # Check variables iteratively
  cat("\U0001F50D Validating meta_data against data...\n\n")

  # Check for meta_data variables missing in data
  for (var in meta_vars) {
    if (var %in% all_data_vars) {
      cat("\u2714", var, "...ok\n")
    } else {
      warning(paste("\u26A0 Variable", var, "declared in meta_data but not found in any dataset.\n"))
    }
  }

  # Check for data variables missing in meta_data
  for (var in all_data_vars) {
    if (!(var %in% meta_vars)) {
      warning(paste("\u26A0 Variable", var, "found in data but not declared in meta_data.\n"))
    }
  }
}
