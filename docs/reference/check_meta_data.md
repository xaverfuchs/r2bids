# Validate metadata

This function compares the entries within metadata objects with
variables in the data and reports mismatches. Only entries that describe
a variable (lists with fields like Description, Levels or Units) are
compared; general fields with a single value, like TaskName or
TaskDescription, are skipped.

## Usage

``` r
check_meta_data(meta_data, ..., ignore_variables = c("session", "task"))
```

## Arguments

- meta_data:

  An object of class "metadata" (see
  [`create_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/create_meta_data.md))
  or a plain named list with one entry per variable.

- ...:

  Any number of data sets provided as data.frames. Usually this would be
  task data and participant data.

- ignore_variables:

  A character vector of variables to explicitly exclude from the checks.
  Default is c("session", "task") because they are usually implemented
  in the file and folder names.

## Value

This function does not return anything but prints a summary of correctly
declared and mismatching variables to the console.

## Examples

``` r
meta_data <- create_meta_data()
meta_data <- add_meta_data(meta_data, variable_name = "participant_id", Description = "Identifier for participants in the form of sub-XXX") #add an existing variable
meta_data <- add_meta_data(meta_data = meta_data, variable_name = "condition", Levels = list("experimental"="500 ml of pure alcohol", "control"="a sober session"))
meta_data <- add_meta_data(meta_data = meta_data, variable_name = "session", Description = "Identifier of the session") #add an ignored variable
example_participant_data <- data.frame(participant_id = c("sub-001", "sub-002"), age = c(24, 45), sex=c("male", "female"))
example_task_data <- data.frame(participant_id = c("sub-001", "sub-002"), dv_var=c(0.564, 2.123))
check_meta_data(meta_data, example_task_data, example_participant_data)
#> 🔍 Validating meta_data against data...
#> 
#> ✔ participant_id ...ok
#> Warning: ⚠ Variable condition declared in meta_data but not found in any dataset.
#> Warning: ⚠ Variable dv_var found in data but not declared in meta_data.
#> Warning: ⚠ Variable age found in data but not declared in meta_data.
#> Warning: ⚠ Variable sex found in data but not declared in meta_data.
```
