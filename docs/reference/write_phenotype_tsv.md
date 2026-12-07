# Create BIDS-compliant questionnaire (phenotype) files

This function writes questionnaire data, or other assessments with one
value per participant, to the `phenotype/` folder of a BIDS data set.
Each questionnaire gets its own pair of files:

- `phenotype/<measurement_tool>.tsv`: one row per participant, starting
  with the column `participant_id`, followed by one column per item (or
  score). Missing values are written as `n/a`.

- `phenotype/<measurement_tool>.json`: the description of the
  questionnaire and its columns.

## Usage

``` r
write_phenotype_tsv(
  data,
  bids_dir,
  measurement_tool,
  meta_data = NULL,
  session = NULL,
  annotations = TRUE
)
```

## Arguments

- data:

  A data frame with one row per participant: a column `participant_id`
  and one column per item or score.

- bids_dir:

  The directory where the BIDS data set will be saved.

- measurement_tool:

  Name of the questionnaire, used as file name, for example "stai".
  Letters, numbers and underscores are allowed.

- meta_data:

  Optional object of class "metadata" (see
  [`create_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/create_meta_data.md))
  or named list describing the questionnaire and its columns. A
  description of the questionnaire as a whole can be added as
  `MeasurementToolMetadata` with the fields `Description` and
  (optionally) `TermURL`, see the examples. Columns with computed scores
  can be marked with `Derivative = TRUE`.

- session:

  Optional session label (for example "01" or "ses-01") for
  questionnaires that were given in more than one session. The file is
  then called `<measurement_tool>_ses-<label>.tsv`. Default is NULL (no
  session).

- annotations:

  If TRUE (the default), `participant_id` is annotated in the JSON file,
  as required for example by the Austrian NeuroCloud (Neurobagel
  annotation). If it is not described in `meta_data`, it is added.

## Value

This function does not return anything but writes files to the output
directory.

## Details

Participant identifiers are adjusted like in
[`check_participant_data()`](https://xaverfuchs.github.io/r2bids/reference/check_participant_data.md):
the prefix "sub-" is added if it is missing, and characters other than
letters and numbers are removed with a warning.

If the data set already has a `participants.tsv` file, the questionnaire
is compared with it:

- Participants in the questionnaire that are not in `participants.tsv`
  give a warning, because BIDS requires every participant to be listed
  there. Write `participants.tsv` first.

- Participants in `participants.tsv` without questionnaire data get a
  row with `n/a`, so that the file lists all participants (some
  repositories, such as the Austrian NeuroCloud, ask for this).

Ratings that are given repeatedly within a session (for example after
each block of a task) are better stored as task data with one row per
rating, see
[`write_task_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_task_tsv.md).

## Examples

``` r
questionnaire <- data.frame(participant_id = c("sub-1", "sub-2"),
                            item1 = c(3, 4),
                            item2 = c(2, NA))

meta_data <- create_meta_data()
meta_data <- add_meta_data(meta_data, "MeasurementToolMetadata",
                           Description = "A short example questionnaire with two items.")
meta_data <- add_meta_data(meta_data, "item1", Description = "I feel calm.",
                           Levels = list("1" = "not at all", "2" = "a little",
                                         "3" = "moderately", "4" = "very much"))
meta_data <- add_meta_data(meta_data, "item2", Description = "I feel tense.",
                           Levels = list("1" = "not at all", "2" = "a little",
                                         "3" = "moderately", "4" = "very much"))

write_phenotype_tsv(questionnaire, bids_dir = "example_bids", measurement_tool = "example",
                    meta_data = meta_data)
#> Folder successfully created: example_bids/phenotype
#> Questionnaire data saved: example_bids/phenotype/example.tsv
#> Metadata JSON saved: example_bids/phenotype/example.json
#clean up
unlink("example_bids/", recursive = TRUE)
```
