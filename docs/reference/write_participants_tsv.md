# Create a BIDS-compliant participants file

This function generates a participants file (`participants.tsv`) or
another kind of tsv with information in tabular format. Repeated
identical rows are written only once. Missing values are written as
`n/a`, as required by BIDS.

## Usage

``` r
write_participants_tsv(
  data,
  bids_dir,
  data_type = "participants",
  exclude_variables = c()
)
```

## Arguments

- data:

  A data frame containing the participant information.

- bids_dir:

  The directory where the BIDS data set will be saved.

- data_type:

  A string defining the data_type for the task files. Default is
  "participants" which will write a participants.tsv. You could however
  also repurpose this function to write another tsv file to contain
  information, for example a "session.tsv".

- exclude_variables:

  A character vector with the variables that should not make it into the
  file.

## Value

This function does not return anything but writes files to the output
directory.

## Examples

``` r
example_participant_data <- data.frame(participant_id = c("sub-1", "sub-1", "sub-2", "sub-2"),
                   age = c(25, 25, 30, 30),
                   sex = c('m', 'm', 'f', 'f'))
write_participants_tsv(example_participant_data, bids_dir = "example_bids")
#> Main BIDS directory successfully created: example_bids
#> Participants data saved: example_bids/participants.tsv
#clean up
unlink("example_bids/", recursive = TRUE)
```
