# Internal helper (not exported), used by the check and write functions.
#
# BIDS labels (the part after "sub-", "ses-", "task-", ...) may only contain letters and numbers.
# This function removes all other characters (for example "B082_VP01" becomes "B082VP01")
# and gives a warning that shows what was changed.
#
# values: the labels without prefix
# what:   a short name for the warning, for example "participant"

clean_bids_label <- function(values, what) {
  values <- as.character(values)
  cleaned <- gsub("[^a-zA-Z0-9]", "", values)

  # Report the changed labels (only the first few, to keep the warning short)
  changed <- !is.na(values) & values != cleaned
  if (any(changed)) {
    examples <- unique(paste(values[changed], "->", cleaned[changed]))
    warning(paste0("BIDS labels may only contain letters and numbers. ",
                   "Other characters were removed from the ", what, " labels: ",
                   paste(utils::head(examples, 3), collapse = ", "),
                   if (length(examples) > 3) ", ..." else ""), call. = FALSE)
  }

  # Two different labels must not become the same label
  originals <- unique(values[!is.na(values)])
  if (length(unique(gsub("[^a-zA-Z0-9]", "", originals))) < length(originals)) {
    stop(paste("After removing characters that are not letters or numbers, different", what,
               "labels would become the same label. Please recode them by hand."))
  }

  if (any(!is.na(cleaned) & cleaned == "")) {
    stop(paste("Some", what, "labels are empty or contain no letters or numbers."))
  }

  return(cleaned)
}
