# Print the data structure to facilitate writing metadata

This function prints the variables of one or more data sets with their
type and their values (unique values for text and factors, the range for
numbers). This shows what needs to be declared in the metadata.

## Usage

``` r
print_data_structure(...)
```

## Arguments

- ...:

  Any number of data sets provided as data.frames. Usually this would be
  task data and participant data.

## Value

This function does not return anything but prints a summary of included
variables to the console.

## Examples

``` r
example_task_data <- data.frame(participant_id = c("sub-001", "sub-002"), session = c("ses-01", "ses-01"), dv_var=c(0.564, 2.123))
example_participant_data <- data.frame(participant_id = c("sub-001", "sub-002"), age = c(24, 45), sex=c("male", "female"))
print_data_structure(example_task_data, example_participant_data)
#> 
#> --- Dataset 1 ---
#> 
#> variable: participant_id 
#> Type: character 
#> Unique values: sub-001, sub-002 
#> 
#> variable: session 
#> Type: character 
#> Unique values: ses-01 
#> 
#> variable: dv_var 
#> Type: numeric 
#> Range: 0.564 - 2.123 
#> 
#> --- Dataset 2 ---
#> 
#> variable: participant_id 
#> Type: character 
#> Unique values: sub-001, sub-002 
#> 
#> variable: age 
#> Type: numeric 
#> Range: 24 - 45 
#> 
#> variable: sex 
#> Type: character 
#> Unique values: male, female 
```
