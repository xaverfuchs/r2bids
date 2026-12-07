# Write BIDS JSON Metadata

This function creates a BIDS-compliant JSON metadata file for the task
data or the participant data. For participant data, `participant_id`,
`age` and `sex` are annotated with standard terms (see the argument
`annotations`).

## Usage

``` r
write_meta_data(
  meta_data,
  bids_dir,
  task_name = NULL,
  data_type = c("beh", "participants"),
  annotations = TRUE
)
```

## Arguments

- meta_data:

  A named list containing metadata about the behavioral task.

- bids_dir:

  The directory where the BIDS metadata file will be saved.

- task_name:

  The name of the task to include in the task JSON filename. Default is
  NULL, which will not add a "task-task_name" prefix. It must be exactly
  the task label used in the data file names (for example "RTTask" for
  files named "...\_task-RTTask_beh.tsv"); otherwise the JSON file does
  not apply to these files.

- data_type:

  The data type to include in the JSON filename. Can be "beh" (the
  default), "participants" or any other prefix.

- annotations:

  Only for `data_type = "participants"`: if TRUE (the default),
  annotations are added to the descriptions of `participant_id`, `age`
  and `sex`, so that the data set can be searched by participant
  characteristics (Neurobagel annotations, used for example by the
  Austrian NeuroCloud). Descriptions, units and levels you give are
  kept; existing annotations are not changed. `participant_id` is added
  if it is not described.

## Value

This function does not return anything but writes a JSON file to the
output directory.

## Examples

``` r
meta_data <- list(response_time = list(Description = "Response time in milliseconds", Units = "ms"))
write_meta_data(meta_data = meta_data, bids_dir = "example_bids", task_name = "RTTask", data_type = "beh")
#> Main BIDS directory successfully created: example_bids
#> Metadata JSON saved: example_bids/task-RTTask_beh.json

#clean up
unlink("example_bids/", recursive = TRUE)
```
