test_that("missing values in participants.tsv are written as n/a (bug 1)", {
  dir <- new_bids_dir()
  suppressMessages(write_participants_tsv(data.frame(participant_id = "sub-1", age = NA), dir))

  expect_equal(readLines(file.path(dir, "participants.tsv")), c("participant_id\tage", "sub-1\tn/a"))
})

test_that("repeated identical rows are written once", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = c("sub-1", "sub-1"), age = c(20, 20))
  suppressMessages(write_participants_tsv(data, dir))

  expect_length(readLines(file.path(dir, "participants.tsv")), 2)
})

test_that("a participant with conflicting values gives a warning (bug 15)", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = c("sub-1", "sub-1"), age = c(20, 21))

  expect_warning(suppressMessages(write_participants_tsv(data, dir)), "sub-1")
})

test_that("check_participant_data warns about conflicting values (bug 15)", {
  data <- data.frame(participant_id = c(1, 1), sex = "m", age = c(20, 21))

  expect_warning(
    suppressMessages(check_participant_data(data, sex_col = "sex", age_col = "age")),
    "sub-1"
  )
})

test_that("check_participant_data removes underscores from participant labels with a warning", {
  data <- data.frame(participant_id = "B082_VP01", sex = "m", age = 20)
  expect_warning(
    result <- suppressMessages(check_participant_data(data, sex_col = "sex", age_col = "age")),
    "B082VP01"
  )
  expect_equal(result$participant_id, "sub-B082VP01")
})
