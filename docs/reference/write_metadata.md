# Write BIDS JSON Metadata

This function creates a BIDS-compliant JSON metadata file for the task
data.

## Usage

``` r
write_metadata(output_dir, task_name, datatype = "beh", meta_data)
```

## Arguments

- output_dir:

  The directory where the BIDS metadata file will be saved.

- task_name:

  The name of the task to include in the JSON filename.

- meta_data:

  A named list containing metadata about the behavioral task.

## Value

This function does not return anything but writes a JSON file to the
output directory.

## Examples

``` r
meta_data <- list(response_time = list(Description = "Response time in milliseconds", Units = "ms"))
write_metadata(output_dir = "bids_dir", task_name = "RTTask", datatype = "beh", meta_data = meta_data)
#> Error in write_metadata(output_dir = "bids_dir", task_name = "RTTask",     datatype = "beh", meta_data = meta_data): unused arguments (output_dir = "bids_dir", datatype = "beh")
```
