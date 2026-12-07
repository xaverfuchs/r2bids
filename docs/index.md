# r2bids: convert data between R and BIDS

![r2bids logo](reference/figures/logo.png)

*r2bids* converts data from R data frames to the [BIDS
format](https://bids.neuroimaging.io/) and back. BIDS (Brain Imaging
Data Structure) is a standard for storing neuroscience data sets
together with structured descriptions of participants, tasks and
variables. It is required, for example, by the [Austrian NeuroCloud
(ANC)](https://anc.plus.ac.at/).

The package handles:

- **Behavioral data** in a trial structure (for example one row per
  trial), written as `_beh.tsv` files.
- **Physiological recordings** sampled at a constant rate (for example
  skin temperature, heart rate or respiration), written as
  `_physio.tsv.gz` files.
- **Questionnaires** (one row per participant), written to the
  `phenotype/` folder.
- **Participant information**, written as `participants.tsv`.
- **Metadata** describing the variables and the data set, written as
  JSON files.

It checks and fixes common problems on the way (variable names,
participant and session labels, missing values) and reads BIDS data back
into R.

## Installation

Install *r2bids* from [GitHub](https://github.com/xaverfuchs/r2bids):

``` r

# install.packages("remotes")
remotes::install_github("xaverfuchs/r2bids")
```

To install a specific version, add its tag, for example
`remotes::install_github("xaverfuchs/r2bids@v0.1.0")`.

## Getting started

The typical workflow has five steps:

1.  **Check** the data:
    [`check_task_data()`](https://xaverfuchs.github.io/r2bids/reference/check_task_data.md)
    and
    [`check_participant_data()`](https://xaverfuchs.github.io/r2bids/reference/check_participant_data.md)
    rename variables and labels to follow BIDS conventions and report
    what they changed.
2.  **Describe** the variables:
    [`create_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/create_meta_data.md)
    and
    [`add_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/add_meta_data.md)
    build the metadata,
    [`check_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/check_meta_data.md)
    compares it with the data.
3.  **Write** the files:
    [`write_task_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_task_tsv.md),
    [`write_physio_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_physio_tsv.md),
    [`write_phenotype_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_phenotype_tsv.md)
    and
    [`write_participants_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_participants_tsv.md).
4.  **Write** the metadata:
    [`write_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/write_meta_data.md)
    for the variables and
    [`write_dataset_description()`](https://xaverfuchs.github.io/r2bids/reference/write_dataset_description.md)
    for the data set as a whole.
5.  **Read** the data back into R:
    [`read_bids()`](https://xaverfuchs.github.io/r2bids/reference/read_bids.md).

A minimal example with behavioral data:

``` r

library(r2bids)

# Task data: one row per participant and session
task_data <- data.frame(participant = c(1, 2, 1, 2),
                        session = c(1, 1, 2, 2),
                        ResponseTime = c(350, 400, 415, 372))

# 1. Check: renames to participant_id = "sub-1", session = "ses-01", response_time
task_data <- check_task_data(task_data, participant_col = "participant", session_col = "session")

# 2. Describe the variables
meta_data <- create_meta_data()
meta_data <- add_meta_data(meta_data, "TaskName", "reaction")
meta_data <- add_meta_data(meta_data, "response_time", Description = "Response time", Units = "ms")

# 3. and 4. Write the files and the metadata
bids_dir <- file.path(tempdir(), "example_bids")
write_task_tsv(task_data, bids_dir,
               filename_prefixes = c("sub-", "ses-", "task-"),
               filename_variables = c("participant_id", "session", "reaction" = "task"))
write_meta_data(meta_data, bids_dir, task_name = "reaction", data_type = "beh")

list.files(bids_dir, recursive = TRUE)
#> [1] "sub-1/ses-01/beh/sub-1_ses-01_task-reaction_beh.tsv"
#> [2] "sub-1/ses-02/beh/sub-1_ses-02_task-reaction_beh.tsv"
#> [3] "sub-2/ses-01/beh/sub-2_ses-01_task-reaction_beh.tsv"
#> [4] "sub-2/ses-02/beh/sub-2_ses-02_task-reaction_beh.tsv"
#> [5] "task-reaction_beh.json"

# 5. Read the data back
read_bids(bids_dir)$task_data
#>   participant_id session response_time
#> 1          sub-1  ses-01           350
#> 2          sub-1  ses-02           415
#> 3          sub-2  ses-01           400
#> 4          sub-2  ses-02           372
```

## Documentation

The vignettes walk through complete examples:

- [A: Example with toy
  data](https://xaverfuchs.github.io/r2bids/articles/A_Example_with_toy_data.html):
  the basic workflow with task data, participant data and metadata.
- [B: Example with real
  data](https://xaverfuchs.github.io/r2bids/articles/B_Example_with_real_data.html):
  the same workflow with data from a tactile perception study (included
  in the package as `B006Data`).
- [C: Example with physiological
  data](https://xaverfuchs.github.io/r2bids/articles/C_Example_with_physiology_data.html):
  skin temperature recordings (included as `B082Data`).
- [D: Example with ratings and
  questionnaires](https://xaverfuchs.github.io/r2bids/articles/D_Example_with_ratings_and_questionnaires.html):
  ratings given during an experiment, a questionnaire, and a complete
  small data set.

All functions are described on the [package
website](https://xaverfuchs.github.io/r2bids/reference/) and in the R
help (for example
[`?write_physio_tsv`](https://xaverfuchs.github.io/r2bids/reference/write_physio_tsv.md)).
The changes between versions are listed in the
[changelog](https://xaverfuchs.github.io/r2bids/news/).

## Limitations

*r2bids* writes the data files, their metadata and
`dataset_description.json`. Some parts of a data set are not covered:

- `README.md` and `CITATION.cff` at the top level of a data set have to
  be written by hand. Repositories often provide templates for them (the
  ANC does).
- Behavioral data are written as `_beh.tsv` files. Event files
  (`_events.tsv`, with `onset` and `duration` columns) are not supported
  yet.
- Standard annotations (Neurobagel) are added automatically for
  `participant_id`, `age` and `sex`. Other participant columns, such as
  a diagnosis, have to be annotated by hand.

Before uploading, check the data set with the [BIDS
validator](https://bids-standard.github.io/bids-validator/).
