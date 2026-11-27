# r2bids: goals and principles

Agreed 2026-11-19. Read this before changing the package.

## Goals

### Current
1. Fix obvious bugs in the existing functions.
2. Extend the package to write and read BIDS data containing physiology data (first use case: skin temperature recordings).

### Later
1. Progressively add features, e.g. reading and writing data in an event-based format (`_events.tsv` with `onset` and `duration`, as ANC requires for task data).

## Principles

1. **Simplicity and human readability.** No nested, complicated code and no special-case functions. Efficiency and brevity are happily traded for simplicity. In practice:
   - one exported function per file
   - internal helpers only when used at least twice
   - no class machinery beyond the existing `metadata` class
   - plain, readable steps over clever one-liners
2. **Few functions, swiss-army-knife style.** Prefer a small number of general functions with a `type` / `data_type` argument (e.g. `"beh"`, `"physio"`) over many specialised functions such as `write_physio()`.
3. **Prefer tidyverse where applicable.** Use it in new code. Existing base-R code is converted only when it is being changed anyway.
4. **Minimal dependencies.** Only base R, `jsonlite`, and individual tidyverse packages (e.g. `dplyr`, `readr`, `stringr`, `purrr`) listed in `Imports`; never the `tidyverse` meta-package. `testthat` is allowed under `Suggests` for tests (users never need to install it).
5. **Backward compatibility.** Existing exported functions keep their names, arguments and behaviour (bug fixes excepted). New features come as new arguments with defaults matching the old behaviour, or as new functions. If a breaking change becomes unavoidable, warn first with `.Deprecated()`; a true fresh start becomes version `1.0.0`.

## Working rules

- Claude only edits files. Claude never runs `git commit`, `git tag`, `git push` or other commands that change git history; Xaver reviews the changes and does all commits, tags and pushes himself.
- Claude tests all code itself in its own cloud workspace (R 4.3.3 with `devtools`, `testthat`, `roxygen2`), then writes the changed files into the package folder. Nothing is run on Xaver's computer.
- Every bug fix and new feature comes with a test in `tests/testthat/`. Before handing over, all tests pass and `R CMD check` is clean. Run the tests yourself with `devtools::test()`.
- Documentation in `man/` is generated with `roxygen2` from the comments in `R/`; never edit `man/*.Rd` by hand.
- Design decisions that affect how the package feels to use (e.g. one general `write_bids()` vs. dedicated functions) are decided while working with real data, not up front.

## Documentation style

- Headings in vignettes and documents use sentence case: only the first word and names are capitalised
  (e.g. "Step 1: Load and inspect the example data", not "Load and Inspect the Example Data").

## Versioning

- The version number lives in `DESCRIPTION` (`Version:`).
- Each release gets a git tag (e.g. `v0.0.2`) and can be installed with `remotes::install_github("xaverfuchs/r2bids@v0.0.2")`.
- Numbering: patch (`0.0.x`) for bug fixes, minor (`0.x.0`) for new features, major (`1.0.0`) for a breaking fresh start.
- R can only load one version of a package at a time, so old and new versions cannot be used side by side under the same name.
