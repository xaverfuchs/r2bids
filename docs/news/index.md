# Changelog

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
