# r2bids bug list (v0.0.2)

Found by code review on 2026-11-19 and confirmed by running the code (R 4.3.3). Status: `open` until fixed and covered by a test.

**All items fixed in version 0.0.3 (2026-11-19).** Tests are in `tests/testthat/`; `R CMD check` passes with no warnings or notes.

## Confirmed bugs

| # | Function | Problem | Observed | Status |
|---|----------|---------|----------|--------|
| 1 | `write_task_tsv`, `write_participants_tsv` | Missing values written as `NA` instead of BIDS `n/a` | file contains `NA` | fixed |
| 2 | `read_bids` | `n/a` not recognised as missing | numeric column read as text (`"1.5" "n/a"`) | fixed |
| 3 | `read_bids` | Apostrophe in a value (e.g. `don't`) breaks reading | error: `replacement has 1 row, data has 0` | fixed |
| 4 | `read_bids` | Column names are changed on reading | `my-col` becomes `my.col` | fixed |
| 5 | `write_task_tsv` | `include_variables` removes the variable instead of keeping it | `task` missing from file | fixed |
| 6 | `write_task_tsv` | Only one path variable (e.g. no sessions) crashes | error: `incorrect number of dimensions` | fixed |
| 7 | `read_bids` | Only one filename variable gives a garbled column name | column named `all_task_data[, filename_variables]` | fixed |
| 8 | `write_task_tsv` | Filename variable missing from data and not named: unclear crash | error: `undefined columns selected` | fixed |
| 9 | `check_task_data` | Relabelling a text column that contains `NA` crashes | error: `missing values are not allowed in subscripted assignments` | fixed |
| 10 | `check_task_data` | Relabelling a factor column crashes | warning `invalid factor level`, then error | fixed |
| 11 | `write_meta_data` | Fails when `data_type` is not given | error: `invalid 'description' argument` | fixed |
| 12 | `read_bids` | Files with different columns cannot be combined | error: `numbers of columns of arguments do not match` | fixed |
| 13 | `write_task_tsv` | Prefixes are removed anywhere inside values, not only at the start | task `presub-test` written as `task-pretest` | fixed |

## Too strict or inconsistent

| # | Function | Problem | Status |
|---|----------|---------|--------|
| 14 | `check_task_data` | Only numeric sessions allowed; BIDS allows labels like `ses-pre` | fixed |
| 15 | `check_participant_data`, `write_participants_tsv` | Duplicate participants with different values are not caught: `participants.tsv` gets two rows for `sub-1` | fixed |
| 16 | `read_bids` | A file without `ses-` in its name gets session `NA` silently | fixed |
| 17 | `read_bids` | Names the column `participant`, rest of the package uses `participant_id`. Kept for backward compatibility; now documented. Default changed to `participant_id` after 0.1.0 | fixed |

## Documentation and housekeeping

| # | Where | Problem | Status |
|---|-------|---------|--------|
| 18 | `write_task_tsv` example | Uses undefined `example_task_data2` | fixed |
| 19 | `write_meta_data` example | Calls non-existent `write_metadata()` | fixed |
| 20 | `add_meta_data`, `check_meta_data` examples | Use `labels`; BIDS key is `Levels` | fixed |
| 21 | `print_data_structure`, `write_participants_tsv` | Copy-pasted titles/descriptions; `age_col` not documented in `check_participant_data` | fixed |
| 22 | `create_meta_data.R` | Leftover comment lines at the end of the file | fixed |
| 23 | `check_meta_data` | Emoji in code cause an `R CMD check` warning | fixed |
| 24 | README | Task label mismatch: data files `task-reaction`, sidecar `task-ReactionTask_beh.json`, so the sidecar does not apply | fixed |
| 25 | `.Rbuildignore` | `Testing/`, `TODO/`, `example_bids/`, `scribble.R`, `develop_package.R` not excluded | fixed |

## Notes on the fixes

- Files written by v0.0.2 (with `NA` for missing values) are still read correctly.
- `read_bids` reads all columns as text first and sets the column types after combining the files, so a column gets the same type in all files (as before).
- New dependency: `dplyr` (for combining files with different columns). `utils` and `stats` are now declared (they are part of base R).
- Minimum R version raised from 2.10 to 3.5.0 (needed by `dplyr` and the example data file anyway).
- New internal (not exported) helper `warn_conflicting_participants()`, used by `check_participant_data()` and `write_participants_tsv()`.
- Additional checks fixed along the way: `R CMD check` notes about undeclared `utils`/`stats` functions, uncompressed example data, invalid `@param` names in `write_task_tsv`.
