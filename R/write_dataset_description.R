#' Write the dataset description of a BIDS data set
#'
#' This function writes `dataset_description.json`, the file at the top level of every BIDS data set that describes
#' the data set as a whole: its name, the BIDS version, the authors and, optionally, further information such as
#' funding, ethics approvals or a license.
#'
#' Further fields are given with their BIDS names, for example `Funding`, `EthicsApprovals`, `License`,
#' `HowToAcknowledge`, `ReferencesAndLinks`, `DatasetDOI` or `HEDVersion`. Fields that BIDS defines as lists
#' (`Authors`, `Funding`, `EthicsApprovals`, `ReferencesAndLinks`) are always written as lists, even with one entry.
#'
#' Some repositories require more fields than BIDS. The Austrian NeuroCloud, for example, requires `HEDVersion`
#' (also without HED annotations), `Funding` and `EthicsApprovals`.
#'
#' @param bids_dir The directory of the BIDS data set.
#' @param name The name of the data set (`Name` in BIDS).
#' @param authors Character vector with the names of the authors (`Authors` in BIDS). Default is NULL (no authors).
#' @param ... Further fields with their BIDS names, for example `Funding = "Austrian Science Fund, grant XYZ"`.
#' @param bids_version The BIDS version the data set follows. Default is "1.10.1".
#' @param dataset_type "raw" (the default) for raw data or "derivative" for processed data.
#'
#' @return This function does not return anything but writes `dataset_description.json` to the BIDS directory.
#' @export
#'
#' @examples
#' write_dataset_description("example_bids", name = "Reaction time study",
#'                           authors = c("Jane Doe", "John Smith"),
#'                           License = "CC-BY-4.0",
#'                           EthicsApprovals = "Ethics committee of the example university, approval 01/2024")
#' #clean up
#' unlink("example_bids/", recursive = TRUE)

write_dataset_description <- function(bids_dir, name, authors = NULL, ..., bids_version = "1.10.1",
                                      dataset_type = "raw") {

  description <- list(Name = name,
                      BIDSVersion = bids_version,
                      DatasetType = dataset_type)
  if (!is.null(authors)) {
    description$Authors <- authors
  }

  # Further fields, with their BIDS names
  further_fields <- list(...)
  if (length(further_fields) > 0 && (is.null(names(further_fields)) || any(names(further_fields) == ""))) {
    stop("Further fields need names, for example Funding = \"...\".")
  }
  description <- c(description, further_fields)

  # Fields that BIDS defines as lists stay lists in the JSON file, even with one entry. I() prevents that a single
  # entry is written as a plain value.
  for (field in c("Authors", "Funding", "EthicsApprovals", "ReferencesAndLinks")) {
    if (!is.null(description[[field]])) {
      description[[field]] <- I(description[[field]])
    }
  }

  # Create the main BIDS directory if it does not exist
  if (!dir.exists(bids_dir)) {
    dir.create(bids_dir, recursive = TRUE)
    message(paste("Main BIDS directory successfully created:", bids_dir))
  }

  json_file <- file.path(bids_dir, "dataset_description.json")
  jsonlite::write_json(description, json_file, pretty = TRUE, auto_unbox = TRUE)
  message(paste("Dataset description saved:", json_file))
}
