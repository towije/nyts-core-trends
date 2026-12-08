#!/usr/bin/env Rscript
# Execute each stage in an isolated R process from the repository root.
args <- commandArgs(trailingOnly = TRUE)
mode <- if (length(args)) args[1] else "figures"
if (!mode %in% c("figures", "analysis", "subgroup", "full"))
  stop("Usage: Rscript run_all.R [figures|analysis|subgroup|full]")
if (!file.exists("survey-design-utils.r") || !file.exists("metadata/source_files.tsv"))
  stop("Run from the repository root.")
Sys.setenv(OMP_NUM_THREADS = "1")
required <- if (mode == "figures") c("data.table", "ggplot2") else c("data.table", "haven", "ggplot2", "scales", "survey")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install required R packages: ", paste(missing, collapse = ", "))
if (!capabilities("cairo")) stop("R must support Cairo PNG output; see doc/reproduction.md.")
final <- "data/final/nyts_1999_2025_crosssection.rds"
others <- setdiff(list.files("data/final", pattern = "\\.rds$", full.names = TRUE), final)
if (length(others)) stop("Unexpected RDS files in data/final: ", paste(others, collapse = ", "))
if (mode != "full" && !file.exists(final)) stop("Missing final analytical dataset.")
prepare <- c("010-structure.r", "020-extract-data.r", "025-fill-value-labels-from-codebooks.r",
  "030-candidate-concepts.r", "040-build-harmonization-crosswalk.r", "050-harmonize-yearly.r", "060-build-final-crosssection.r")
analysis <- c("080-multiuse-trends.r", "090-frequency-intensity-trends.r", "095-fda-2025-benchmark.r",
  "120-user-type-decomposition.r", "130-parallel-product-system-report.r", "140-product-count-definition-sensitivity.r",
  "150-scientific-product-taxonomy.r", "160-fixed-product-sensitivity.r", "170-common-scale-frequency-sensitivity.r")
tests <- c("test-fixed-product-sensitivity.r", "test-common-scale-frequency.r")
if (mode == "full") {
  manifest <- read.delim("metadata/source_files.tsv", stringsAsFactors = FALSE)
  expected_years <- as.character(sort(unique(manifest$year)))
  year_dirs <- list.dirs(".", recursive = FALSE, full.names = FALSE)
  year_dirs <- year_dirs[grepl("^[0-9]{4}$", year_dirs)]
  extra_years <- setdiff(year_dirs, expected_years)
  if (length(extra_years)) stop("Unexpected source-year directories: ", paste(extra_years, collapse = ", "))
  for (year in intersect(year_dirs, expected_years)) {
    sas_files <- list.files(year, pattern = "\\.sas7bdat$", ignore.case = TRUE)
    if (length(sas_files) != 1L) stop("Expected exactly one SAS dataset in ", year)
  }
  absent <- manifest$local_path[!file.exists(manifest$local_path)]
  if (length(absent)) stop("Download producer inputs listed in data/README.md. Missing: ", paste(absent, collapse = ", "))
  hash_tool <- Sys.which("shasum")
  hash_args <- c("-a", "256")
  if (!nzchar(hash_tool)) { hash_tool <- Sys.which("sha256sum"); hash_args <- character() }
  if (!nzchar(hash_tool)) stop("Source verification needs shasum or sha256sum.")
  for (i in seq_len(nrow(manifest))) {
    actual <- system2(hash_tool, c(hash_args, shQuote(manifest$local_path[i])), stdout = TRUE)
    if (!length(actual) || strsplit(actual[1], "[[:space:]]+")[[1]][1] != manifest$sha256[i])
      stop("Source checksum mismatch: ", manifest$local_path[i])
  }
  if (!nzchar(Sys.which("pdftotext"))) stop("Install Poppler (pdftotext) for codebook extraction.")
}
if (mode == "subgroup") {
  years <- c(1999, 2000, 2002, 2004, 2006, 2009, 2011:2014, 2019)
  needed <- sprintf("data/raw/nyts_%s_raw.rds", years)
  if (any(!file.exists(needed))) stop("Rebuild annual RDS inputs first; see data/README.md. Missing: ",
    paste(needed[!file.exists(needed)], collapse = ", "))
}
stages <- switch(mode,
  figures = "manuscript/build_results_assets.R",
  analysis = c(analysis, tests, "manuscript/build_results_assets.R"),
  subgroup = c("180-subgroup-robustness.r", "test-subgroup-robustness.r"),
  full = c(prepare, analysis, "180-subgroup-robustness.r", tests,
    "test-subgroup-robustness.r", "manuscript/build_results_assets.R"))
for (script in stages) {
  message("Running ", script)
  result <- system2(file.path(R.home("bin"), "Rscript"), shQuote(script))
  if (result != 0L) stop("Stage failed: ", script, " (status ", result, ")")
}
message("Completed route: ", mode)
