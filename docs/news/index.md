# Changelog

## r2bids (development version)

### Breaking change

- [`read_bids()`](https://xaverfuchs.github.io/r2bids/reference/read_bids.md)
  now names the participant column `participant_id` by default (before:
  `participant`), the same name the check and write functions use. Data
  written with the package are now read back with the same column names.
  To get the old name, use
  `read_bids(..., filename_variables = c("participant", "session"))`.

### New features

- Questionnaires:
  [`write_phenotype_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_phenotype_tsv.md)
  writes questionnaire data to the `phenotype/` folder
  (`<measurement_tool>.tsv` with one row per participant, and a JSON
  file with `MeasurementToolMetadata` and the column descriptions).
  Participants listed in `participants.tsv` without questionnaire data
  get `n/a` rows; participants missing from `participants.tsv` give a
  warning. Questionnaires given in several sessions are written to
  `<measurement_tool>_ses-<label>.tsv`.
- `read_bids(data_type = "phenotype")` reads all questionnaires back, as
  a list with one data frame per questionnaire.
- [`write_task_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_task_tsv.md)
  and
  [`write_physio_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_physio_tsv.md)
  warn when there is no session folder (`ses-`), because some
  repositories require one.
- [`write_dataset_description()`](https://xaverfuchs.github.io/r2bids/reference/write_dataset_description.md)
  writes `dataset_description.json` (name, BIDS version, data set type,
  authors and any further BIDS fields such as `Funding`,
  `EthicsApprovals` or `License`).
- `write_meta_data(data_type = "participants")` adds standard
  annotations (Neurobagel) to `participant_id`, `age` and `sex`, which
  make a data set searchable by participant characteristics, for example
  in the Austrian NeuroCloud.
  [`write_phenotype_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_phenotype_tsv.md)
  adds the annotation of `participant_id`. Both can be switched off with
  `annotations = FALSE`.
- [`write_phenotype_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_phenotype_tsv.md)
  now always writes the JSON file of a questionnaire.
- [`check_participant_data()`](https://xaverfuchs.github.io/r2bids/reference/check_participant_data.md)
  sets ages above 89 to 89, with a warning, so that very old
  participants cannot be identified.
- The example data `B082Data` now also contain ratings (`Ratings`), the
  items of the Hospital Anxiety and Depression Scale (`HADS`) and age
  and sex (`Demo`). New vignette
  “D_Example_with_ratings_and_questionnaires”.

## r2bids 0.1.0

### New features

- Physiological recordings:
  [`write_physio_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_physio_tsv.md)
  writes continuous recordings (for example skin temperature) as BIDS
  `_physio.tsv.gz` files with a `_physio.json` file each. The sampling
  frequency is computed from the time stamps, and `StartTime` from an
  optional column with the start of the task.
- `read_bids(data_type = "physio")` reads physiological recordings back,
  with a column `time` in seconds relative to the start of the task.
- New example data set `B082Data` (skin temperature recordings) and a
  new vignette “C_Example_with_physiology_data”.
- Participant, session and other labels in file names may only contain
  letters and numbers. Other characters (for example the underscore in
  “B082_VP01”) are now removed with a warning, instead of stopping with
  an error or producing invalid file names.
- Session labels can now be text (for example “pre” becomes “ses-pre”);
  before, only numbers were allowed.
- [`check_participant_data()`](https://xaverfuchs.github.io/r2bids/reference/check_participant_data.md)
  and
  [`write_participants_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_participants_tsv.md)
  warn if a participant has different values in different rows (for
  example two different ages), because `participants.tsv` needs one row
  per participant.
- [`check_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/check_meta_data.md)
  accepts plain named lists and no longer warns about general fields
  like `TaskName`.

### Bug fixes

- Missing values are written as `n/a`, as BIDS requires (before: `NA`).
  [`read_bids()`](https://xaverfuchs.github.io/r2bids/reference/read_bids.md)
  reads both.
- [`read_bids()`](https://xaverfuchs.github.io/r2bids/reference/read_bids.md)
  no longer fails on values with apostrophes or `#`, keeps column names
  as they are, and combines files with different columns (missing
  columns are filled with `NA`).
- [`write_task_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_task_tsv.md):
  `include_variables` now keeps the variables (before, it removed them);
  a single path or file name variable (for example no sessions) no
  longer fails; prefixes are only removed at the start of a value.
- [`check_task_data()`](https://xaverfuchs.github.io/r2bids/reference/check_task_data.md)
  no longer fails when relabelling columns that contain `NA` or are
  factors.
- [`write_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/write_meta_data.md)
  works without the `data_type` argument (default `"beh"`).
- Clear error messages when a file name variable is missing from the
  data.

### Documentation

- Vignettes A (toy data) and B (real data) were rewritten for the
  current functions.
- The README is shorter and lists what the package does not cover yet.
- Tests for all functions (`tests/testthat/`).

### Other changes

- New dependency: `dplyr`. Minimum R version is now 3.5.0.

## r2bids 0.0.2

- First version on GitHub.
