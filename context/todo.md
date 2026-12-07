# r2bids to-do list

Tick items off with `[x]`. Newest decisions go in `goals_and_principles.md`.

## Setup
- [x] Create `context/` folder with BIDS/ANC requirements (`bids_anc_requirements.md`)
- [x] Write goals and principles (`goals_and_principles.md`)
- [x] Xaver: tag the last commit `1afe18b` as `v0.0.2` and push the tag (`git tag -a v0.0.2 1afe18b -m "State before overhaul"`, then `git push origin v0.0.2`)
- [x] Add `testthat` (Suggests) and a first test that runs the README example end to end
- [x] Add `Testing/`, `TODO/`, `example_bids/`, `scribble.R`, `develop_package.R` to `.Rbuildignore`

## Goal 1: fix obvious bugs
- [x] Review all files in `R/` and write a numbered bug list (`bug_list.md`, confirmed by running the code)
- [x] README example: task label mismatch (`task-reaction` data files vs. `task-ReactionTask_beh.json`, so inheritance fails)
- [x] Check that participant/session labels are cleaned to alphanumeric only (no `_` or `-` inside the label)
- [x] Old commit says "version 0.2" but `DESCRIPTION` says `0.0.2`: kept `0.0.x` numbering
- [x] Fix all bugs in `bug_list.md`; version bumped to `0.0.3`
- [x] ~~Xaver: review changes, commit, tag `v0.0.3`, push~~ (bug fixes committed together with the physio work; released as 0.1.0)
- [x] Copyright holder in `LICENSE` set to Xaver Fuchs, 2025
- [x] Re-knit `README.Rmd` once (edited by hand for the task label fix; `README.md` was edited to match) (done for 0.1.0)
- [x] ~~Update the pkgdown website (`docs/`) after the release~~ (part of the 0.1.0 release step)

## Documentation (vignettes)
- [x] Vignette A (toy data): rewritten for the current functions (old version used `check_input_data()`, `write_bids()`, `write_metadata()`)
- [x] Vignette B (real data, `B006Data`): rewritten for the current functions and moved to `vignettes/` (fixed: duplicate index entry, `gender` -> `sex`, `arm_top` levels)
- [x] Xaver: remove the old copy `TODO/B_Example_with_real_data.Rmd` (`git rm TODO/B_Example_with_real_data.Rmd`)
- [x] `check_meta_data()` accepts plain named lists and skips general fields like `TaskName`
- [x] Vignette C (physiology): first draft, `vignettes/C_Example_with_physiology_data.Rmd`
- [x] README shortened: minimal example, links to the vignettes, limitations (0.1.0)
- [x] `NEWS.md` (changelog), `DESCRIPTION` title/description mention physio data, grouped function overview on the website (`_pkgdown.yml`)
- [x] `context/README.md`: start-here page for new sessions (code map, workflow, workspace setup, gotchas)
- [x] Vignettes are built by `R CMD check`, so outdated code shows up as an error instead of going unnoticed

## Goal 2: physiology data (skin temperature)
- [x] Xaver: temperature example data in `data/B082Data.rda` (`TemperatureData`, `StartTimes`; 4 participants)
- [x] Document the new data set (`R/B082Data.R`)
- [ ] Xaver: check/complete the description in `R/B082Data.R` (study description, citation)
- [x] VP02 start time looked wrong: example data now uses participants VP03-VP05 instead (all loggers start 17-37 min before the task, 0.2 Hz)
- [ ] Xaver: decide whether to shift the recording dates in the example data (privacy)
- [x] Get details on the temperature files from Xaver (iButton DS1922L; VP01-02 at 1 Hz, VP03-04 at 0.2 Hz; one file per sensor because loggers start at different times)
- [x] BIDS physio format checked with the BIDS validator 3.0.2 (current, as used by ANC) and 1.15: no errors
- [ ] Design: extend the existing write/read functions with a `type` / `data_type` argument (`"physio"`) or add a general `write_bids()`, or dedicated functions: decide while working with the real temperature data
- [x] `write_physio_tsv()`: `_physio.tsv.gz` (gzipped, no header) + `_physio.json` (`SamplingFrequency` from time stamps, `StartTime` from task start column, `Columns`, metadata)
- [x] `read_bids(data_type = "physio")` reads physio data back (column `time` relative to task start)
- [x] Labels with characters other than letters/numbers (e.g. `B082_VP01`) are cleaned with a warning (check functions and writers)
- [x] Tests (`tests/testthat/test-physio.R`) + vignette C
- [ ] Xaver: evaluate vignette C and how the functions feel; refine
- [x] Version bumped to `0.1.0`
- [x] Xaver: release 0.1.0 (tagged `v0.1.0`)

## Version 0.2.0 (planned 2026-11-30, from the first real study conversion)

Order: small to large. Each step with tests, documentation and NEWS entry.

1. [x] Sessions: writers warn when there is no session folder in the path. Generic wording (not ANC-specific):
   no session folder; some repositories require one. Warning only, no error.
2. [x] `read_bids()` default name of the participant column changed to `participant_id` (breaking, in NEWS);
   vignettes, README and tests updated.
3. [x] Questionnaires in `phenotype/`: new function `write_phenotype_tsv()` (one file per questionnaire, one row per
   participant, JSON with `MeasurementToolMetadata`); `read_bids()` reads `phenotype/` back (one data frame per
   questionnaire); check that all participants are in `participants.tsv`; ANC conventions (`n/a` rows for missing
   participants, `<tool>_ses-<label>.tsv` for repeated questionnaires).
   Ratings at baseline and after each block are task data (`task-ratings`, `_beh.tsv`, one row per time point;
   validated with the BIDS validator, no errors), not phenotype.
   Done: writing, reading (`read_bids(data_type = "phenotype")`), tests; validator: no errors.
   Done 2026-12-07: `participant_id` in the phenotype JSON gets the ANC annotation; the JSON is always written.
4. [x] Participant metadata for the ANC: `check_participant_data()` caps ages above 89 (warning);
   `write_meta_data(data_type = "participants")` adds the Neurobagel annotations for `participant_id`, `age`, `sex`.
   Done 2026-12-07 (structure from the ANC handbook, see `bids_anc_requirements.md`); internal helper
   `add_neurobagel_annotations()`; switch off with `annotations = FALSE`.
5. [x] Top-level files: `write_dataset_description()` writes `dataset_description.json` (Name, BIDSVersion, DatasetType, Authors, Funding,
   EthicsApprovals, ...). `README.md` and `CITATION.cff` stay with the ANC templates.
6. [x] Vignette D: questionnaires and ratings with the B082 participants (ratings as `task-ratings`, one
   questionnaire in `phenotype/`, `dataset_description.json`, check with the BIDS validator).
   Example data in `B082Data.rda`: `Ratings`, `HADS` (14 items, no sum scores), `Demo`. Item descriptions are
   paraphrases (HADS wording is copyrighted). Questionnaire TermURL: snomed:445991008. Validator: no errors.
7. [ ] NEWS, README (Limitations), `context/`; version `0.2.0`.

## Later
- [ ] Event files (`_events.tsv` with `onset`, `duration`; root `task-<name>_events.json`): not required by the ANC
  (`_beh.tsv` is accepted). `write_task_tsv(data_type = "events")` already writes them; missing: check of
  `onset`/`duration`, reading back, documentation.
- [ ] HED annotations
