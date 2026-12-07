test_that("dataset_description.json has the required fields and keeps lists as lists", {
  dir <- new_bids_dir()
  suppressMessages(write_dataset_description(dir, name = "Test", authors = "Jane Doe",
                                             Funding = "Grant 1", License = "CC-BY-4.0"))
  json <- jsonlite::read_json(file.path(dir, "dataset_description.json"))

  expect_equal(json$Name, "Test")
  expect_equal(json$BIDSVersion, "1.10.1")
  expect_equal(json$DatasetType, "raw")
  expect_equal(json$Authors, list("Jane Doe"))   # a list, even with one author
  expect_equal(json$Funding, list("Grant 1"))
  expect_equal(json$License, "CC-BY-4.0")        # a single value
})

test_that("further fields without names give an error", {
  expect_error(write_dataset_description(new_bids_dir(), name = "Test", authors = "Jane Doe", "no name"), "need names")
})

test_that("participants.json gets the annotations for participant_id, age and sex", {
  dir <- new_bids_dir()
  meta_data <- create_meta_data()
  meta_data <- add_meta_data(meta_data, "age", Description = "Age", Units = "years")
  meta_data <- add_meta_data(meta_data, "sex", Description = "Sex", Levels = list(f = "female", m = "male"))
  suppressMessages(write_meta_data(meta_data, dir, data_type = "participants"))
  json <- jsonlite::read_json(file.path(dir, "participants.json"))

  expect_equal(names(json)[1], "participant_id")   # added as first entry
  expect_equal(json$participant_id$Annotations$IsAbout$TermURL, "nb:ParticipantID")
  expect_equal(json$participant_id$Annotations$VariableType, "Identifier")
  expect_equal(json$age$Units, "years")             # the user's description is kept
  expect_equal(json$age$Annotations$Format$TermURL, "nb:FromFloat")
  expect_equal(json$age$Annotations$MissingValues, list("n/a"))
  expect_equal(json$sex$Levels$f, "female")
  expect_equal(json$sex$Annotations$IsAbout$TermURL, "nb:Sex")
  expect_named(json$sex$Annotations$Levels, c("f", "m"))   # only the levels that are used
  expect_equal(json$sex$Annotations$Levels$f$TermURL, "snomed:248152002")
})

test_that("annotations can be switched off, and existing annotations are kept", {
  dir <- new_bids_dir()
  meta_data <- add_meta_data(create_meta_data(), "age", Description = "Age", Annotations = list(VariableType = "Mine"))
  suppressMessages(write_meta_data(meta_data, dir, data_type = "participants"))
  json <- jsonlite::read_json(file.path(dir, "participants.json"))
  expect_equal(json$age$Annotations$VariableType, "Mine")

  suppressMessages(write_meta_data(meta_data, dir, data_type = "participants", annotations = FALSE))
  json <- jsonlite::read_json(file.path(dir, "participants.json"))
  expect_null(json$participant_id)
})

test_that("task metadata gets no annotations", {
  dir <- new_bids_dir()
  meta_data <- add_meta_data(create_meta_data(), "age", Description = "Age")
  suppressMessages(write_meta_data(meta_data, dir, task_name = "x", data_type = "beh"))
  json <- jsonlite::read_json(file.path(dir, "task-x_beh.json"))
  expect_null(json$age$Annotations)
  expect_null(json$participant_id)
})

test_that("questionnaire files get the questionnaire version of the participant_id annotation", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = "sub-1", item1 = 1)
  suppressMessages(write_phenotype_tsv(data, dir, measurement_tool = "example"))  # JSON also without meta_data
  json <- jsonlite::read_json(file.path(dir, "phenotype", "example.json"))

  expect_equal(json$participant_id$Annotations$IsAbout$Label, "Subject Unique Identifier")
  expect_equal(json$participant_id$Annotations$Identifies, "participant")
})

test_that("ages above 89 are set to 89 with a warning", {
  data <- data.frame(participant_id = 1:3, sex = "f", age = c(50, 89, 95))
  expect_warning(result <- suppressMessages(check_participant_data(data, sex_col = "sex", age_col = "age")),
                 "set to 89")
  expect_equal(result$age, c(50, 89, 89))
})
