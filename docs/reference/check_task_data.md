# Check and adjust the task data before writing task.tsv file

This function checks that certain requirements are met by the data set,
including variable names in snake_case, valid participant IDs, and
session description. Participant and session labels may only contain
letters and numbers; other characters (for example the underscore in
"B082_VP01") are removed with a warning. It attempts to convert invalid
data and outputs warnings or errors if issues arise.

## Usage

``` r
check_task_data(
  data,
  participant_col = "participant_id",
  session_col = "session",
  ignore_cols = NULL
)
```

## Arguments

- data:

  A data frame that contains the data set with the (behavioral) task
  data to be checked.

- participant_col:

  Name of the column containing participant IDs (default is
  "participant_id").

- session_col:

  Name of the column containing session IDs (default is "session").
  Session labels may only contain letters and numbers (other characters
  are removed with a warning); numbers are written with a leading zero
  (1 becomes "ses-01"), text labels are kept ("pre" becomes "ses-pre").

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
example_data <- data.frame(ParticipantID = c(1, 2), Bad_Factor=c(NA, ""), Session = c(1, 1), RT = c(435, 876), weird_variable=c("1_2", "3_4"))
check_task_data(data = example_data, participant_col = "ParticipantID", session_col = "Session", ignore_cols=c("weird_variable"))
#> 
#> Step 1: checking variable labels in task data
#> checking variable Bad_Factor
#> Warning: the variable Bad_Factor contains missing values
#> 
#> Step 2: checking participant and session identifiers
#> renamed variable: ParticipantID -> participant_id
#> renamed ids to sub-1, sub-2 ...
#> renamed variable: Session -> session
#> renamed sessions to ses-01 ...
#> 
#> Step 3: checking if all variable names are snake_case
#> renamed variable: Bad_Factor -> bad_factor
#> renamed variable: RT -> rt
#>   participant_id bad_factor session  rt weird_variable
#> 1          sub-1       <NA>  ses-01 435            1_2
#> 2          sub-2             ses-01 876            3_4
```
