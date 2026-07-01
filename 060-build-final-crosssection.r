# ------------------------------------------------------------------------------
# title NYTS final pooled cross-section
# Created by: Tomasz Jerzyński
# Date: 2026-06-01
# ------------------------------------------------------------------------------
rm(list = ls())
library(data.table)
# ------------------------------------------------------------------------------
# sessionInfo()
# ------------------------------------------------------------------------------
# eoh
# ------------------------------------------------------------------------------

root_dir <- getwd()
metadata_dir <- file.path(root_dir, "metadata")
intermediate_dir <- file.path(root_dir, "data", "intermediate")
final_dir <- file.path(root_dir, "data", "final")
dir.create(final_dir, showWarnings = FALSE, recursive = TRUE)

crosswalk_version <- "v0.1.0"

extract_year <- function(path) {
  as.integer(sub(".*nyts_([0-9]{4})_harmonized\\.rds$", "\\1", basename(path)))
}

classify_column <- function(x) {
  fcase(
    grepl("^nyts_", x), "technical",
    grepl("^design__", x), "design",
    grepl("^respondent__", x), "respondent",
    default = "harmonized_concept"
  )
}

safe_pct <- function(num, den) {
  ifelse(den == 0, NA_real_, 100 * num / den)
}

harmonized_files <- list.files(
  intermediate_dir,
  pattern = "^nyts_[0-9]{4}_harmonized\\.rds$",
  full.names = TRUE
)

if (length(harmonized_files) == 0L) {
  stop("No yearly harmonized RDS files found in: ", intermediate_dir)
}

harmonized_files <- harmonized_files[order(extract_year(harmonized_files))]
years <- extract_year(harmonized_files)
year_span <- sprintf("%s_%s", min(years), max(years))

message("Reading yearly harmonized files: ", paste(years, collapse = ", "))

yearly <- lapply(harmonized_files, function(path) {
  dt <- as.data.table(readRDS(path))
  file_year <- extract_year(path)

  required <- c("nyts_survey_year", "nyts_row_id", "nyts_source_file")
  missing_required <- setdiff(required, names(dt))
  if (length(missing_required) > 0L) {
    stop("Missing required columns in ", basename(path), ": ", paste(missing_required, collapse = ", "))
  }

  if (!all(dt$nyts_survey_year == file_year, na.rm = TRUE)) {
    stop("nyts_survey_year mismatch in: ", basename(path))
  }

  dt[, nyts_case_id := paste(nyts_survey_year, nyts_row_id, sep = "_")]
  dt[, nyts_harmonization_version := crosswalk_version]
  dt[]
})

all_names <- unique(unlist(lapply(yearly, names), use.names = FALSE))

technical_order <- c(
  "nyts_case_id",
  "nyts_survey_year",
  "nyts_row_id",
  "nyts_source_file",
  "nyts_harmonization_version"
)

design_order <- c(
  "design__student_id",
  "design__weight",
  "design__psu",
  "design__stratum",
  "design__school_id",
  "design__survey_year"
)

respondent_order <- sort(grep("^respondent__", all_names, value = TRUE))
concept_order <- sort(setdiff(
  all_names,
  c(technical_order, design_order, respondent_order)
))

final_order <- c(
  intersect(technical_order, all_names),
  intersect(design_order, all_names),
  setdiff(grep("^design__", all_names, value = TRUE), design_order),
  respondent_order,
  concept_order
)
final_order <- unique(final_order)

yearly <- lapply(yearly, function(dt) {
  missing_cols <- setdiff(final_order, names(dt))
  if (length(missing_cols) > 0L) {
    dt[, (missing_cols) := NA_character_]
  }

  character_cols <- setdiff(final_order, c("nyts_survey_year", "nyts_row_id"))
  dt[, (character_cols) := lapply(.SD, as.character), .SDcols = character_cols]
  setcolorder(dt, final_order)
  dt[]
})

nyts <- rbindlist(yearly, use.names = TRUE, fill = TRUE)
setorder(nyts, nyts_survey_year, nyts_row_id)

if (anyDuplicated(nyts$nyts_case_id)) {
  stop("nyts_case_id is not unique in final pooled cross-section.")
}

year_summary <- nyts[
  ,
  .(
    n_rows = .N,
    n_columns_present = sum(vapply(.SD, function(x) any(!is.na(x)), logical(1L)))
  ),
  by = nyts_survey_year,
  .SDcols = setdiff(names(nyts), technical_order)
][order(nyts_survey_year)]

column_dictionary <- rbindlist(lapply(names(nyts), function(col) {
  x <- nyts[[col]]
  available_years <- nyts[!is.na(get(col)), sort(unique(nyts_survey_year))]

  data.table(
    column_name = col,
    column_category = classify_column(col),
    storage_class = class(x)[1],
    n_nonmissing = sum(!is.na(x)),
    pct_nonmissing = safe_pct(sum(!is.na(x)), length(x)),
    n_available_years = length(available_years),
    available_years = paste(available_years, collapse = " | "),
    n_unique_nonmissing = uniqueN(x, na.rm = TRUE)
  )
}))

availability_long <- rbindlist(lapply(setdiff(names(nyts), technical_order), function(col) {
  nyts[
    ,
    .(
      column_name = col,
      n_nonmissing = sum(!is.na(get(col))),
      pct_nonmissing = safe_pct(sum(!is.na(get(col))), .N)
    ),
    by = nyts_survey_year
  ]
}))
setorder(availability_long, column_name, nyts_survey_year)

output_rds <- file.path(final_dir, sprintf("nyts_%s_crosssection.rds", year_span))
output_csv_gz <- file.path(final_dir, sprintf("nyts_%s_crosssection.csv.gz", year_span))
output_csv <- file.path(final_dir, sprintf("nyts_%s_crosssection.csv", year_span))

saveRDS(nyts, output_rds, compress = "xz")
csv_written <- tryCatch(
  {
    fwrite(nyts, output_csv_gz)
    output_csv_gz
  },
  error = function(e) {
    message("Could not write gzip CSV with fwrite; writing uncompressed CSV instead.")
    message("fwrite error: ", conditionMessage(e))
    fwrite(nyts, output_csv)
    output_csv
  }
)

fwrite(year_summary, file.path(metadata_dir, "nyts_final_year_summary.csv"))
fwrite(column_dictionary, file.path(metadata_dir, "nyts_final_column_dictionary.csv"))
fwrite(availability_long, file.path(metadata_dir, "nyts_final_column_year_availability.csv"))

message("Wrote final RDS: ", output_rds)
message("Wrote final CSV: ", csv_written)
message("Rows: ", nrow(nyts))
message("Columns: ", ncol(nyts))
message("Years: ", paste(range(nyts$nyts_survey_year), collapse = "-"))
