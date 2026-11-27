test_that("write_meta_data works without data_type (bug 11)", {
  dir <- new_bids_dir()
  meta_data <- add_meta_data(create_meta_data(), "rt", Description = "Response time")
  suppressMessages(write_meta_data(meta_data, dir, task_name = "x"))

  expect_true(file.exists(file.path(dir, "task-x_beh.json")))
})

test_that("participants.json is written with Levels", {
  dir <- new_bids_dir()
  meta_data <- add_meta_data(create_meta_data(), "sex",
                             Description = "Sex", Levels = list(m = "male", f = "female"))
  suppressMessages(write_meta_data(meta_data, dir, data_type = "participants"))

  json <- jsonlite::read_json(file.path(dir, "participants.json"))
  expect_equal(json$sex$Levels$m, "male")
})

test_that("check_meta_data accepts a plain named list", {
  meta_data <- list(rt = list(Description = "Response time"))
  data <- data.frame(participant_id = "sub-1", rt = 1)
  expect_silent(capture.output(check_meta_data(meta_data, data, ignore_variables = "participant_id")))
})

test_that("check_meta_data warns about undeclared variables", {
  meta_data <- add_meta_data(create_meta_data(), "rt", Description = "Response time")
  data <- data.frame(rt = 1, acc = 1)
  expect_warning(capture.output(check_meta_data(meta_data, data)), "acc")
})

test_that("check_meta_data skips general fields like TaskName", {
  meta_data <- add_meta_data(create_meta_data(), "TaskName", "LID")
  meta_data <- add_meta_data(meta_data, "rt", Description = "Response time")
  data <- data.frame(rt = 1)
  expect_silent(capture.output(check_meta_data(meta_data, data)))
})
