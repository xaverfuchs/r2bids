# BIDS conversion example with physiological data

``` r

library(r2bids)
library(dplyr)
```

This vignette shows how to store continuous physiological recordings in
BIDS, using skin temperature recordings as an example. The same steps
work for other recordings that are sampled at a constant rate, for
example heart rate, skin conductance or respiration.

We will go through these steps:

1.  Load and inspect the example data
2.  Add the start of the task
3.  Check the data
4.  Describe the recordings (metadata)
5.  Write the BIDS files
6.  Read the data back into R

## How BIDS stores physiological data

Physiological recordings are stored differently from behavioral data.
For each recording there are two files:

- `..._physio.tsv.gz`: the samples, one row per sample and one column
  per recorded signal. The file is compressed and has **no header row**.
- `..._physio.json`: the description of the file. Three fields are
  required:
  - `SamplingFrequency`: the number of samples per second (in Hz).
  - `StartTime`: the time of the first sample in seconds, relative to
    the start of the task. It is negative if the recording started
    before the task.
  - `Columns`: the names of the columns of the `.tsv.gz` file.

The time of each sample is not stored in the data file. It follows from
`StartTime` and `SamplingFrequency`: sample number *n* (counting from 0)
was taken at `StartTime + n / SamplingFrequency` seconds. This is why
BIDS needs the samples within one file to be evenly spaced.

## Step 1: Load and inspect the example data

The package contains skin temperature recordings of three participants
(see
[`?B082Data`](https://xaverfuchs.github.io/r2bids/reference/B082Data.md)).
Loading `B082Data` gives two data sets: `TemperatureData` with the
recordings and `StartTimes` with the start of the experiment for each
participant.

``` r

data(B082Data)
head(TemperatureData)
#> # A tibble: 6 × 4
#>   participant bodypart   temp timestamp          
#>   <chr>       <chr>     <dbl> <dttm>             
#> 1 B082_VP03   left hand  20.8 2021-02-18 14:58:59
#> 2 B082_VP03   left hand  20.8 2021-02-18 14:59:04
#> 3 B082_VP03   left hand  20.8 2021-02-18 14:59:09
#> 4 B082_VP03   left hand  20.9 2021-02-18 14:59:14
#> 5 B082_VP03   left hand  20.9 2021-02-18 14:59:19
#> 6 B082_VP03   left hand  21.0 2021-02-18 14:59:24
StartTimes
#>   participant           starttime
#> 1   B082_VP03 2021-02-18 15:18:48
#> 2   B082_VP04 2021-02-19 15:19:03
#> 3   B082_VP05 2021-02-22 14:31:47
```

The recordings are in long format: one row per sample and sensor. This
is the usual format when data come from a recording device, and it is
the format
[`write_physio_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_physio_tsv.md)
expects.

Before converting, it is worth looking at how the sensors were sampled.
For each participant and sensor, we compute the number of samples, the
start of the recording and the interval between samples:

``` r

TemperatureData %>%
  group_by(participant, bodypart) %>%
  summarise(samples = n(),
            first_sample = min(timestamp),
            interval_s = median(diff(as.numeric(sort(timestamp)))),
            .groups = "drop")
#> # A tibble: 9 × 5
#>   participant bodypart   samples first_sample        interval_s
#>   <chr>       <chr>        <int> <dttm>                   <dbl>
#> 1 B082_VP03   left hand     1138 2021-02-18 14:58:59          5
#> 2 B082_VP03   neck          1102 2021-02-18 15:00:00          5
#> 3 B082_VP03   right hand    1065 2021-02-18 15:00:32          5
#> 4 B082_VP04   left hand      910 2021-02-19 15:01:25          5
#> 5 B082_VP04   neck           928 2021-02-19 15:01:54          5
#> 6 B082_VP04   right hand    2091 2021-02-19 15:02:21          5
#> 7 B082_VP05   left hand     1161 2021-02-22 13:54:52          5
#> 8 B082_VP05   neck          1180 2021-02-22 13:55:31          5
#> 9 B082_VP05   right hand    1200 2021-02-22 13:56:12          5
```

This shows two things that are typical for real recordings:

- **Each sensor has its own start time.** The loggers were started by
  hand one after the other, so their samples do not line up. We
  therefore store each sensor in its own file. BIDS uses the
  `recording-<label>` part of the file name for this, for example
  `recording-lefthand`.
- **The loggers took one sample every 5 seconds (0.2 Hz).** We do not
  need to specify this anywhere:
  [`write_physio_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_physio_tsv.md)
  computes the sampling frequency from the time stamps. It is stored
  separately for every file, so recordings with different sampling rates
  (for example after changing the logger settings during a study) can be
  stored in the same data set.

## Step 2: Add the start of the task

To compute `StartTime`, we need to know when the task started. The start
times come from the program that ran the experiment (PsychoPy), so they
are in a separate data set. We add them to the recordings with a join,
so that every row carries the start time of its participant:

``` r

physio_data <- left_join(TemperatureData, StartTimes, by = "participant")
head(physio_data)
#> # A tibble: 6 × 5
#>   participant bodypart   temp timestamp           starttime          
#>   <chr>       <chr>     <dbl> <dttm>              <dttm>             
#> 1 B082_VP03   left hand  20.8 2021-02-18 14:58:59 2021-02-18 15:18:48
#> 2 B082_VP03   left hand  20.8 2021-02-18 14:59:04 2021-02-18 15:18:48
#> 3 B082_VP03   left hand  20.8 2021-02-18 14:59:09 2021-02-18 15:18:48
#> 4 B082_VP03   left hand  20.9 2021-02-18 14:59:14 2021-02-18 15:18:48
#> 5 B082_VP03   left hand  20.9 2021-02-18 14:59:19 2021-02-18 15:18:48
#> 6 B082_VP03   left hand  21.0 2021-02-18 14:59:24 2021-02-18 15:18:48
```

If you do not know when the task started, you can skip this step.
`StartTime` is then set to 0, which means that the time is counted from
the first sample of each recording.

## Step 3: Check the data

The file names are built from the labels of the participant, the
session, the task and the recording. In BIDS, these labels may only
contain letters and numbers.

We first add two columns:

- `session`: every subject needs a session folder for the Austrian
  NeuroCloud (ANC), even if there is only one session. Our participants
  have one session each.
- `recording`: the label of each sensor in the file name. We create it
  from `bodypart`, without the space.

``` r

physio_data <- physio_data %>%
  mutate(session = 1,
         recording = recode(bodypart,
                            "left hand" = "lefthand",
                            "right hand" = "righthand",
                            "neck" = "neck"))
```

Then we check the data with
[`check_task_data()`](https://xaverfuchs.github.io/r2bids/reference/check_task_data.md),
as for behavioral data. The participant identifiers (for example
“B082_VP03”) contain an underscore, which is not allowed in BIDS labels.
The function removes it and warns about it:

``` r

physio_data <- check_task_data(physio_data, participant_col = "participant", session_col = "session")
#> 
#> Step 1: checking variable labels in task data
#> checking variable bodypart
#> renamed variable label: left hand -> left_hand
#> renamed variable label: right hand -> right_hand
#> checking variable recording
#> 
#> Step 2: checking participant and session identifiers
#> renamed variable: participant -> participant_id
#> Warning: BIDS labels may only contain letters and numbers. Other characters
#> were removed from the participant labels: B082_VP03 -> B082VP03, B082_VP04 ->
#> B082VP04, B082_VP05 -> B082VP05
#> renamed ids to sub-B082VP03, sub-B082VP04, sub-B082VP05 ...
#> renamed sessions to ses-01 ...
#> 
#> Step 3: checking if all variable names are snake_case
head(physio_data)
#>   participant_id  bodypart   temp           timestamp           starttime
#> 1   sub-B082VP03 left_hand 20.796 2021-02-18 14:58:59 2021-02-18 15:18:48
#> 2   sub-B082VP03 left_hand 20.796 2021-02-18 14:59:04 2021-02-18 15:18:48
#> 3   sub-B082VP03 left_hand 20.796 2021-02-18 14:59:09 2021-02-18 15:18:48
#> 4   sub-B082VP03 left_hand 20.858 2021-02-18 14:59:14 2021-02-18 15:18:48
#> 5   sub-B082VP03 left_hand 20.921 2021-02-18 14:59:19 2021-02-18 15:18:48
#> 6   sub-B082VP03 left_hand 20.983 2021-02-18 14:59:24 2021-02-18 15:18:48
#>   session recording
#> 1  ses-01  lefthand
#> 2  ses-01  lefthand
#> 3  ses-01  lefthand
#> 4  ses-01  lefthand
#> 5  ses-01  lefthand
#> 6  ses-01  lefthand
```

## Step 4: Describe the recordings (metadata)

The metadata describes the recorded values. It is added to every
`_physio.json` file. Besides the description and units of the
temperature column, we add the name of the task, the type of recording
(`"generic"` for all physiological recordings except eye tracking) and a
description of the device. The BIDS validator recommends `TaskName` and
`PhysioType`; the other fields are optional.

``` r

meta_data_physio <- create_meta_data()

meta_data_physio <- add_meta_data(meta_data_physio, "TaskName", "tactile")
meta_data_physio <- add_meta_data(meta_data_physio, "PhysioType", "generic")

meta_data_physio <- add_meta_data(meta_data_physio, "temp",
                                  Description = "Skin temperature",
                                  Units = "degC")

meta_data_physio <- add_meta_data(meta_data_physio, "Manufacturer", "Maxim Integrated Products")
meta_data_physio <- add_meta_data(meta_data_physio, "ManufacturersModelName", "iButton DS1922L")
meta_data_physio <- add_meta_data(meta_data_physio, "Description",
  paste("Skin temperature recorded with cableless loggers at a resolution of 0.0625 degC.",
        "The loggers were attached during the instruction phase, before the experiment began."))
```

## Step 5: Write the BIDS files

[`write_physio_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_physio_tsv.md)
works like
[`write_task_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_task_tsv.md):
the file name variables decide which rows go into which file. Here, one
file is written per participant, session and recording. The task is not
a column in the data, so we give its label directly
(`"tactile" = "task"`).

``` r

bids_dir <- file.path(tempdir(), "example_bids_physio")

write_physio_tsv(physio_data, bids_dir = bids_dir,
                 value_cols = "temp",
                 time_col = "timestamp",
                 task_start_col = "starttime",
                 meta_data = meta_data_physio,
                 filename_variables = c("participant_id", "session", "tactile" = "task", "recording"))
#> Variable task does not exist in the data and will be imputed as tactile
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpHTkNPJ/example_bids_physio/sub-B082VP03/ses-01/beh
#> Physio data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpHTkNPJ/example_bids_physio/sub-B082VP03/ses-01/beh/sub-B082VP03_ses-01_task-tactile_recording-lefthand_physio.tsv.gz
#> Physio data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpHTkNPJ/example_bids_physio/sub-B082VP03/ses-01/beh/sub-B082VP03_ses-01_task-tactile_recording-neck_physio.tsv.gz
#> Physio data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpHTkNPJ/example_bids_physio/sub-B082VP03/ses-01/beh/sub-B082VP03_ses-01_task-tactile_recording-righthand_physio.tsv.gz
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpHTkNPJ/example_bids_physio/sub-B082VP04/ses-01/beh
#> Physio data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpHTkNPJ/example_bids_physio/sub-B082VP04/ses-01/beh/sub-B082VP04_ses-01_task-tactile_recording-lefthand_physio.tsv.gz
#> Physio data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpHTkNPJ/example_bids_physio/sub-B082VP04/ses-01/beh/sub-B082VP04_ses-01_task-tactile_recording-neck_physio.tsv.gz
#> Physio data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpHTkNPJ/example_bids_physio/sub-B082VP04/ses-01/beh/sub-B082VP04_ses-01_task-tactile_recording-righthand_physio.tsv.gz
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpHTkNPJ/example_bids_physio/sub-B082VP05/ses-01/beh
#> Physio data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpHTkNPJ/example_bids_physio/sub-B082VP05/ses-01/beh/sub-B082VP05_ses-01_task-tactile_recording-lefthand_physio.tsv.gz
#> Physio data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpHTkNPJ/example_bids_physio/sub-B082VP05/ses-01/beh/sub-B082VP05_ses-01_task-tactile_recording-neck_physio.tsv.gz
#> Physio data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpHTkNPJ/example_bids_physio/sub-B082VP05/ses-01/beh/sub-B082VP05_ses-01_task-tactile_recording-righthand_physio.tsv.gz
```

For participant B082_VP03, we now have three pairs of files, one per
sensor:

``` r

list.files(file.path(bids_dir, "sub-B082VP03"), recursive = TRUE)
#> [1] "ses-01/beh/sub-B082VP03_ses-01_task-tactile_recording-lefthand_physio.json"   
#> [2] "ses-01/beh/sub-B082VP03_ses-01_task-tactile_recording-lefthand_physio.tsv.gz" 
#> [3] "ses-01/beh/sub-B082VP03_ses-01_task-tactile_recording-neck_physio.json"       
#> [4] "ses-01/beh/sub-B082VP03_ses-01_task-tactile_recording-neck_physio.tsv.gz"     
#> [5] "ses-01/beh/sub-B082VP03_ses-01_task-tactile_recording-righthand_physio.json"  
#> [6] "ses-01/beh/sub-B082VP03_ses-01_task-tactile_recording-righthand_physio.tsv.gz"
```

The JSON file of the left hand shows the sampling frequency, the start
time and the description:

``` r

json_file <- file.path(bids_dir, "sub-B082VP03", "ses-01", "beh",
                       "sub-B082VP03_ses-01_task-tactile_recording-lefthand_physio.json")
cat(readLines(json_file), sep = "\n")
#> {
#>   "SamplingFrequency": 0.2,
#>   "StartTime": -1189,
#>   "Columns": ["temp"],
#>   "TaskName": "tactile",
#>   "PhysioType": "generic",
#>   "temp": {
#>     "Description": "Skin temperature",
#>     "Units": "degC"
#>   },
#>   "Manufacturer": "Maxim Integrated Products",
#>   "ManufacturersModelName": "iButton DS1922L",
#>   "Description": "Skin temperature recorded with cableless loggers at a resolution of 0.0625 degC. The loggers were attached during the instruction phase, before the experiment began."
#> }
```

The left-hand logger of this participant was started 1189 seconds (about
20 minutes) before the task began, so `StartTime` is -1189.

Before uploading a data set, check it with the [BIDS
validator](https://bids-standard.github.io/bids-validator/). A complete
data set also needs the files at the top level, such as
`dataset_description.json`, `README.md` and `participants.tsv` (see
vignette A).

## Step 6: Read the data back into R

[`read_bids()`](https://xaverfuchs.github.io/r2bids/reference/read_bids.md)
reads physiological data with `data_type = "physio"`. To get the
recording label as a column, we add the `recording-` prefix to the file
name variables:

``` r

imported <- read_bids(bids_dir, data_type = "physio",
                      filename_prefixes = c("sub-", "ses-", "recording-"),
                      filename_variables = c("participant", "session", "recording"))
#> Task data loaded from all task files.
#> Warning in read_bids(bids_dir, data_type = "physio", filename_prefixes =
#> c("sub-", : No participants.tsv file found in the BIDS directory.
head(imported$physio_data)
#>    participant session          recording  time   temp
#> 1 sub-B082VP03  ses-01 recording-lefthand -1189 20.796
#> 2 sub-B082VP03  ses-01 recording-lefthand -1184 20.796
#> 3 sub-B082VP03  ses-01 recording-lefthand -1179 20.796
#> 4 sub-B082VP03  ses-01 recording-lefthand -1174 20.858
#> 5 sub-B082VP03  ses-01 recording-lefthand -1169 20.921
#> 6 sub-B082VP03  ses-01 recording-lefthand -1164 20.983
```

The warning about the missing `participants.tsv` file is expected here,
because we have only written the physiological data in this example.

The column `time` is the time of each sample in seconds, relative to the
start of the task. This makes it easy to compare the recordings of
different participants, for example the left hand of all participants:

``` r

left_hand <- imported$physio_data %>% filter(recording == "recording-lefthand")

plot(NULL, xlim = range(left_hand$time) / 60, ylim = range(left_hand$temp, na.rm = TRUE),
     xlab = "Time relative to the start of the task (minutes)", ylab = "Skin temperature (degC)",
     main = "Left hand")
abline(v = 0, lty = 2)
participants <- unique(left_hand$participant)
for (i in seq_along(participants)) {
  one <- left_hand %>% filter(participant == participants[i])
  lines(one$time / 60, one$temp, col = i)
}
legend("topleft", legend = participants, col = seq_along(participants), lty = 1, bty = "n")
```

![](C_Example_with_physiology_data_files/figure-html/unnamed-chunk-12-1.png)
