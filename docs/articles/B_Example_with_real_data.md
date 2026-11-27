# BIDS conversion example with data from a tactile perception study (B006)

``` r

library(r2bids)
```

In this vignette we will demonstrate how the functions of the package
can be applied to actual data from a tactile perception experiment that
assessed responses and reaction times to stimuli. We will use the B006
data set that is included in the package.

If you have not read the vignette “BIDS conversion example with toy
data”, we recommend to do that first because in the present article, no
detailed descriptions about the functions will be given.

## Step 1: Load and inspect the B006 data set

To see background information about the data set or the experiment, we
refer to the documentation (type “?B006Data”) or see the
[article](https://doi.org/10.1101/2024.02.01.578364).

``` r

data("B006Data")
```

``` r

str(B006Data)
#> 'data.frame':    32455 obs. of  30 variables:
#>  $ Participant     : chr  "B006b-08" "B006b-08" "B006b-08" "B006b-08" ...
#>  $ Run             : chr  "Run2" "Run1" "Run2" "Run1" ...
#>  $ Posture         : chr  "uncrossed" "uncrossed" "uncrossed" "uncrossed" ...
#>  $ StimSide        : chr  "different" "different" "same" "different" ...
#>  $ StimSegment     : chr  "different" "different" "different" "different" ...
#>  $ Tactor1         : int  6 5 6 6 2 1 1 1 4 2 ...
#>  $ Tactor2         : int  1 2 2 1 5 6 3 5 1 5 ...
#>  $ Tactor1Side     : Factor w/ 2 levels "left","right": 1 2 1 1 1 2 2 2 1 1 ...
#>  $ Tactor1Segment  : Factor w/ 2 levels "lower","upper": 2 2 2 2 1 1 1 1 1 1 ...
#>  $ Tactor2Side     : Factor w/ 2 levels "left","right": 2 1 1 2 2 1 2 2 2 2 ...
#>  $ Tactor2Segment  : Factor w/ 2 levels "lower","upper": 1 1 1 1 2 2 1 2 1 2 ...
#>  $ Stim1Intens     : int  90 90 100 100 75 80 70 75 80 80 ...
#>  $ Stim2Intens     : int  75 80 75 70 100 90 85 100 80 90 ...
#>  $ Trialtype       : int  360 378 313 343 276 245 21 203 162 272 ...
#>  $ SOA             : int  800 100 50 300 800 50 50 300 100 800 ...
#>  $ Repetition      : chr  "1" "1" "1" "1" ...
#>  $ Trialnumber     : int  163 170 138 91 58 305 224 203 117 123 ...
#>  $ TimeAfterBeep   : int  996 612 969 821 721 656 592 786 684 504 ...
#>  $ Response        : chr  "3_4" "3_4" "1_2" "3_4" ...
#>  $ Response_meaning: chr  "different" "different" "same" "different" ...
#>  $ Response_correct: logi  TRUE TRUE TRUE TRUE TRUE TRUE ...
#>  $ RT              : chr  "618" "824" "752" "646" ...
#>  $ Order           : chr  "uncrossed first" "uncrossed first" "uncrossed first" "uncrossed first" ...
#>  $ ResponseCoding  : Factor w/ 2 levels "lift toes means same",..: 1 1 1 1 1 1 1 1 1 1 ...
#>  $ Trial_ok        : chr  "True" "True" "True" "True" ...
#>  $ Trial_repeated  : chr  "False" "False" "False" "False" ...
#>  $ Age             : int  22 22 22 22 22 22 22 22 22 22 ...
#>  $ Sex             : chr  "female" "female" "female" "female" ...
#>  $ Arm_top         : chr  "right arm on top" "right arm on top" "right arm on top" "right arm on top" ...
#>  $ Length_lower_arm: int  21 21 21 21 21 21 21 21 21 21 ...
```

## Step 2: Prepare and validate the data

Before we can apply the check functions, some renaming and adjustments
of variables is necessary. For simplicity of the documentation, we will
also reduce the data set to contain the most important variables only.

We will use tidyverse functions for the cleaning up.

``` r

library(dplyr)
```

### Variable selection

``` r

B006Data_bids <- B006Data %>%
  select(Participant, Age, Sex, Arm_top, Length_lower_arm, Run, trial_in_run=Trialnumber,
         Posture, StimSide, StimSegment, SOA,
         Tactor1Side, Tactor1Segment, Tactor2Side, Tactor2Segment,
         Response_correct, RT) %>%
  arrange(Participant, Posture, Run, trial_in_run)

head(B006Data_bids)
#>   Participant Age    Sex          Arm_top Length_lower_arm  Run trial_in_run
#> 1    B006b-08  22 female right arm on top               21 Run1            1
#> 2    B006b-08  22 female right arm on top               21 Run1            2
#> 3    B006b-08  22 female right arm on top               21 Run1            3
#> 4    B006b-08  22 female right arm on top               21 Run1            4
#> 5    B006b-08  22 female right arm on top               21 Run1            5
#> 6    B006b-08  22 female right arm on top               21 Run1            6
#>   Posture  StimSide StimSegment SOA Tactor1Side Tactor1Segment Tactor2Side
#> 1 crossed different   different  50        left          upper       right
#> 2 crossed different   different 300        left          upper       right
#> 3 crossed different   different 100        left          upper       right
#> 4 crossed      same   different 100       right          lower       right
#> 5 crossed      same   different 800       right          lower       right
#> 6 crossed different   different 800        left          upper       right
#>   Tactor2Segment Response_correct   RT
#> 1          lower             TRUE 1365
#> 2          lower             TRUE  844
#> 3          lower             TRUE  536
#> 4          upper             TRUE  855
#> 5          upper             TRUE 1037
#> 6          lower             TRUE  897
```

### Variable recoding

Some variables in the data set need fixing before we can run the check
functions. Also, we do not have a session identifier. There are two
“Runs” in the data and for each one the variable “Trial” starts again
with one. The runs are not separate session though, so we will create a
new trial variable that counts the trials across the two runs.

``` r

B006Data_bids <- B006Data_bids %>%
  mutate(Participant=as.numeric(gsub("B006b-", "", Participant)),
         Run=as.numeric(gsub("Run", "", Run)),
         Sex=recode_factor(Sex, "female"="f", "male"="m"),
         Response_correct=as.numeric(Response_correct),
         RT=as.numeric(RT),
         session=1) %>%
  group_by(Participant) %>%
  mutate(Trial=1:n()) %>%
  ungroup()
```

### Split into task data and participant data

The data set contains two kinds of information: the task data (one row
per trial) and information about the participants (age, sex, which arm
was on top, length of the lower arm), which is repeated in every trial.
In BIDS, the participant information is stored once, in the file
`participants.tsv`. We therefore split the data set into two parts:

``` r

task_data <- B006Data_bids %>%
  select(-Age, -Sex, -Arm_top, -Length_lower_arm)

participant_data <- B006Data_bids %>%
  select(Participant, Age, Sex, Arm_top, Length_lower_arm)
```

### Validate the data sets

``` r

task_data_checked <- check_task_data(task_data,
                                     participant_col = "Participant",
                                     session_col = "session")
#> 
#> Step 1: checking variable labels in task data
#> checking variable Posture
#> checking variable StimSide
#> checking variable StimSegment
#> checking variable Tactor1Side
#> checking variable Tactor1Segment
#> checking variable Tactor2Side
#> checking variable Tactor2Segment
#> 
#> Step 2: checking participant and session identifiers
#> renamed variable: Participant -> participant_id
#> renamed ids to sub-8, sub-9, sub-10, sub-11, sub-12, sub-13 ...
#> renamed sessions to ses-01 ...
#> 
#> Step 3: checking if all variable names are snake_case
#> renamed variable: Run -> run
#> renamed variable: Posture -> posture
#> renamed variable: StimSide -> stim_side
#> renamed variable: StimSegment -> stim_segment
#> renamed variable: SOA -> soa
#> renamed variable: Tactor1Side -> tactor1side
#> renamed variable: Tactor1Segment -> tactor1segment
#> renamed variable: Tactor2Side -> tactor2side
#> renamed variable: Tactor2Segment -> tactor2segment
#> renamed variable: Response_correct -> response_correct
#> renamed variable: RT -> rt
#> renamed variable: Trial -> trial
```

``` r

participant_data_checked <- check_participant_data(participant_data,
                                                   participant_col = "Participant",
                                                   sex_col = "Sex",
                                                   age_col = "Age")
#> 
#> Step 1: checking participant data
#> renamed variable: Participant -> participant_id
#> renamed ids to sub-8, sub-9, sub-10, sub-11, sub-12, sub-13 ...
#> renamed variable: Sex -> sex
#> 
#> Step 2: checking correct coding of sex variable
#> renamed variable: Age -> age
#> 
#> Step 3: checking if all variable names are snake_case
#> renamed variable: Arm_top -> arm_top
#> renamed variable: Length_lower_arm -> length_lower_arm
#> 
#> Step 4: checking that each participant has only one set of values
```

Now we check the data sets.
[`print_data_structure()`](https://xaverfuchs.github.io/r2bids/reference/print_data_structure.md)
shows all variables with their types and values, which is also what we
need to describe in the metadata (Step 4).

``` r

print_data_structure(task_data_checked, participant_data_checked)
#> 
#> --- Dataset 1 ---
#> 
#> variable: participant_id 
#> Type: character 
#> Unique values (first 10 of 21 ): sub-8, sub-9, sub-10, sub-11, sub-12, sub-13, sub-14, sub-15, sub-16, sub-17 , ...
#> 
#> variable: run 
#> Type: numeric 
#> Range: 1 - 2 
#> 
#> variable: trial_in_run 
#> Type: integer 
#> Range: 1 - 424 
#> 
#> variable: posture 
#> Type: character 
#> Unique values: crossed, uncrossed 
#> 
#> variable: stim_side 
#> Type: character 
#> Unique values: different, same 
#> 
#> variable: stim_segment 
#> Type: character 
#> Unique values: different, same 
#> 
#> variable: soa 
#> Type: integer 
#> Range: 50 - 800 
#> 
#> variable: tactor1side 
#> Type: factor 
#> Levels: left, right 
#> 
#> variable: tactor1segment 
#> Type: factor 
#> Levels: lower, upper 
#> 
#> variable: tactor2side 
#> Type: factor 
#> Levels: left, right 
#> 
#> variable: tactor2segment 
#> Type: factor 
#> Levels: lower, upper 
#> 
#> variable: response_correct 
#> Type: numeric 
#> Range: 0 - 1 
#> 
#> variable: rt 
#> Type: numeric 
#> Range: 8 - 2986 
#> 
#> variable: session 
#> Type: character 
#> Unique values: ses-01 
#> 
#> variable: trial 
#> Type: integer 
#> Range: 1 - 1774 
#> 
#> --- Dataset 2 ---
#> 
#> variable: participant_id 
#> Type: character 
#> Unique values (first 10 of 21 ): sub-8, sub-9, sub-10, sub-11, sub-12, sub-13, sub-14, sub-15, sub-16, sub-17 , ...
#> 
#> variable: age 
#> Type: integer 
#> Range: 19 - 31 
#> 
#> variable: sex 
#> Type: factor 
#> Levels: f, m 
#> 
#> variable: arm_top 
#> Type: character 
#> Unique values: right arm on top, left arm on top 
#> 
#> variable: length_lower_arm 
#> Type: integer 
#> Range: 19 - 33
```

That looks good. Some variables are coded as factors but it should not
matter because when writing to a tsv file, the labels will be used.

## Step 3: Write the BIDS data

We write one task file per participant, session and run. The
participant, session and run appear in the file names, so they are not
repeated as columns in the files. The task is not a variable in the
data, so we give its label directly (`"LID"="task"`, for Limb
Identification task).

``` r

# Output directory (temporary for this example)
output_dir <- file.path(tempdir(), "example_bids2")

# Create the BIDS dataset
write_task_tsv(data = task_data_checked,
               bids_dir = output_dir, data_type = "beh",
               filename_prefixes = c("sub-", "ses-", "task-", "run-"),
               filename_variables = c("participant_id", "session", "LID"="task", "run"),
               path_prefixes = c("sub-", "ses-"),
               path_variables = c("participant_id", "session"))
#> Variable task does not exist in the data and will be imputed as LID
#> Main BIDS directory successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-8/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-8/ses-01/beh/sub-8_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-8/ses-01/beh/sub-8_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-9/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-9/ses-01/beh/sub-9_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-9/ses-01/beh/sub-9_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-10/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-10/ses-01/beh/sub-10_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-10/ses-01/beh/sub-10_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-11/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-11/ses-01/beh/sub-11_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-11/ses-01/beh/sub-11_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-12/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-12/ses-01/beh/sub-12_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-12/ses-01/beh/sub-12_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-13/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-13/ses-01/beh/sub-13_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-13/ses-01/beh/sub-13_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-14/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-14/ses-01/beh/sub-14_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-14/ses-01/beh/sub-14_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-15/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-15/ses-01/beh/sub-15_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-15/ses-01/beh/sub-15_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-16/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-16/ses-01/beh/sub-16_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-16/ses-01/beh/sub-16_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-17/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-17/ses-01/beh/sub-17_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-17/ses-01/beh/sub-17_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-18/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-18/ses-01/beh/sub-18_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-18/ses-01/beh/sub-18_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-19/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-19/ses-01/beh/sub-19_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-19/ses-01/beh/sub-19_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-20/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-20/ses-01/beh/sub-20_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-20/ses-01/beh/sub-20_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-21/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-21/ses-01/beh/sub-21_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-21/ses-01/beh/sub-21_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-22/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-22/ses-01/beh/sub-22_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-22/ses-01/beh/sub-22_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-23/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-23/ses-01/beh/sub-23_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-23/ses-01/beh/sub-23_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-24/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-24/ses-01/beh/sub-24_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-24/ses-01/beh/sub-24_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-25/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-25/ses-01/beh/sub-25_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-25/ses-01/beh/sub-25_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-26/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-26/ses-01/beh/sub-26_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-26/ses-01/beh/sub-26_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-27/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-27/ses-01/beh/sub-27_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-27/ses-01/beh/sub-27_ses-01_task-LID_run-2_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-28/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-28/ses-01/beh/sub-28_ses-01_task-LID_run-1_beh.tsv
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/sub-28/ses-01/beh/sub-28_ses-01_task-LID_run-2_beh.tsv
```

Now we will write the participants.tsv. The participant data still has
one row per trial, but repeated identical rows are written only once, so
the file gets one row per participant.

``` r

write_participants_tsv(data = participant_data_checked, bids_dir = output_dir)
#> Participants data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/participants.tsv
```

## Step 4: Define and write JSON metadata

Next, we define the metadata. There are two pieces: the metadata for the
task, which describe the behavioral variables recorded during the
experiment (the task data contained in the tsv files), and the metadata
for the participants.

In the toy data vignette, we built the metadata variable by variable
with
[`add_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/add_meta_data.md).
Here we show another way: writing the metadata directly as a nested
list, where each element describes a specific column in the dataset. The
nested lists describe keys belonging to that variable.

``` r

# Metadata for the task data, with nested lists for each variable
meta_data_task <- list(
  TaskName = "LID",
  trial_in_run = list(
    Description = "Trial number within the run."
  ),
  posture = list(
    Description = "Posture of the participant during the task.",
    Levels = list(
      "crossed" = "crossed arm posture",
      "uncrossed" = "uncrossed arm posture"
    )
  ),
  stim_side = list(
    Description = "Whether the two stimuli where on the same anatomical body side (e.g., both on the left arm).",
    Levels = list(
      "same" = "stimuli presented on same body side",
      "different" = "stimuli presented across different body sides"
    )
  ),
  stim_segment = list(
    Description = "Whether the stimuli were presented within the same type of anatomical segment (upper arm or lower arm).",
    Levels = list(
      "same" = "stimuli presented within same arm segment",
      "different" = "stimuli presented across different arm segments"
    )
  ),
  soa = list(
    Description = "Stimulus onset asynchrony (the time difference between the two stimuli's onsets) in milliseconds.",
    Units = "ms"
  ),
  tactor1side = list(
    Description = "The anatomical body side where the first tactor was applied.",
    Levels = list(
      "left" = "left body side",
      "right" = "right body side"
    )
  ),
  tactor1segment = list(
    Description = "The arm segment where the first stimulus was applied.",
    Levels = list(
      "upper" = "upper arm",
      "lower" = "forearm"
    )
  ),
  tactor2side = list(
    Description = "The anatomical body side where the second tactor was applied.",
    Levels = list(
      "left" = "left body side",
      "right" = "right body side"
    )
  ),
  tactor2segment = list(
    Description = "The arm segment where the second stimulus was applied.",
    Levels = list(
      "upper" = "upper arm",
      "lower" = "forearm"
    )
  ),
  response_correct = list(
    Description = "Indicates whether the response was correct.",
    Levels = list(
      "0" = "Incorrect",
      "1" = "Correct"
    )
  ),
  rt = list(
    Description = "Reaction time.",
    Units = "milliseconds"
  ),
  trial = list(
    Description = "Overall trial number across the entire experiment."
  )
)

# Metadata for the participant data
meta_data_participants <- list(
  participant_id = list(
    Description = "Unique participant identifier in the format sub-X."
  ),
  age = list(
    Description = "Age of the participant in years.",
    Units = "years"
  ),
  sex = list(
    Description = "Self-reported sex of the participant.",
    Levels = list(
      "m" = "Male",
      "f" = "Female"
    )
  ),
  arm_top = list(
    Description = "Indicates which arm was on top in a crossed posture.",
    Levels = list(
      "right arm on top" = "right arm",
      "left arm on top" = "left arm"
    )
  ),
  length_lower_arm = list(
    Description = "Length of the participant's lower arm in centimeters.",
    Units = "cm"
  )
)
```

Before writing, we check that the metadata describe all variables in the
data. Participant, session and run are not columns in the task files
(they are part of the file names), so we ignore them in the check.
`TaskName` is a general description of the task, not a variable, so it
is not checked.

``` r

check_meta_data(meta_data_task, task_data_checked,
                ignore_variables = c("participant_id", "session", "run"))
#> 🔍 Validating meta_data against data...
#> 
#> ✔ trial_in_run ...ok
#> ✔ posture ...ok
#> ✔ stim_side ...ok
#> ✔ stim_segment ...ok
#> ✔ soa ...ok
#> ✔ tactor1side ...ok
#> ✔ tactor1segment ...ok
#> ✔ tactor2side ...ok
#> ✔ tactor2segment ...ok
#> ✔ response_correct ...ok
#> ✔ rt ...ok
#> ✔ trial ...ok
```

``` r

check_meta_data(meta_data_participants, participant_data_checked)
#> 🔍 Validating meta_data against data...
#> 
#> ✔ participant_id ...ok
#> ✔ age ...ok
#> ✔ sex ...ok
#> ✔ arm_top ...ok
#> ✔ length_lower_arm ...ok
```

Now the JSON files will be added to the directory. Note that `task_name`
must be the same task label as in the file names of the task data
(“LID”), so that the JSON file applies to them.

``` r

write_meta_data(meta_data = meta_data_task,
                bids_dir = output_dir,
                task_name = "LID",
                data_type = "beh")
#> Metadata JSON saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/task-LID_beh.json

write_meta_data(meta_data = meta_data_participants,
                bids_dir = output_dir,
                data_type = "participants")
#> Metadata JSON saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/participants.json
```

## Step 5: Read and inspect the generated files

Once the files are created, you can load them again with the function
read_bids().

``` r

data_loaded <- read_bids(bids_dir = output_dir,
                         data_type = "beh",
                         filename_prefixes =  c("sub-", "ses-",
                                                "task-", "run-"),
                         filename_variables = c("participant_id",
                                                "session", "task", "run"))
#> Task data loaded from all task files.
#> Participants data loaded from: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//Rtmp1t0qot/example_bids2/participants.tsv
```

The output is a list with the participant data and the task data.

``` r

data_loaded$participants
#>    participant_id age sex          arm_top length_lower_arm
#> 1           sub-8  22   f right arm on top               21
#> 2           sub-9  21   f  left arm on top               24
#> 3          sub-10  21   f  left arm on top               19
#> 4          sub-11  23   m  left arm on top               33
#> 5          sub-12  19   f  left arm on top               30
#> 6          sub-13  24   m  left arm on top               27
#> 7          sub-14  31   m  left arm on top               26
#> 8          sub-15  23   m right arm on top               23
#> 9          sub-16  21   f  left arm on top               21
#> 10         sub-17  21   f right arm on top               21
#> 11         sub-18  20   f  left arm on top               25
#> 12         sub-19  29   m right arm on top               27
#> 13         sub-20  25   f  left arm on top               22
#> 14         sub-21  22   f right arm on top               23
#> 15         sub-22  27   m right arm on top               27
#> 16         sub-23  23   m right arm on top               26
#> 17         sub-24  23   m right arm on top               25
#> 18         sub-25  21   m right arm on top               27
#> 19         sub-26  20   f right arm on top               21
#> 20         sub-27  19   f right arm on top               20
#> 21         sub-28  29   m  left arm on top               22
```

``` r

head(data_loaded$task_data)
#>   participant_id session     task   run trial_in_run posture stim_side
#> 1         sub-10  ses-01 task-LID run-1            1 crossed      same
#> 2         sub-10  ses-01 task-LID run-1            2 crossed different
#> 3         sub-10  ses-01 task-LID run-1            3 crossed      same
#> 4         sub-10  ses-01 task-LID run-1            4 crossed      same
#> 5         sub-10  ses-01 task-LID run-1            5 crossed      same
#> 6         sub-10  ses-01 task-LID run-1            6 crossed      same
#>   stim_segment soa tactor1side tactor1segment tactor2side tactor2segment
#> 1    different  50        left          upper        left          lower
#> 2    different 300       right          lower        left          upper
#> 3         same  50        left          lower        left          lower
#> 4         same  50       right          lower       right          lower
#> 5    different 800        left          lower        left          upper
#> 6         same 100       right          lower       right          lower
#>   response_correct   rt trial
#> 1                1 1460     1
#> 2                1 1081     2
#> 3                1 1163     3
#> 4                1 1428     4
#> 5                1 2893     5
#> 6                1 1236     6
```
