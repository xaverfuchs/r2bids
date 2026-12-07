# BIDS + ANC requirements relevant to r2bids

Reference notes compiled 2026-11-19 from the BIDS specification and the ANC handbook (https://handbook.anc.plus.ac.at). Use as the checklist when fixing and extending r2bids.

## BIDS basics (behavioral data)

- Layout: `sub-<label>/[ses-<label>/]beh/`
- File names: `sub-<label>[_ses-<label>]_task-<label>[_acq-<label>][_run-<index>]_<suffix>.<ext>`, with suffix `beh`, `events`, `physio` or `stim`.
- `_events.tsv` MUST have `onset` and `duration` columns; tables without them MUST be named `_beh.tsv`.
- Labels (sub, ses, task, acq, ...) are alphanumeric only: no `_`, `-` or spaces. Task labels must be the same across subjects and sessions.
- TSV files: tab-separated, header row, missing values written as `n/a`.
- Column descriptions go in a JSON sidecar; per column: `LongName`, `Description`, `Levels`, `Units`, `TermURL`, `HED`.
- Inheritance: a root-level `task-<label>_beh.json` or `task-<label>_events.json` applies to all files with the same `task-<label>`; the label must match the file names exactly.
- Phenotype/questionnaire data: `phenotype/<measurement_tool>.tsv` + `.json`, one row per participant, combined across subjects.

## ANC-specific requirements (on top of BIDS)

- Must pass the latest BIDS validator on every change, plus the ANC "template validator".
- Raw data only; no derivatives; no source data (exception: original logs such as PsychoPy or E-Prime files).
- **Every subject needs at least one `ses-` folder**, even with a single session.
- Required files at the dataset root:
  - `README.md` (edited from the template; overview, methods, missing data, data access, references)
  - `CITATION.cff` (title, authors, abstract required; keywords and preferred-citation recommended)
  - `dataset_description.json`: `Name`, `BIDSVersion`, `HEDVersion` (if HED is used), `DatasetType: "raw"`, `Funding`, `EthicsApprovals`
  - `participants.tsv` + `participants.json`
- `participants.tsv`: at least `participant_id`, `age`, `sex`. Age is an integer, ages over 89 recorded as `89`. Sex is lowercase `m`, `f` or `o`. No personal data in extra columns.
- `participants.json`: BIDS fields plus Neurobagel `Annotations` (`IsAbout`, `VariableType`, `Format`, `MissingValues`), e.g.
  - participant_id: `nb:ParticipantID`, `Identifier`
  - age: `nb:Age`, `Continuous`, `nb:FromFloat`
  - sex: `nb:Sex`, `Categorical`, levels mapped to SNOMED terms
  The template validator checks this structure for participant_id, age and sex.
- Every custom TSV column needs at least a `Description` in its JSON (validator code 82 is treated as an error).
- Task data: `_beh.tsv` is accepted (confirmed by Xaver, 2026-11-30). If event files are used: `_events.tsv` (`onset`, `duration`; `event_type` recommended; one column per event property) and one root-level `task-<name>_events.json` describing every column. HED annotation recommended.
- Questionnaires: `phenotype/<tool>.tsv` + `.json`. The JSON has a `MeasurementToolMetadata` block (Description, optional TermURL) plus one entry per column; `participant_id` carries a Neurobagel annotation. ANC workarounds:
  - pre-screening data: `phenotype/extra/` + listed in `.bidsignore`
  - participants missing a questionnaire: rows with `n/a`
  - longitudinal measures: `<tool>_ses-<label>.tsv`
- Alternative accepted format: PRISM (a BIDS extension with per-subject `survey/` folders).

## Sources

- BIDS home: https://bids.neuroimaging.io/
- BIDS behavioral experiments: https://bids-specification.readthedocs.io/en/latest/modality-specific-files/behavioral-experiments.html
- BIDS common principles: https://bids-specification.readthedocs.io/en/stable/common-principles.html
- ANC home: https://anc.plus.ac.at/
- ANC data format requirements: https://handbook.anc.plus.ac.at/terms/data_format_requirements/
- ANC metadata specification: https://handbook.anc.plus.ac.at/terms/metadata_specification/
- ANC general metadata: https://handbook.anc.plus.ac.at/onboarding/general_onboarding/general_metadata/
- ANC participant metadata: https://handbook.anc.plus.ac.at/onboarding/general_onboarding/participant_metadata/
- ANC task / HED annotations: https://handbook.anc.plus.ac.at/onboarding/general_onboarding/task_experiment_data/
- ANC questionnaire route: https://handbook.anc.plus.ac.at/onboarding/questionnaire_route/
- ANC questionnaire JSON: https://handbook.anc.plus.ac.at/onboarding/onboarding-guides/questionnaire/step2_json/
- ANC template validator: https://handbook.anc.plus.ac.at/ops/data-steward/services/template_validator/
- ANC physiological data (not yet read): https://handbook.anc.plus.ac.at/onboarding/onboarding_physio/

## ANC details re-read 2026-12-07 (exact structures)

### participants.json (ANC participant metadata page)

The example in the handbook, per column (keys and values exactly as given there):

- `participant_id`: `Description`; `Annotations`: `IsAbout` = {`TermURL`: "nb:ParticipantID", `Label`: "Participant ID"},
  `VariableType`: "Identifier"
- `age`: `Description` ("Age of the participant in years"), `Units`: "years"; `Annotations`: `IsAbout` =
  {`TermURL`: "nb:Age", `Label`: "Age"}, `VariableType`: "Continuous", `Format` = {`TermURL`: "nb:FromFloat",
  `Label`: "float"}, `MissingValues`: ["n/a"]
- `sex`: `Description`; BIDS `Levels` (f/m/o, each with `Description` and `TermURL`); `Annotations`: `IsAbout` =
  {`TermURL`: "nb:Sex", `Label`: "Sex"}, `VariableType`: "Categorical", `Levels` = {f: {`TermURL`:
  "snomed:248152002", `Label`: "Female"}, m: {"snomed:248153007", "Male"}, o: {"snomed:32570681000036106",
  "Other"}}, `MissingValues`: ["n/a"]
- Ages given as ranges (e.g. "30-35") use `Format` "nb:FromRange" instead.
- Diagnosis/group columns: categorical with SNOMED or NCIT terms per level (example in the handbook: `deafness`).
- The handbook recommends the Neurobagel annotation tool for writing these annotations.

### Questionnaires (ANC questionnaire steps 1 and 2)

- One `<measurement_tool>.tsv` + `.json` per questionnaire, named after it (e.g. `beck_depression_inventory.tsv`).
- `participant_id` is the first column. **Every participant in `participants.tsv` needs a row in every questionnaire
  file**; missing data as `n/a` (also for drop-outs).
- Repeated questionnaires: `<measurement_tool>_ses-01.tsv`, `<measurement_tool>_ses-02.tsv`.
- Pre-screening: subfolder such as `phenotype/pheno-extra/`, listed in `.bidsignore`.
- Response values must be numeric (text answers converted, mapping in `Levels`); free text may stay text.
- The handbook describes item-level columns only; sum scores are not mentioned (BIDS allows them, flagged
  `Derivative: true`).
- JSON: `MeasurementToolMetadata` = {`Description`, `TermURL` (SNOMED or Cognitive Atlas; omit if none)}.
  Discrete items: `LongName`, `Description`, `Levels`. Continuous/free-text items: `LongName`, `Description`.
- `participant_id` annotation in questionnaire files **differs from participants.json**: `Annotations`: `IsAbout` =
  {`Label`: "Subject Unique Identifier", `TermURL`: "nb:ParticipantID"}, `Identifies`: "participant".
