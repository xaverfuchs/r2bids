test_that("relabelling a text column with NA works and keeps NA (bug 9)", {
  data <- data.frame(participant_id = 1:3, session = 1, cond = c("Cond A", NA, "Cond B"))
  result <- suppressWarnings(suppressMessages(check_task_data(data)))

  expect_equal(result$cond, c("cond_a", NA, "cond_b"))
})

test_that("a text column with NA still gives the missing-values warning", {
  data <- data.frame(participant_id = 1:2, session = 1, cond = c("a", NA))
  expect_warning(suppressMessages(check_task_data(data)), "missing values")
})

test_that("relabelling a factor column works and keeps it a factor (bug 10)", {
  data <- data.frame(participant_id = 1:2, session = 1, cond = factor(c("Cond A", "Cond B")))
  result <- suppressMessages(check_task_data(data))

  expect_s3_class(result$cond, "factor")
  expect_equal(as.character(result$cond), c("cond_a", "cond_b"))
})

test_that("alphanumeric session labels are allowed (bug 14)", {
  data <- data.frame(participant_id = 1, session = c("pre", "ses-post"), rt = 1)
  result <- suppressMessages(check_task_data(data))

  expect_equal(result$session, c("ses-pre", "ses-post"))
})

test_that("numeric sessions are still zero-padded as before", {
  data <- data.frame(participant_id = 1, session = c(1, 2), rt = 1)
  result <- suppressMessages(check_task_data(data))

  expect_equal(result$session, c("ses-01", "ses-02"))
})

test_that("special characters in session labels are removed with a warning", {
  data <- data.frame(participant_id = 1, session = "pre_1", rt = 1)
  expect_warning(result <- suppressMessages(check_task_data(data)), "pre_1 -> pre1")
  expect_equal(result$session, "ses-pre1")
})

test_that("special characters in participant labels are removed with a warning", {
  data <- data.frame(participant_id = c("B082_VP01", "B082_VP02"), session = 1, rt = 1)
  expect_warning(result <- suppressMessages(check_task_data(data)), "B082_VP01 -> B082VP01")
  expect_equal(result$participant_id, c("sub-B082VP01", "sub-B082VP02"))
})

test_that("labels that would become identical after cleaning give an error", {
  data <- data.frame(participant_id = c("VP_1", "VP1"), session = 1, rt = 1)
  expect_error(suppressWarnings(suppressMessages(check_task_data(data))), "same label")
})

test_that("sessions that already have a prefix are left as they are", {
  data <- data.frame(participant_id = 1, session = c("ses-1", "ses-2"), rt = 1)
  expect_equal(suppressMessages(check_task_data(data))$session, c("ses-1", "ses-2"))
})
