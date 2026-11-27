# Small helpers shared by the tests

# A fresh, empty folder for one test (inside R's temporary folder, removed when R closes)
new_bids_dir <- function() {
  tempfile("bids")
}

# Write a tsv file by hand (for testing the reading functions)
write_lines_to <- function(lines, bids_dir, file) {
  path <- file.path(bids_dir, file)
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, path)
}

# Find the single file matching a pattern below a folder
find_file <- function(bids_dir, pattern) {
  list.files(bids_dir, pattern = pattern, recursive = TRUE, full.names = TRUE)
}
