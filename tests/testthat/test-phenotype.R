make_questionnaire <- function() {
  data.frame(participant_id = c("sub-1", "sub-2"), item1 = c(3, 4), item2 = c(2, NA))
}

make_questionnaire_meta <- function() {
  meta_data <- create_meta_data()
  meta_data <- add_meta_data(meta_data, "MeasurementToolMetadata",
                             Description = "Example questionnaire", TermURL = "https://example.org/q")
  meta_data <- add_meta_data(meta_data, "item1", Description = "Item 1")
  meta_data <- add_meta_data(meta_data, "item2", Description = "Item 2")
  meta_data
}

test_that("a questionnaire is written to phenotype/ with n/a for missing values", {
  dir <- new_bids_dir()
  suppressMessages(write_phenotype_tsv(make_questionnaire(), dir, measurement_tool = "example"))

  expect_equal(list.files(dir, recursive = TRUE), c("phenotype/example.json", "phenotype/example.tsv"))
  expect_equal(readLines(file.path(dir, "phenotype", "example.tsv")),
               c("participant_id\titem1\titem2", "sub-1\t3\t2", "sub-2\t4\tn/a"))
})

test_that("the JSON file contains MeasurementToolMetadata and the column descriptions", {
  dir <- new_bids_dir()
  suppressMessages(write_phenotype_tsv(make_questionnaire(), dir, measurement_tool = "example",
                                       meta_data = make_questionnaire_meta()))

  json <- jsonlite::read_json(file.path(dir, "phenotype", "example.json"))
  expect_equal(json$MeasurementToolMetadata$Description, "Example questionnaire")
  expect_equal(json$MeasurementToolMetadata$TermURL, "https://example.org/q")
  expect_equal(json$item1$Description, "Item 1")
})

test_that("participant_id becomes the first column and gets the sub- prefix", {
  dir <- new_bids_dir()
  data <- data.frame(item1 = c(1, 2), participant_id = c(1, 2))
  suppressMessages(write_phenotype_tsv(data, dir, measurement_tool = "example"))

  expect_equal(readLines(file.path(dir, "phenotype", "example.tsv"))[1:2],
               c("participant_id\titem1", "sub-1\t1"))
})

test_that("underscores in participant labels are removed with a warning", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = "B082_VP03", item1 = 1)
  expect_warning(suppressMessages(write_phenotype_tsv(data, dir, measurement_tool = "example")), "B082VP03")
})

test_that("more than one row per participant gives an error", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = c("sub-1", "sub-1"), item1 = c(1, 2))
  expect_error(write_phenotype_tsv(data, dir, measurement_tool = "example"), "one row per participant")
})

test_that("invalid measurement tool names give an error", {
  dir <- new_bids_dir()
  expect_error(write_phenotype_tsv(make_questionnaire(), dir, measurement_tool = "my questionnaire"),
               "letters, numbers and underscores")
})

test_that("a session gives the file name <tool>_ses-<label>.tsv", {
  dir <- new_bids_dir()
  suppressMessages(write_phenotype_tsv(make_questionnaire(), dir, measurement_tool = "example", session = "02"))
  expect_equal(list.files(dir, recursive = TRUE), c("phenotype/example_ses-02.json", "phenotype/example_ses-02.tsv"))
})

test_that("participants from participants.tsv without data get n/a rows", {
  dir <- new_bids_dir()
  suppressMessages(write_participants_tsv(data.frame(participant_id = c("sub-1", "sub-2", "sub-3"),
                                                     age = c(20, 30, 40)), dir))
  expect_message(write_phenotype_tsv(make_questionnaire(), dir, measurement_tool = "example"),
                 "sub-3")
  expect_equal(readLines(file.path(dir, "phenotype", "example.tsv"))[4], "sub-3\tn/a\tn/a")
})

test_that("participants missing from participants.tsv give a warning", {
  dir <- new_bids_dir()
  suppressMessages(write_participants_tsv(data.frame(participant_id = "sub-1", age = 20), dir))
  expect_warning(suppressMessages(write_phenotype_tsv(make_questionnaire(), dir, measurement_tool = "example")),
                 "sub-2")
})

test_that("read_bids reads all questionnaires back as a named list", {
  dir <- new_bids_dir()
  suppressMessages({
    write_participants_tsv(data.frame(participant_id = c("sub-1", "sub-2"), age = c(20, 30)), dir)
    write_phenotype_tsv(make_questionnaire(), dir, measurement_tool = "first")
    write_phenotype_tsv(make_questionnaire(), dir, measurement_tool = "second")
  })
  result <- suppressMessages(read_bids(dir, data_type = "phenotype"))

  expect_named(result, c("participants", "phenotype"))
  expect_named(result$phenotype, c("first", "second"))
  expect_equal(result$phenotype$first$item2, c(2, NA))
  expect_equal(result$phenotype$first$participant_id, c("sub-1", "sub-2"))
})

test_that("read_bids selects questionnaires with keywords", {
  dir <- new_bids_dir()
  suppressMessages({
    write_phenotype_tsv(make_questionnaire(), dir, measurement_tool = "first")
    write_phenotype_tsv(make_questionnaire(), dir, measurement_tool = "second")
  })
  result <- suppressWarnings(suppressMessages(read_bids(dir, data_type = "phenotype", keywords = "second")))
  expect_named(result$phenotype, "second")
})

test_that("questionnaire files are not read as task data", {
  dir <- new_bids_dir()
  suppressMessages({
    write_participants_tsv(data.frame(participant_id = c("sub-1", "sub-2"), age = c(20, 30)), dir)
    write_phenotype_tsv(make_questionnaire(), dir, measurement_tool = "example")
  })
  expect_warning(suppressMessages(read_bids(dir)), "No BIDS task files")
})
