# Validate and preprocess the input data for BIDS formatting

This function checks that certain requirements are met by the dataset,
including variable names in snake_case, valid participant IDs, and
session description. The function can optionally also check for proper
sex encoding ("m", "f", or "o"). It attempts to convert invalid data and
outputs warnings or errors if issues arise.

## Usage

``` r
check_input_data(
  data,
  participant_col = "participant_id",
  session_col = "session",
  sex_col = NULL,
  ignore_cols = NULL
)
```

## Arguments

- data:

  A data frame that contains the dataset to be validated.

- participant_col:

  Name of the column containing participant IDs (default is
  "participant_id").

- session_col:

  Name of the column containing session IDs (default is "session").

- sex_col:

  Name of the column containing sex information, if any (default is
  NULL, assuming there is no sex column).

- ignore_cols:

  Character vector with variable names to ignore. Sometimes the function
  will not rename the data in a desirable way (for example when special
  characters DO have a meaning in a factor). In this case you can ignore
  variables and rename/recode them manually instead.

## Value

A validated and possibly modified data frame with the appropriate
formatting.

## Examples

``` r
# Example dataset
example_data <- data.frame(ParticipantID = c(1, 2), Session = c(1, 1), sex = c("Male", "Female"), weird_variable=c("1_2", "3_4"))
check_input_data(data = example_data, participant_col = "ParticipantID", session_col = "Session", sex_col = "sex", ignore_cols=c("weird_variable"))
#> 
#> Step 1: checking variable labels
#> checking variable sex
#> renamed variable label: Male -> male
#> renamed variable label: Female -> female
#> 
#> Step 2: checking participant and session identifiers
#> renamed variable: ParticipantID -> participant_id
#> renamed ids to sub-1, sub-2 ...
#> renamed variable: Session -> session
#> renamed sessions to ses-1 ...
#> 
#> Step 3: checking if all variable names are snake_case
#> 
#> Step 4: checking correct coding of sex variable
#> Warning: Invalid values found in sex column. Please recode to 'm', 'f', or 'o'.
#>   participant_id session    sex weird_variable
#> 1          sub-1   ses-1   male            1_2
#> 2          sub-2   ses-1 female            3_4
# Another example with an alphanumeric participant id
example_data2 <- data.frame(participant_id = c("ab123", "sub-123C3"), session = c("ses-01", "ses-01"), dv_var=c(0.564, 2.123))
check_input_data(data = example_data2)
#> 
#> Step 1: checking variable labels
#> 
#> Step 2: checking participant and session identifiers
#> renamed ids to sub-ab123, sub-123C3 ...
#> 
#> Step 3: checking if all variable names are snake_case
#>   participant_id session dv_var
#> 1      sub-ab123  ses-01  0.564
#> 2      sub-123C3  ses-01  2.123
```
