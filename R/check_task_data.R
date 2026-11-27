#' Check and adjust the task data before writing task.tsv file
#'
#' @param data A data frame that contains the data set with the (behavioral) task data to be checked.
#' @param participant_col Name of the column containing participant IDs (default is "participant_id").
#' @param session_col Name of the column containing session IDs (default is "session"). Session labels may only contain letters and numbers (other characters are removed with a warning); numbers are written with a leading zero (1 becomes "ses-01"), text labels are kept ("pre" becomes "ses-pre").
#' @param ignore_cols Character vector with variable names to ignore. Sometimes the function will not rename the data in a desirable way (for example when special characters DO have a meaning in a factor). In this case you can ignore variables and rename/recode them manually instead.
#'
#' @description
#' This function checks that certain requirements are met by the data set, including variable names in snake_case,
#' valid participant IDs, and session description. Participant and session labels may only contain letters and numbers;
#' other characters (for example the underscore in "B082_VP01") are removed with a warning. It attempts to convert invalid data and
#' outputs warnings or errors if issues arise.
#'
#' @return A checked and possibly adjusted data frame with the appropriate formatting.
#'
#' @export
#'
#' @examples
#' # Example dataset
#' example_data <- data.frame(ParticipantID = c(1, 2), Bad_Factor=c(NA, ""), Session = c(1, 1), RT = c(435, 876), weird_variable=c("1_2", "3_4"))
#' check_task_data(data = example_data, participant_col = "ParticipantID", session_col = "Session", ignore_cols=c("weird_variable"))

check_task_data <- function(data, participant_col = "participant_id", session_col = "session", ignore_cols = NULL) {
  data <- as.data.frame(data)
  message("\nStep 1: checking variable labels in task data")

  character_cols <- sapply(data, is.character) | sapply(data, is.factor)
  character_cols <- names(data)[character_cols]
  character_cols <- setdiff(character_cols, c(participant_col, session_col, ignore_cols))

  for (i in character_cols) {
    message(paste("checking variable", i))
    if (anyNA(data[[i]])) {
      warning(paste("the variable", i, "contains missing values"))
    }

    # For factors the levels are renamed, for text columns the values themselves.
    # Missing values (NA) stay missing.
    if (is.factor(data[[i]])) {
      orig_labels <- levels(data[[i]])
      renamed_labels <- to_snake_case(orig_labels)
      levels(data[[i]]) <- renamed_labels
    } else {
      orig_labels <- unique(data[[i]][!is.na(data[[i]])])
      renamed_labels <- to_snake_case(orig_labels)
      data[[i]] <- to_snake_case(data[[i]])
    }

    # Report the renamed labels
    for (k in seq_along(orig_labels)) {
      if (orig_labels[k] != renamed_labels[k]) {
        message(paste("renamed variable label:", orig_labels[k], "->", renamed_labels[k]))
      }
    }
  }

  message("\nStep 2: checking participant and session identifiers")

  if (!(participant_col %in% colnames(data))) stop("The specified participant column does not exist in the data.")
  if (!(session_col %in% colnames(data))) stop("The specified session column does not exist in the data.")

  if (participant_col != "participant_id") {
    names(data)[names(data) == participant_col] <- "participant_id"
    message(paste("renamed variable:", participant_col, "-> participant_id"))
  }

  # Labels may only contain letters and numbers; other characters are removed with a warning
  ids_stripped <- gsub("^sub-", "", data[["participant_id"]])
  ids_cleaned <- clean_bids_label(ids_stripped, "participant")

  if (any(data[["participant_id"]] != paste0("sub-", ids_cleaned))) {
    renamed_ids <- paste("sub-", ids_cleaned, sep = "")
    message(paste("renamed ids to", paste(utils::head(unique(renamed_ids)), collapse = ", "), "..."))
    data[["participant_id"]] <- renamed_ids
  }

  if (session_col != "session") {
    names(data)[names(data) == session_col] <- "session"
    message(paste("renamed variable:", session_col, "-> session"))
  }

  # Labels may only contain letters and numbers; other characters are removed with a warning
  ses_original <- gsub("^ses-", "", data[["session"]])
  ses_stripped <- clean_bids_label(ses_original, "session")

  # Rename if some sessions have no "ses-" prefix yet, or if characters were removed
  if (any(!grepl("^ses-", data[["session"]])) || any(ses_original != ses_stripped)) {
    # Numbers get a leading zero (1 -> ses-01), text labels are kept (pre -> ses-pre)
    ses_labels <- ses_stripped
    is_number <- grepl("^[0-9]+$", ses_stripped)
    ses_labels[is_number] <- sprintf("%02d", as.numeric(ses_stripped[is_number]))
    renamed_ses <- paste("ses-", ses_labels, sep = "")
    message(paste("renamed sessions to", paste(utils::head(unique(renamed_ses)), collapse = ", "), "..."))
    data[["session"]] <- renamed_ses
  }

  message("\nStep 3: checking if all variable names are snake_case")
  orig_names <- colnames(data)
  renamed_names <- to_snake_case(orig_names)
  if (!is.null(ignore_cols)) {
    renamed_names[orig_names %in% ignore_cols] <- orig_names[orig_names %in% ignore_cols]
  }
  names(data) <- renamed_names

  renamed_cols_index <- orig_names != renamed_names
  renamed_cols_df <- unique(data.frame(original = orig_names, renamed = renamed_names)[renamed_cols_index, ])
  if (nrow(renamed_cols_df) > 0) {
    for (i in 1:nrow(renamed_cols_df)) {
      message(paste("renamed variable:", renamed_cols_df[i, "original"], "->", renamed_cols_df[i, "renamed"]))
    }
  }

  return(data)
}

