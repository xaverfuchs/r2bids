# Internal helper (not exported), used by write_meta_data() and write_phenotype_tsv().
#
# Adds Neurobagel annotations to the metadata of participant_id, age and sex. These annotations make a data set
# searchable by participant characteristics (for example in the Austrian NeuroCloud). The structure follows the
# examples in the ANC handbook (pages "Participant metadata" and "Questionnaire data", read 2026-12-07).
#
# meta_data: the metadata as a named list (one entry per column)
# type:      "participants" for participants.json, "phenotype" for questionnaire files
#
# Entries that already have "Annotations" are left unchanged. Descriptions, units and levels given by the user are
# kept; only "Annotations" (and a default "Description", if missing) are added.

add_neurobagel_annotations <- function(meta_data, type = "participants") {

  # participant_id is always in the files, so it is always annotated
  # (if it is not described yet, it is added as the first entry)
  meta_data <- unclass(meta_data)
  if (is.null(meta_data$participant_id)) {
    meta_data <- c(list(participant_id = list(Description = "Participant identifier")), meta_data)
  }

  if (is.null(meta_data$participant_id$Annotations)) {
    if (type == "phenotype") {
      meta_data$participant_id$Annotations <- list(
        IsAbout = list(Label = "Subject Unique Identifier", TermURL = "nb:ParticipantID"),
        Identifies = "participant"
      )
    } else {
      meta_data$participant_id$Annotations <- list(
        IsAbout = list(TermURL = "nb:ParticipantID", Label = "Participant ID"),
        VariableType = "Identifier"
      )
    }
  }

  # age and sex: only in participants.json, and only if they are described in the metadata
  if (type == "participants" && is.list(meta_data$age) && is.null(meta_data$age$Annotations)) {
    meta_data$age$Annotations <- list(
      IsAbout = list(TermURL = "nb:Age", Label = "Age"),
      VariableType = "Continuous",
      Format = list(TermURL = "nb:FromFloat", Label = "float"),
      MissingValues = I("n/a")
    )
  }

  if (type == "participants" && is.list(meta_data$sex) && is.null(meta_data$sex$Annotations)) {
    sex_terms <- list(
      f = list(TermURL = "snomed:248152002", Label = "Female"),
      m = list(TermURL = "snomed:248153007", Label = "Male"),
      o = list(TermURL = "snomed:32570681000036106", Label = "Other")
    )
    # Annotate the levels used in the metadata (all three if no levels are given)
    used_levels <- names(meta_data$sex$Levels)
    if (is.null(used_levels)) {
      used_levels <- names(sex_terms)
    }
    meta_data$sex$Annotations <- list(
      IsAbout = list(TermURL = "nb:Sex", Label = "Sex"),
      VariableType = "Categorical",
      Levels = sex_terms[intersect(names(sex_terms), used_levels)],
      MissingValues = I("n/a")
    )
  }

  return(meta_data)
}
