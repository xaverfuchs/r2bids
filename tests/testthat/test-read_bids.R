test_that("n/a is read as missing and numbers stay numeric (bug 2)", {
  dir <- new_bids_dir()
  write_lines_to(c("rt", "1.5", "n/a"), dir, "sub-1/ses-01/beh/sub-1_ses-01_task-x_beh.tsv")
  result <- suppressWarnings(suppressMessages(read_bids(dir)))

  expect_type(result$task_data$rt, "double")
  expect_equal(result$task_data$rt, c(1.5, NA))
})

test_that("NA written by older versions is still read as missing", {
  dir <- new_bids_dir()
  write_lines_to(c("rt", "1.5", "NA"), dir, "sub-1/ses-01/beh/sub-1_ses-01_task-x_beh.tsv")
  result <- suppressWarnings(suppressMessages(read_bids(dir)))

  expect_equal(result$task_data$rt, c(1.5, NA))
})

test_that("apostrophes and # in values are read correctly (bug 3)", {
  dir <- new_bids_dir()
  write_lines_to(c("answer\tnote", "don't\titem #3", "yes\tok"), dir,
                 "sub-1/ses-01/beh/sub-1_ses-01_task-x_beh.tsv")
  result <- suppressWarnings(suppressMessages(read_bids(dir)))

  expect_equal(result$task_data$answer, c("don't", "yes"))
  expect_equal(result$task_data$note, c("item #3", "ok"))
})

test_that("column names are kept as they are (bug 4)", {
  dir <- new_bids_dir()
  write_lines_to(c("my-col", "1"), dir, "sub-1/ses-01/beh/sub-1_ses-01_task-x_beh.tsv")
  result <- suppressWarnings(suppressMessages(read_bids(dir)))

  expect_true("my-col" %in% names(result$task_data))
})

test_that("a single filename variable gives a proper column name (bug 7)", {
  dir <- new_bids_dir()
  write_lines_to(c("rt", "1"), dir, "sub-1/beh/sub-1_task-x_beh.tsv")
  result <- suppressWarnings(suppressMessages(
    read_bids(dir, filename_prefixes = "sub-", filename_variables = "participant_id")))

  expect_equal(names(result$task_data), c("participant_id", "rt"))
})

test_that("files with different columns are combined, filling n/a (bug 12)", {
  dir <- new_bids_dir()
  write_lines_to(c("rt", "1"), dir, "sub-1/ses-01/beh/sub-1_ses-01_task-x_beh.tsv")
  write_lines_to(c("rt\tacc", "2\t0"), dir, "sub-2/ses-01/beh/sub-2_ses-01_task-x_beh.tsv")
  result <- suppressWarnings(suppressMessages(read_bids(dir)))

  expect_equal(result$task_data$rt, c(1, 2))
  expect_equal(result$task_data$acc, c(NA, 0))
})

test_that("a file name without a requested prefix gives NA and a warning (bug 16)", {
  dir <- new_bids_dir()
  write_lines_to(c("rt", "1"), dir, "sub-1/beh/sub-1_task-x_beh.tsv")
  write_lines_to(c("participant_id", "sub-1"), dir, "participants.tsv")

  expect_warning(result <- suppressMessages(read_bids(dir)), "ses-")
  expect_true(is.na(result$task_data$session))
})

test_that("read_bids returns plain data frames", {
  dir <- new_bids_dir()
  write_lines_to(c("rt", "1"), dir, "sub-1/ses-01/beh/sub-1_ses-01_task-x_beh.tsv")
  write_lines_to(c("participant_id\tage", "sub-1\tn/a"), dir, "participants.tsv")
  result <- suppressMessages(read_bids(dir))

  expect_s3_class(result$task_data, "data.frame")
  expect_false(inherits(result$task_data, "tbl_df"))
  expect_true(is.na(result$participants$age))
})
