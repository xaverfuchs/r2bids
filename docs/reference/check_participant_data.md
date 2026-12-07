# Check and adjust the participant data before writing participants.tsv file

This function checks that certain requirements are met by the data set,
including variable names in snake_case, and valid participant IDs
description. Participant labels may only contain letters and numbers;
other characters (for example the underscore in "B082_VP01") are removed
with a warning. The function can optionally also check for proper sex
encoding ("m", "f", or "o"). It attempts to convert invalid data and
outputs warnings or errors if issues arise. It also warns if a
participant has different values in different rows (for example two
different ages), because participants.tsv needs exactly one row per
participant.

## Usage

``` r
check_participant_data(
  data,
  participant_col = "participant_id",
  sex_col = NULL,
  age_col = NULL,
  ignore_cols = NULL
)
```

## Arguments

- data:

  A data frame that contains the participant data to be bids-converted.

- participant_col:

  Name of the column containing participant IDs (default is
  "participant_id").

- sex_col:

  Name of the column containing sex information, if any (default is
  NULL, assuming there is no sex column).

- age_col:

  Name of the column containing the age of the participants, if any
  (default is NULL, assuming there is no age column). Ages above 89 are
  set to 89 with a warning, so that very old participants cannot be
  identified.

- ignore_cols:

  Character vector with variable names to ignore. Sometimes the function
  will not rename the data in a desirable way (for example when special
  characters DO have a meaning in a factor). In this case you can ignore
  variables and rename/recode them manually instead.

## Value

A checked and possibly adjusted data frame with the appropriate
formatting.

## Examples

``` r
# Example dataset
example_data <- data.frame(ParticipantID = c(1, 2), sex = c("Male", "Female"), Age = c(24, 45))
check_participant_data(data = example_data, participant_col = "ParticipantID", sex_col = "sex")
#> 
#> Step 1: checking participant data
#> renamed variable: ParticipantID -> participant_id
#> renamed ids to sub-1, sub-2 ...
#> 
#> Step 2: checking correct coding of sex variable
#> Warning: Invalid values found in sex column. Please recode to 'm', 'f', or 'o'.
#> Warning: Age column not provided.
#> 
#> Step 3: checking if all variable names are snake_case
#> renamed variable: Age -> age
#> 
#> Step 4: checking that each participant has only one set of values
#>   participant_id    sex age
#> 1          sub-1   Male  24
#> 2          sub-2 Female  45
# Another example with an alphanumeric participant id
example_data2 <- data.frame(participant_id = c("ab123", "sub-123C3"), WeirdVar=c(NA, -666))
check_participant_data(data = example_data2, ignore_cols="WeirdVar")
#> 
#> Step 1: checking participant data
#> renamed ids to sub-ab123, sub-123C3 ...
#> Warning: Sex column not provided. Skipping sex validation.
#> Warning: Age column not provided.
#> 
#> Step 3: checking if all variable names are snake_case
#> 
#> Step 4: checking that each participant has only one set of values
#>   participant_id WeirdVar
#> 1      sub-ab123       NA
#> 2      sub-123C3     -666
```
