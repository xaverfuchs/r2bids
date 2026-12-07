# Write the dataset description of a BIDS data set

This function writes `dataset_description.json`, the file at the top
level of every BIDS data set that describes the data set as a whole: its
name, the BIDS version, the authors and, optionally, further information
such as funding, ethics approvals or a license.

## Usage

``` r
write_dataset_description(
  bids_dir,
  name,
  authors = NULL,
  ...,
  bids_version = "1.10.1",
  dataset_type = "raw"
)
```

## Arguments

- bids_dir:

  The directory of the BIDS data set.

- name:

  The name of the data set (`Name` in BIDS).

- authors:

  Character vector with the names of the authors (`Authors` in BIDS).
  Default is NULL (no authors).

- ...:

  Further fields with their BIDS names, for example
  `Funding = "Austrian Science Fund, grant XYZ"`.

- bids_version:

  The BIDS version the data set follows. Default is "1.10.1".

- dataset_type:

  "raw" (the default) for raw data or "derivative" for processed data.

## Value

This function does not return anything but writes
`dataset_description.json` to the BIDS directory.

## Details

Further fields are given with their BIDS names, for example `Funding`,
`EthicsApprovals`, `License`, `HowToAcknowledge`, `ReferencesAndLinks`,
`DatasetDOI` or `HEDVersion`. Fields that BIDS defines as lists
(`Authors`, `Funding`, `EthicsApprovals`, `ReferencesAndLinks`) are
always written as lists, even with one entry.

Some repositories require more fields than BIDS. The Austrian
NeuroCloud, for example, requires `HEDVersion` (also without HED
annotations), `Funding` and `EthicsApprovals`.

## Examples

``` r
write_dataset_description("example_bids", name = "Reaction time study",
                          authors = c("Jane Doe", "John Smith"),
                          License = "CC-BY-4.0",
                          EthicsApprovals = "Ethics committee of the example university, approval 01/2024")
#> Main BIDS directory successfully created: example_bids
#> Dataset description saved: example_bids/dataset_description.json
#clean up
unlink("example_bids/", recursive = TRUE)
```
