# The workflow from the README, end to end. If this breaks, existing users are affected.

test_that("README example writes and reads back the same data", {
  dir <- new_bids_dir()

  task_data <- data.frame(
    ParticipantID = c(1, 2, 3, 1, 2, 3),
    Session = c(1, 1, 1, 2, 2, 2),
    ResponseTime = c(350, 400, 375, 415, 372, 401),
    Accuracy = c(1, 0, 1, 1, 1, 1)
  )
  participant_data <- data.frame(
    ParticipantID = c(1, 2, 3, 1, 2, 3),
    Sex = c("m", "f", "o", "m", "f", "o"),
    Age = c(21, 32, 27, 21, 32, 27)
  )

  task_checked <- suppressMessages(check_task_data(task_data,
    participant_col = "ParticipantID", session_col = "Session"))
  participants_checked <- suppressMessages(check_participant_data(participant_data,
    participant_col = "ParticipantID", sex_col = "Sex", age_col = "Age"))

  meta_data_task <- create_meta_data()
  meta_data_task <- add_meta_data(meta_data_task, "TaskName", "reaction")
  meta_data_task <- add_meta_data(meta_data_task, "response_time",
                                  Description = "Response time", Units = "ms")

  suppressMessages({
    write_task_tsv(task_checked, dir, data_type = "beh",
      filename_prefixes = c("sub-", "ses-", "task-"),
      filename_variables = c("participant_id", "session", "reaction" = "task"),
      path_prefixes = c("sub-", "ses-"),
      path_variables = c("participant_id", "session"))
    write_participants_tsv(participants_checked, dir)
    write_meta_data(meta_data_task, dir, task_name = "reaction", data_type = "beh")
  })

  files <- list.files(dir, recursive = TRUE)
  expect_true("task-reaction_beh.json" %in% files)
  expect_true("sub-1/ses-01/beh/sub-1_ses-01_task-reaction_beh.tsv" %in% files)
  expect_length(files, 8)

  result <- suppressMessages(read_bids(dir))
  expect_equal(nrow(result$task_data), 6)
  expect_equal(names(result$task_data), c("participant_id", "session", "response_time", "accuracy"))
  expect_equal(sort(result$task_data$response_time), sort(task_data$ResponseTime))
  expect_equal(nrow(result$participants), 3)

  # The participant column has the same name after writing and reading
  expect_equal(sort(unique(result$task_data$participant_id)), sort(unique(task_checked$participant_id)))
})
