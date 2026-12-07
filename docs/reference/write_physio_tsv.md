# Create BIDS-compliant physiological data files

This function writes continuous recordings (for example skin
temperature, heart rate or respiration) as BIDS physiological data
files. For each file, two files are written:

- `..._physio.tsv.gz`: the samples, compressed, without a header row (as
  required by BIDS). Missing values are written as `n/a`.

- `..._physio.json`: the description of the file, with the sampling
  frequency, the start time and the column names.

## Usage

``` r
write_physio_tsv(
  data,
  bids_dir,
  value_cols,
  time_col = "timestamp",
  task_start_col = NULL,
  meta_data = NULL,
  data_type = "beh",
  filename_prefixes = c("sub-", "ses-", "task-", "recording-"),
  filename_variables = c("participant_id", "session", "task", "recording"),
  path_prefixes = c("sub-", "ses-"),
  path_variables = c("participant_id", "session")
)
```

## Arguments

- data:

  A data frame in long format with one row per sample.

- bids_dir:

  The directory where the BIDS data set will be saved.

- value_cols:

  Character vector with the names of the columns containing the recorded
  values, for example "temp". These become the columns of the physio
  file.

- time_col:

  Name of the column with the time of each sample: either date-times
  (POSIXct) or numbers in seconds. Default is "timestamp".

- task_start_col:

  Name of a column with the start time of the task, in the same format
  as `time_col` (date-times or seconds). It must have one value per
  file. Default is NULL (no task start, StartTime is 0).

- meta_data:

  Optional object of class "metadata" (see
  [`create_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/create_meta_data.md))
  with descriptions that are added to every JSON file, for example the
  description and units of the value columns or the name of the device.

- data_type:

  The folder the files are written to. Default is "beh" (physiological
  recordings in behavioral experiments).

- filename_prefixes:

  Prefixes of the variables in the file names. Default is c("sub-",
  "ses-", "task-", "recording-"). See
  [`write_task_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_task_tsv.md).

- filename_variables:

  Variables providing the labels for the file names. Default is
  c("participant_id", "session", "task", "recording"). As in
  [`write_task_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_task_tsv.md),
  a named vector can give a value for variables that are not in the
  data, for example c("participant_id", "session", "tactile"="task",
  "recording").

- path_prefixes:

  Prefixes of the folders. Default is c("sub-", "ses-"). Without "ses-",
  a warning reminds you that some repositories require a session folder.

- path_variables:

  Variables providing the folder labels. Default is c("participant_id",
  "session").

## Value

This function does not return anything but writes files to the output
directory.

## Details

The data are expected in long format, with one row per sample, as they
usually come from a recording device. Which rows go into which file is
defined by the file name variables, exactly as in
[`write_task_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_task_tsv.md).
If several sensors were recorded independently (for example each with
its own start time), give each sensor its own file by using a
"recording" variable in the file name (for example
"recording-lefthand").

The sampling frequency is computed from the time stamps of each file.
The samples within one file must be evenly spaced; different files may
have different sampling frequencies.

The start time (`StartTime` in BIDS) is the time of the first sample in
seconds, relative to the start of the task. It is negative if the
recording started before the task. If no task start is given, it is set
to 0 (the start of the recording).

## Examples

``` r
example_physio_data <- data.frame(participant_id = "sub-1", session = "ses-01",
                                  recording = rep(c("lefthand", "righthand"), each = 5),
                                  time = rep(0:4, 2),
                                  temp = c(30.1, 30.2, 30.2, 30.3, 30.3, 29.8, 29.8, 29.9, 30.0, 30.0),
                                  task_start = 2)

meta_data <- create_meta_data()
meta_data <- add_meta_data(meta_data, "temp", Description = "Skin temperature", Units = "degC")

write_physio_tsv(example_physio_data, bids_dir = "example_bids", value_cols = "temp",
                 time_col = "time", task_start_col = "task_start", meta_data = meta_data,
                 filename_variables = c("participant_id", "session", "RTTask"="task", "recording"))
#> Variable task does not exist in the data and will be imputed as RTTask
#> Folder successfully created: example_bids/sub-1/ses-01/beh
#> Physio data saved: example_bids/sub-1/ses-01/beh/sub-1_ses-01_task-RTTask_recording-lefthand_physio.tsv.gz
#> Physio data saved: example_bids/sub-1/ses-01/beh/sub-1_ses-01_task-RTTask_recording-righthand_physio.tsv.gz
#clean up
unlink("example_bids/", recursive = TRUE)
```
