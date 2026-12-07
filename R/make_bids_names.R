# Internal helper (not exported), used by write_task_tsv() and write_physio_tsv().
#
# Works out, for every row of the data, the folder and the file name it belongs to,
# for example "sub-1/ses-01" and "sub-1_ses-01_task-RTTask".
#
# Returns a list with
#   data:      the data, with variables that were missing filled in (e.g. task = "RTTask")
#   variables: all variables used in folder and file names
#   paths:     the folder of each row (relative to the BIDS directory)
#   names:     the file name of each row (without suffix and extension)

make_bids_names <- function(data, filename_prefixes, filename_variables, path_prefixes, path_variables) {

  # Helper function. For simplicity it is easier to strip prefixes.
  # A prefix is only removed at the very start of a value (so "presub-test" stays as it is).
  strip_prefixes <- function(x, to_replace) {
    pattern <- paste0("^(", paste(to_replace, collapse = "|"), ")")
    return(sub(pattern, "", x))
  }

  # Remove NA from input variables
  filename_prefixes <- stats::na.omit(filename_prefixes)
  filename_variables <- stats::na.omit(filename_variables)
  path_prefixes <- stats::na.omit(path_prefixes)
  path_variables <- stats::na.omit(path_variables)

  # Check that path and name prefixes and variables vectors have equal lengths
  if (length(filename_prefixes) != length(filename_variables)) {
    stop("Error: The numbers of filename prefixes and variables need to match")
  }

  if (length(path_prefixes) != length(path_variables)) {
    stop("Error: The numbers of path prefixes and variables need to match")
  }

  # BIDS allows data sets without session folders, but some repositories require one
  if (!"ses-" %in% path_prefixes) {
    warning(paste("There is no session folder (\"ses-\") in the folder structure. This is valid BIDS,",
                  "but some repositories require a session folder, even if there is only one session."),
            call. = FALSE)
  }

  # Check that all variables are actually in the data and impute if they are not (for example for task)
  all_variables <- c(path_variables, filename_variables)
  for (i in 1:length(all_variables)) {
    var <- all_variables[i]
    if (! var %in% names(data)) {
      value <- names(var)
      if (is.null(value) || value == "") {
        stop(sprintf("Variable '%s' does not exist in the data. Add it to the data or provide a value, for example c(\"MyValue\"=\"%s\").", var, var))
      }
      message(sprintf("Variable %s does not exist in the data and will be imputed as %s", var, value))
      data[, var] <- value
    }
  }

  # Strip all prefixes from the labels, so that values with and without prefix give the same names.
  # Labels may only contain letters and numbers; other characters are removed with a warning.
  labels <- data[, unique(all_variables), drop = FALSE]
  for (var in unique(all_variables)) {
    stripped <- strip_prefixes(labels[, var], to_replace = c(filename_prefixes, path_prefixes))
    labels[, var] <- clean_bids_label(stripped, var)
  }

  # Folder of each row, for example "sub-1/ses-01"
  path_parts <- labels[, path_variables, drop = FALSE]
  for (i in 1:length(path_variables)) {
    path_parts[, i] <- paste0(path_prefixes[i], labels[, path_variables[i]])
  }
  paths <- apply(path_parts, MARGIN = 1, FUN = function(x) paste(x, collapse = .Platform$file.sep))

  # File name of each row, for example "sub-1_ses-01_task-RTTask"
  name_parts <- labels[, filename_variables, drop = FALSE]
  for (i in 1:length(filename_variables)) {
    name_parts[, i] <- paste0(filename_prefixes[i], labels[, filename_variables[i]])
  }
  names <- apply(name_parts, MARGIN = 1, FUN = function(x) paste(x, collapse = "_"))

  return(list(data = data, variables = all_variables, paths = paths, names = names))
}
