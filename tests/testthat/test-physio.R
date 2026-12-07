# A small physio data set: two sensors per participant, started at different times,
# participant 2 sampled every 5 s instead of every 1 s (as in the B082 example data)
make_physio_example <- function() {
  start <- as.POSIXct("2000-01-01 10:00:00", tz = "UTC")
  data <- rbind(
    data.frame(participant_id = "sub-1", session = "ses-01", recording = "lefthand",
               timestamp = start + 0:3, temp = c(30, 30.0625, NA, 30.125)),
    data.frame(participant_id = "sub-1", session = "ses-01", recording = "righthand",
               timestamp = start + 10 + 0:3, temp = c(29, 29, 29.0625, 29.125)),
    data.frame(participant_id = "sub-2", session = "ses-01", recording = "lefthand",
               timestamp = start + 5 * 0:3, temp = c(31, 31, 31, 31))
  )
  data$task_start <- start + 60
  data
}

write_physio_example <- function(dir, data = make_physio_example(), ...) {
  suppressMessages(write_physio_tsv(data, dir, value_cols = "temp", task_start_col = "task_start",
    filename_variables = c("participant_id", "session", "tactile" = "task", "recording"), ...))
}

test_that("one compressed data file and one JSON file are written per sensor", {
  dir <- new_bids_dir()
  write_physio_example(dir)

  files <- sort(list.files(dir, recursive = TRUE))
  expect_equal(files, c(
    "sub-1/ses-01/beh/sub-1_ses-01_task-tactile_recording-lefthand_physio.json",
    "sub-1/ses-01/beh/sub-1_ses-01_task-tactile_recording-lefthand_physio.tsv.gz",
    "sub-1/ses-01/beh/sub-1_ses-01_task-tactile_recording-righthand_physio.json",
    "sub-1/ses-01/beh/sub-1_ses-01_task-tactile_recording-righthand_physio.tsv.gz",
    "sub-2/ses-01/beh/sub-2_ses-01_task-tactile_recording-lefthand_physio.json",
    "sub-2/ses-01/beh/sub-2_ses-01_task-tactile_recording-lefthand_physio.tsv.gz"
  ))
})

test_that("the data file has no header and uses n/a for missing values", {
  dir <- new_bids_dir()
  write_physio_example(dir)

  lines <- readLines(find_file(dir, "sub-1_.*lefthand_physio.tsv.gz$")) # readLines decompresses
  expect_equal(lines, c("30", "30.0625", "n/a", "30.125"))
})

test_that("SamplingFrequency, StartTime and Columns are written to the JSON file", {
  dir <- new_bids_dir()
  write_physio_example(dir)

  left <- jsonlite::read_json(find_file(dir, "sub-1_.*lefthand_physio.json$"))
  right <- jsonlite::read_json(find_file(dir, "sub-1_.*righthand_physio.json$"))
  slow <- jsonlite::read_json(find_file(dir, "sub-2_.*lefthand_physio.json$"))

  expect_equal(left$SamplingFrequency, 1)
  expect_equal(slow$SamplingFrequency, 0.2)
  expect_equal(left$StartTime, -60)   # recording started 60 s before the task
  expect_equal(right$StartTime, -50)  # this sensor was started 10 s later
  expect_equal(left$Columns, list("temp"))  # a list (JSON array), even with one column
})

test_that("metadata is added to every JSON file", {
  dir <- new_bids_dir()
  meta_data <- add_meta_data(create_meta_data(), "temp", Description = "Skin temperature", Units = "degC")
  write_physio_example(dir, meta_data = meta_data)

  json <- jsonlite::read_json(find_file(dir, "sub-2_.*physio.json$"))
  expect_equal(json$temp$Units, "degC")
})

test_that("StartTime is 0 without a task start, with a message", {
  dir <- new_bids_dir()
  expect_message(
    write_physio_tsv(make_physio_example(), dir, value_cols = "temp",
                     filename_variables = c("participant_id", "session", "tactile" = "task", "recording")),
    "StartTime is set to 0"
  )
  json <- jsonlite::read_json(find_file(dir, "sub-1_.*lefthand_physio.json$"))
  expect_equal(json$StartTime, 0)
})

test_that("time can also be given in seconds instead of date-times", {
  dir <- new_bids_dir()
  data <- data.frame(participant_id = "sub-1", session = "ses-01", recording = "neck",
                     seconds = c(100, 100.5, 101, 101.5), temp = 30, task_start = 110)
  suppressMessages(write_physio_tsv(data, dir, value_cols = "temp", time_col = "seconds",
    task_start_col = "task_start", filename_variables = c("participant_id", "session", "x" = "task", "recording")))

  json <- jsonlite::read_json(find_file(dir, "physio.json$"))
  expect_equal(json$SamplingFrequency, 2)
  expect_equal(json$StartTime, -10)
})

test_that("unsorted samples are sorted by time before writing", {
  dir <- new_bids_dir()
  data <- make_physio_example()
  write_physio_example(dir, data = data[nrow(data):1, ])

  expect_equal(readLines(find_file(dir, "sub-1_.*lefthand_physio.tsv.gz$")), c("30", "30.0625", "n/a", "30.125"))
})

test_that("unevenly spaced samples give a clear error", {
  dir <- new_bids_dir()
  data <- make_physio_example()
  data$timestamp[2] <- data$timestamp[2] + 0.5
  expect_error(write_physio_example(dir, data = data), "not evenly spaced")
})

test_that("more than one task start in a file gives a clear error", {
  dir <- new_bids_dir()
  data <- make_physio_example()
  data$task_start[1] <- data$task_start[1] + 1
  expect_error(write_physio_example(dir, data = data), "exactly one task start")
})

test_that("labels like 'left hand' are cleaned with a warning", {
  dir <- new_bids_dir()
  data <- make_physio_example()
  data$recording[data$recording == "lefthand"] <- "left hand"
  expect_warning(write_physio_example(dir, data = data), "left hand -> lefthand")
  expect_length(find_file(dir, "recording-lefthand_physio.tsv.gz$"), 2)
})

test_that("read_bids reads physio data back, with time relative to the task start", {
  dir <- new_bids_dir()
  write_physio_example(dir)

  result <- suppressWarnings(suppressMessages(read_bids(dir, data_type = "physio",
    filename_prefixes = c("sub-", "ses-", "recording-"),
    filename_variables = c("participant_id", "session", "recording"))))
  physio <- result$physio_data

  expect_equal(names(physio), c("participant_id", "session", "recording", "time", "temp"))
  expect_equal(nrow(physio), 12)

  left <- physio[physio$participant_id == "sub-1" & physio$recording == "recording-lefthand", ]
  expect_equal(left$time, c(-60, -59, -58, -57))
  expect_equal(left$temp, c(30, 30.0625, NA, 30.125))

  slow <- physio[physio$participant_id == "sub-2", ]
  expect_equal(slow$time, c(-60, -55, -50, -45))
})

test_that("read_bids without physio still returns task_data as before", {
  dir <- new_bids_dir()
  write_physio_example(dir)
  result <- suppressWarnings(suppressMessages(read_bids(dir)))
  expect_named(result, c("participants", "task_data"))
})
