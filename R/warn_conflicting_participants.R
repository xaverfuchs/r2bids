# Internal helper (not exported), used by check_participant_data() and write_participants_tsv().
#
# participants.tsv must have exactly one row per participant. Identical repeated rows are fine
# (they are removed when writing), but a participant with different values in different rows
# (for example two different ages) cannot be written correctly. This function warns about that.

warn_conflicting_participants <- function(data) {
  unique_rows <- unique(data)
  conflicting_ids <- unique(unique_rows$participant_id[duplicated(unique_rows$participant_id)])

  if (length(conflicting_ids) > 0) {
    warning(paste("These participants have different values in different rows,",
                  "so participants.tsv would contain more than one row for them:",
                  paste(conflicting_ids, collapse = ", ")), call. = FALSE)
  }
}
