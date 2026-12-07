test_that("missing values are written as n/a (bug 1)", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = "sub-1", session = "ses-01", rt = c(1, NA))
  suppressMessages(write_task_tsv(data, dir,
    filename_prefixes = c("sub-", "ses-", "task-"),
    filename_variables = c("participant_id", "session", "x" = "task")))

  lines <- readLines(find_file(dir, "_beh.tsv$"))
  expect_equal(lines, c("rt", "1", "n/a"))
})

test_that("include_variables keeps a filename variable in the file (bug 5)", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = "sub-1", session = "ses-01", task = "a", rt = 1)
  suppressMessages(write_task_tsv(data, dir,
    filename_prefixes = c("sub-", "ses-", "task-"),
    filename_variables = c("participant_id", "session", "task"),
    include_variables = "task"))

  header <- readLines(find_file(dir, "_beh.tsv$"))[1]
  expect_equal(header, "task\trt")
})

test_that("a single path variable (no sessions) works, with a warning about the missing session folder (bug 6)", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = "sub-1", rt = 1)
  expect_warning(suppressMessages(write_task_tsv(data, dir,
    filename_prefixes = c("sub-", "task-"),
    filename_variables = c("participant_id", "a" = "task"),
    path_prefixes = "sub-",
    path_variables = "participant_id")), "no session folder")

  expect_equal(list.files(dir, recursive = TRUE), "sub-1/beh/sub-1_task-a_beh.tsv")
})

test_that("a missing, unnamed filename variable gives a clear error (bug 8)", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = "sub-1", session = "ses-01", rt = 1)
  expect_error(
    write_task_tsv(data, dir,
      filename_prefixes = c("sub-", "ses-", "task-"),
      filename_variables = c("participant_id", "session", "task")),
    "task"
  )
})

test_that("prefixes are only removed at the start of a value (bug 13)", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = "sub-1", session = "ses-01", task = "presub-test", rt = 1)
  # "sub-" is not removed from the middle; the "-" is removed with a warning because labels must be letters and numbers
  expect_warning(suppressMessages(write_task_tsv(data, dir,
    filename_prefixes = c("sub-", "ses-", "task-"),
    filename_variables = c("participant_id", "session", "task"))), "presub-test -> presubtest")

  expect_match(list.files(dir, recursive = TRUE), "task-presubtest_beh.tsv$")
})

test_that("values with and without prefix give the same file names", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = c("sub-1", "1"), session = c("ses-01", "01"), rt = 1:2)
  suppressMessages(write_task_tsv(data, dir,
    filename_prefixes = c("sub-", "ses-", "task-"),
    filename_variables = c("participant_id", "session", "x" = "task")))

  expect_equal(list.files(dir, recursive = TRUE), "sub-1/ses-01/beh/sub-1_ses-01_task-x_beh.tsv")
})

test_that("underscores in file name labels are removed with a warning", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = "B082_VP01", session = "01", rt = 1)
  expect_warning(suppressMessages(write_task_tsv(data, dir,
    filename_prefixes = c("sub-", "ses-", "task-"),
    filename_variables = c("participant_id", "session", "x" = "task"))), "B082VP01")

  expect_equal(list.files(dir, recursive = TRUE), "sub-B082VP01/ses-01/beh/sub-B082VP01_ses-01_task-x_beh.tsv")
})
