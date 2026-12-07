# BIDS conversion example with toy data

``` r

library(r2bids)
```

In this document, we demonstrate the basic workflow of the package with
a small toy data set. We generate a BIDS-compliant dataset with a
participants file, task data files and the metadata describing them. We
will walk through the following steps:

1.  Create toy data
2.  Validate the input data
3.  Write the BIDS data
4.  Define and write JSON metadata
5.  Read and inspect the generated files

## Step 1: Create toy data

We will create a simple toy dataset with participant information and
behavioral data. Note that some variables are deliberately not called
like they should be called according to BIDS conventions.

``` r

# Toy dataset
example_data <- data.frame(
  ParticipantID = c(1, 2, 3, 1, 2, 3),
  Sex = c("M", "F", "O", "M", "F", "O"),
  Age = c(21, 32, 27, 21, 32, 27),
  Session = c(1, 1, 1, 2, 2, 2),
  ResponseTime = c(350, 400, 375, 415, 372, 401),
  Accuracy = c(1, 0, 1, 1, 1, 1)
)

# View the data
print(example_data)
#>   ParticipantID Sex Age Session ResponseTime Accuracy
#> 1             1   M  21       1          350        1
#> 2             2   F  32       1          400        0
#> 3             3   O  27       1          375        1
#> 4             1   M  21       2          415        1
#> 5             2   F  32       2          372        1
#> 6             3   O  27       2          401        1
```

The dataset contains three participants with their response times and
accuracy. Each participant completed two sessions of a reaction time
task.

In BIDS, information about the participants (here sex and age) is stored
separately from the task data, in a file called `participants.tsv`. We
therefore split the toy data into the *task data* and the *participant
data*:

``` r

task_data <- example_data[, c("ParticipantID", "Session", "ResponseTime", "Accuracy")]
participant_data <- example_data[, c("ParticipantID", "Sex", "Age")]
```

## Step 2: Validate the input data

Before creating a BIDS dataset, it’s important to ensure that the input
data complies with naming conventions (snake_case) and contains
necessary columns like participant IDs and sessions. The functions
[`check_task_data()`](https://xaverfuchs.github.io/r2bids/reference/check_task_data.md)
and
[`check_participant_data()`](https://xaverfuchs.github.io/r2bids/reference/check_participant_data.md)
rename variables and labels to snake_case and report that. Note that
they create new data sets. Please check the resulting sets to ensure
that everything is correct.

Here we will apply these functions to the toy data created in the last
step.

``` r

task_data_checked <- check_task_data(data = task_data,
                                     participant_col = "ParticipantID",
                                     session_col = "Session")
#> 
#> Step 1: checking variable labels in task data
#> 
#> Step 2: checking participant and session identifiers
#> renamed variable: ParticipantID -> participant_id
#> renamed ids to sub-1, sub-2, sub-3 ...
#> renamed variable: Session -> session
#> renamed sessions to ses-01, ses-02 ...
#> 
#> Step 3: checking if all variable names are snake_case
#> renamed variable: ResponseTime -> response_time
#> renamed variable: Accuracy -> accuracy

print(task_data_checked)
#>   participant_id session response_time accuracy
#> 1          sub-1  ses-01           350        1
#> 2          sub-2  ses-01           400        0
#> 3          sub-3  ses-01           375        1
#> 4          sub-1  ses-02           415        1
#> 5          sub-2  ses-02           372        1
#> 6          sub-3  ses-02           401        1
```

``` r

participant_data_checked <- check_participant_data(data = participant_data,
                                                   participant_col = "ParticipantID",
                                                   sex_col = "Sex",
                                                   age_col = "Age")
#> 
#> Step 1: checking participant data
#> renamed variable: ParticipantID -> participant_id
#> renamed ids to sub-1, sub-2, sub-3 ...
#> renamed variable: Sex -> sex
#> 
#> Step 2: checking correct coding of sex variable
#> Warning in check_participant_data(data = participant_data, participant_col =
#> "ParticipantID", : Invalid values found in sex column. Please recode to 'm',
#> 'f', or 'o'.
#> renamed variable: Age -> age
#> 
#> Step 3: checking if all variable names are snake_case
#> 
#> Step 4: checking that each participant has only one set of values
```

The function warns that the sex variable is not coded as BIDS requires
(“m”, “f” or “o”). We fix this by hand:

``` r

participant_data_checked$sex <- tolower(participant_data_checked$sex)
print(participant_data_checked)
#>   participant_id sex age
#> 1          sub-1   m  21
#> 2          sub-2   f  32
#> 3          sub-3   o  27
#> 4          sub-1   m  21
#> 5          sub-2   f  32
#> 6          sub-3   o  27
```

Note that the participant data still has one row per participant *and
session*. This is fine: repeated identical rows are written only once.

If the input data is valid, you can proceed to the next steps.

## Step 3: Write the BIDS data

Now, we write the BIDS-compliant directory and files:

1.  [`write_task_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_task_tsv.md)
    writes one task file per participant and session, with the
    behavioral data (response times, accuracy). The task is not a
    variable in the data, so we give its label directly
    (`"reaction" = "task"`).
2.  [`write_participants_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_participants_tsv.md)
    writes the `participants.tsv` file with one row per participant.

Both functions create the output directory if it doesn’t already exist.

``` r

# Output directory (temporary for this example)
output_dir <- file.path(tempdir(), "example_bids")

# Task name for BIDS
task_name <- "reaction"

write_task_tsv(data = task_data_checked, bids_dir = output_dir,
               filename_prefixes = c("sub-", "ses-", "task-"),
               filename_variables = c("participant_id", "session", "reaction" = "task"))
#> Variable task does not exist in the data and will be imputed as reaction
#> Main BIDS directory successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/sub-1/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/sub-1/ses-01/beh/sub-1_ses-01_task-reaction_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/sub-2/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/sub-2/ses-01/beh/sub-2_ses-01_task-reaction_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/sub-3/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/sub-3/ses-01/beh/sub-3_ses-01_task-reaction_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/sub-1/ses-02/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/sub-1/ses-02/beh/sub-1_ses-02_task-reaction_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/sub-2/ses-02/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/sub-2/ses-02/beh/sub-2_ses-02_task-reaction_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/sub-3/ses-02/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/sub-3/ses-02/beh/sub-3_ses-02_task-reaction_beh.tsv

write_participants_tsv(data = participant_data_checked, bids_dir = output_dir)
#> Participants data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/participants.tsv
```

You should find a directory now containing the desired files.

``` r

list.files(output_dir, recursive = TRUE)
#> [1] "participants.tsv"                                   
#> [2] "sub-1/ses-01/beh/sub-1_ses-01_task-reaction_beh.tsv"
#> [3] "sub-1/ses-02/beh/sub-1_ses-02_task-reaction_beh.tsv"
#> [4] "sub-2/ses-01/beh/sub-2_ses-01_task-reaction_beh.tsv"
#> [5] "sub-2/ses-02/beh/sub-2_ses-02_task-reaction_beh.tsv"
#> [6] "sub-3/ses-01/beh/sub-3_ses-01_task-reaction_beh.tsv"
#> [7] "sub-3/ses-02/beh/sub-3_ses-02_task-reaction_beh.tsv"
```

## Step 4: Define and write JSON metadata

Next, we define the metadata, which describes the variables in the data.
There are two pieces of metadata: one for the task data (the variables
in the task files) and one for the participant data.

The metadata is built with
[`create_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/create_meta_data.md)
and
[`add_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/add_meta_data.md),
one variable at a time. Each variable gets a description and, depending
on the variable, units or the meaning of its values (`Levels`).

``` r

# Metadata for the task data
meta_data_task <- create_meta_data()

meta_data_task <- add_meta_data(meta_data_task, "TaskName", task_name)
meta_data_task <- add_meta_data(meta_data_task, "response_time",
                                Description = "Response time of the participant in the task.",
                                Units = "milliseconds")
meta_data_task <- add_meta_data(meta_data_task, "accuracy",
                                Description = "Task accuracy (1 = correct, 0 = incorrect).",
                                Levels = list("0" = "Incorrect response",
                                              "1" = "Correct response"))

# Metadata for the participant data
meta_data_participants <- create_meta_data()

meta_data_participants <- add_meta_data(meta_data_participants, "participant_id",
                                        Description = "Unique participant identifier in the format sub-X.")
meta_data_participants <- add_meta_data(meta_data_participants, "sex",
                                        Description = "Self-reported sex of the participant.",
                                        Levels = list("m" = "Male", "f" = "Female", "o" = "Other"))
meta_data_participants <- add_meta_data(meta_data_participants, "age",
                                        Description = "Age of the participant in years.",
                                        Units = "years")

# View the metadata of the task
print(meta_data_task)
#> $TaskName
#> [1] "reaction"
#> 
#> $response_time
#> $response_time$Description
#> [1] "Response time of the participant in the task."
#> 
#> $response_time$Units
#> [1] "milliseconds"
#> 
#> 
#> $accuracy
#> $accuracy$Description
#> [1] "Task accuracy (1 = correct, 0 = incorrect)."
#> 
#> $accuracy$Levels
#> $accuracy$Levels$`0`
#> [1] "Incorrect response"
#> 
#> $accuracy$Levels$`1`
#> [1] "Correct response"
#> 
#> 
#> 
#> attr(,"class")
#> [1] "metadata"
```

Before writing, we check that the metadata describes all variables in
the data, and nothing else:

``` r

check_meta_data(meta_data_participants, participant_data_checked)
#> 🔍 Validating meta_data against data...
#> 
#> ✔ participant_id ...ok
#> ✔ sex ...ok
#> ✔ age ...ok
```

The JSON files that should be included in the BIDS structure can now
easily be written with the function
[`write_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/write_meta_data.md).
Note that `task_name` must be the same task label as in the file names
of the task data; only then does the JSON file apply to these files.

``` r

write_meta_data(meta_data = meta_data_task, bids_dir = output_dir, task_name = task_name, data_type = "beh")
#> Metadata JSON saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/task-reaction_beh.json
write_meta_data(meta_data = meta_data_participants, bids_dir = output_dir, data_type = "participants")
#> Metadata JSON saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/participants.json
```

Two JSON files should have been added to the directory.

## Step 5: Read and inspect the generated files

Once the files are created, you can load them again with the function
[`read_bids()`](https://xaverfuchs.github.io/r2bids/reference/read_bids.md).

``` r

data_loaded <- read_bids(bids_dir = output_dir)
#> Task data loaded from all task files.
#> Participants data loaded from: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmptoBSpJ/example_bids/participants.tsv
```

The output is a list with the participant data and the task data.

``` r

data_loaded$participants
#>   participant_id sex age
#> 1          sub-1   m  21
#> 2          sub-2   f  32
#> 3          sub-3   o  27
```

``` r

data_loaded$task_data
#>   participant_id session response_time accuracy
#> 1          sub-1  ses-01           350        1
#> 2          sub-1  ses-02           415        1
#> 3          sub-2  ses-01           400        0
#> 4          sub-2  ses-02           372        1
#> 5          sub-3  ses-01           375        1
#> 6          sub-3  ses-02           401        1
```

We can see that it contains the same data as generated in Step 1, with
the same column names as the checked data (for example
`participant_id`).
