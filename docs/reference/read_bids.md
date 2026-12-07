# Read BIDS-formatted (behavioral) data

This function searches the BIDS directory for all task-related `.tsv`
files and reads the data into R. It handles cases where session folders
are present as well as cases where there are no session folders. Missing
values written as `n/a` (BIDS) or `NA` are read as `NA`. If files
contain different columns, they are combined and the missing columns are
filled with `NA`.

The participant column is called "participant_id" by default, as in the
check and write functions, so that data written with this package are
read back with the same column names. Use `filename_variables` to choose
other names. (Up to version 0.1.0 the default was "participant".)

Physiological recordings (`data_type = "physio"`) are read from the
compressed `_physio.tsv.gz` files; the column names and the timing are
taken from the `_physio.json` file next to each data file. To get the
recording label as a column, add it to the file name variables, for
example `filename_prefixes = c("sub-", "ses-", "recording-")` and
`filename_variables = c("participant_id", "session", "recording")`.

## Usage

``` r
read_bids(
  bids_dir,
  data_type = "beh",
  filename_prefixes = c("sub-", "ses-"),
  filename_variables = c("participant_id", "session"),
  strip_prefixes = F,
  keywords = NULL
)
```

## Arguments

- bids_dir:

  The root directory of the BIDS data set.

- data_type:

  A string defining the data_type for the task files. In BIDS it is
  usually "events" or "beh" (the default) for "behavior". Use "physio"
  to read physiological recordings written with
  [`write_physio_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_physio_tsv.md),
  and "phenotype" to read questionnaires written with
  [`write_phenotype_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_phenotype_tsv.md).

- filename_prefixes:

  A character string defining the variables that are contained in the
  data file name and that should then appear as columns in the data.
  Default is c("sub-", "ses-") assuming that the file name will at least
  contain the participant code and the session.

- filename_variables:

  A character string defining how the variables defined in
  'filename_prefixes' should be called in the data. Default is
  c("participant_id", "session"), the same names the check and write
  functions use.

- strip_prefixes:

  Defines whether or not prefixes like "sub-" should be stripped or
  maintained. Default is FALSE which would maintain the prefixes.

- keywords:

  A vector of keywords that appear in the file names of the task (or
  questionnaire) files to identify them. This can be used when there are
  multiple sessions or tasks that you want to read separately.

## Value

A list containing the participant data and the task data. With
`data_type = "physio"`, the second element is called `physio_data` and
contains one row per sample, with a column `time` (seconds relative to
the start of the task, computed from `StartTime` and
`SamplingFrequency`) and the recorded values. With
`data_type = "phenotype"`, the second element is called `phenotype` and
is a list with one data frame per questionnaire, named after the files
(for example `phenotype$stai`).

## Examples

``` r
example_task_data <- data.frame(participant_id = c("sub-1", "sub-1", "sub-2", "sub-2"),
                   session = c("ses-1", "ses-2", "ses-1", "ses-2"),
                   run = c("run-1", "run-1", "run-1", "run-1"),
                   response_time = c(100, 200, 150, 180))

write_task_tsv(example_task_data, bids_dir = "example_bids", filename_prefixes = c("sub-", "ses-", "task-", "run-"),
               filename_variables = c("participant_id", "session", "RTTask"="task", "run"))
#> Variable task does not exist in the data and will be imputed as RTTask
#> Main BIDS directory successfully created: example_bids
#> Folder successfully created: example_bids/sub-1/ses-1/beh
#> Task data saved: example_bids/sub-1/ses-1/beh/sub-1_ses-1_task-RTTask_run-1_beh.tsv
#> Folder successfully created: example_bids/sub-1/ses-2/beh
#> Task data saved: example_bids/sub-1/ses-2/beh/sub-1_ses-2_task-RTTask_run-1_beh.tsv
#> Folder successfully created: example_bids/sub-2/ses-1/beh
#> Task data saved: example_bids/sub-2/ses-1/beh/sub-2_ses-1_task-RTTask_run-1_beh.tsv
#> Folder successfully created: example_bids/sub-2/ses-2/beh
#> Task data saved: example_bids/sub-2/ses-2/beh/sub-2_ses-2_task-RTTask_run-1_beh.tsv

read_bids(bids_dir = "example_bids")
#> Task data loaded from all task files.
#> Warning: No participants.tsv file found in the BIDS directory.
#> $participants
#> list()
#> 
#> $task_data
#>   participant_id session response_time
#> 1          sub-1   ses-1           100
#> 2          sub-1   ses-2           200
#> 3          sub-2   ses-1           150
#> 4          sub-2   ses-2           180
#> 
#clean up
unlink("example_bids/", recursive = TRUE)


# it is also possible to write to separate sets of behavioral data

example_task_data2 <- data.frame(participant_id = c("sub-1", "sub-1", "sub-2", "sub-2"),
                   session = c("ses-1", "ses-2", "ses-1", "ses-2"),
                   run = c("run-1", "run-1", "run-1", "run-1"),
                   task = c("decisiontask", "decisiontask", "decisiontask", "decisiontask"),
                   accuracy = c(0.6, 0.95, 0.98, 0.67))

write_task_tsv(example_task_data2, bids_dir = "example_bids", filename_prefixes = c("sub-", "ses-", "task-", "run-"),
               filename_variables = c("participant_id", "session", "task", "run"))
#> Main BIDS directory successfully created: example_bids
#> Folder successfully created: example_bids/sub-1/ses-1/beh
#> Task data saved: example_bids/sub-1/ses-1/beh/sub-1_ses-1_task-decisiontask_run-1_beh.tsv
#> Folder successfully created: example_bids/sub-1/ses-2/beh
#> Task data saved: example_bids/sub-1/ses-2/beh/sub-1_ses-2_task-decisiontask_run-1_beh.tsv
#> Folder successfully created: example_bids/sub-2/ses-1/beh
#> Task data saved: example_bids/sub-2/ses-1/beh/sub-2_ses-1_task-decisiontask_run-1_beh.tsv
#> Folder successfully created: example_bids/sub-2/ses-2/beh
#> Task data saved: example_bids/sub-2/ses-2/beh/sub-2_ses-2_task-decisiontask_run-1_beh.tsv

write_task_tsv(example_task_data, bids_dir = "example_bids", filename_prefixes = c("sub-", "ses-", "task-", "run-"),
               filename_variables = c("participant_id", "session", "RTTask"="task", "run"))
#> Variable task does not exist in the data and will be imputed as RTTask
#> Task data saved: example_bids/sub-1/ses-1/beh/sub-1_ses-1_task-RTTask_run-1_beh.tsv
#> Task data saved: example_bids/sub-1/ses-2/beh/sub-1_ses-2_task-RTTask_run-1_beh.tsv
#> Task data saved: example_bids/sub-2/ses-1/beh/sub-2_ses-1_task-RTTask_run-1_beh.tsv
#> Task data saved: example_bids/sub-2/ses-2/beh/sub-2_ses-2_task-RTTask_run-1_beh.tsv
#and then read individually (using the "keywords" argument)
read_bids(bids_dir = "example_bids", keywords="decisiontask")
#> Task data loaded from all task files.
#> Warning: No participants.tsv file found in the BIDS directory.
#> $participants
#> list()
#> 
#> $task_data
#>   participant_id session accuracy
#> 1          sub-1   ses-1     0.60
#> 2          sub-1   ses-2     0.95
#> 3          sub-2   ses-1     0.98
#> 4          sub-2   ses-2     0.67
#> 

#clean up
unlink("example_bids/", recursive = TRUE)
```
