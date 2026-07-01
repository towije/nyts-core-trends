# ------------------------------------------------------------------------------
# title NYTS structure
# Created by: Tomasz Jerzyński
# Date: 2026-06-01
# ------------------------------------------------------------------------------
rm(list = ls())
library(data.table)
library(haven)
# ------------------------------------------------------------------------------
# sessionInfo()
# ------------------------------------------------------------------------------
# eoh
# ------------------------------------------------------------------------------

root_dir <- getwd()
metadata_dir <- file.path(root_dir, "metadata")
dir.create(metadata_dir, showWarnings = FALSE, recursive = TRUE)

year_dirs <- list.dirs(root_dir, recursive = FALSE, full.names = TRUE)
year_dirs <- year_dirs[grepl("^[0-9]{4}$", basename(year_dirs))]

years <- sort(as.integer(basename(year_dirs)))
expected_years <- seq(min(years), max(years))
missing_years <- setdiff(expected_years, years)

classify_pdf <- function(path) {
  x <- tolower(basename(path))
  fifelse(
    grepl("codebook|code book", x), "codebook",
    fifelse(
      grepl("question", x), "questionnaire",
      fifelse(grepl("method", x), "methodology", "other")
    )
  )
}

read_sas_header <- function(path) {
  encodings <- c(NA_character_, "latin1", "windows-1252")
  if (basename(dirname(path)) == "2023") {
    encodings <- c("latin1", "windows-1252", NA_character_)
  }
  errors <- character()

  for (encoding in encodings) {
    out <- tryCatch(
      {
        if (is.na(encoding)) {
          read_sas(path, n_max = 0)
        } else {
          read_sas(path, n_max = 0, encoding = encoding)
        }
      },
      error = function(e) {
        errors <<- c(errors, paste0(
          ifelse(is.na(encoding), "default", encoding),
          ": ",
          conditionMessage(e)
        ))
        NULL
      }
    )

    if (!is.null(out)) {
      attr(out, "nyts_encoding_used") <- ifelse(is.na(encoding), "default", encoding)
      return(out)
    }
  }

  structure(
    list(errors = paste(errors, collapse = " | ")),
    class = "nyts_read_error"
  )
}

extract_variable_metadata <- function(x, year, sas_file) {
  if (inherits(x, "nyts_read_error")) {
    return(data.table(
      year = year,
      sas_file = sas_file,
      variable_order = NA_integer_,
      raw_name = NA_character_,
      name_lower = NA_character_,
      r_class = NA_character_,
      storage_mode = NA_character_,
      label = NA_character_,
      sas_format = NA_character_,
      value_label_count = NA_integer_,
      read_status = "error",
      read_encoding = NA_character_,
      read_error = x$errors
    ))
  }

  rbindlist(lapply(seq_along(x), function(i) {
    variable <- x[[i]]
    value_labels <- attr(variable, "labels", exact = TRUE)

    data.table(
      year = year,
      sas_file = sas_file,
      variable_order = i,
      raw_name = names(x)[i],
      name_lower = tolower(names(x)[i]),
      r_class = paste(class(variable), collapse = "|"),
      storage_mode = storage.mode(variable),
      label = attr(variable, "label", exact = TRUE) %||% NA_character_,
      sas_format = attr(variable, "format.sas", exact = TRUE) %||% NA_character_,
      value_label_count = length(value_labels),
      read_status = "ok",
      read_encoding = attr(x, "nyts_encoding_used", exact = TRUE),
      read_error = NA_character_
    )
  }), use.names = TRUE, fill = TRUE)
}

extract_value_labels <- function(x, year, sas_file) {
  if (inherits(x, "nyts_read_error")) {
    return(data.table())
  }

  rbindlist(lapply(seq_along(x), function(i) {
    value_labels <- attr(x[[i]], "labels", exact = TRUE)

    if (is.null(value_labels) || length(value_labels) == 0L) {
      return(data.table())
    }

    data.table(
      year = year,
      sas_file = sas_file,
      raw_name = names(x)[i],
      name_lower = tolower(names(x)[i]),
      raw_value = unname(value_labels),
      raw_value_label = names(value_labels)
    )
  }), use.names = TRUE, fill = TRUE)
}

`%||%` <- function(x, y) {
  if (is.null(x) || length(x) == 0L) y else x
}

message("Inventorising NYTS files for years: ", paste(years, collapse = ", "))
if (length(missing_years) > 0L) {
  message("Missing year directories in ", min(expected_years), ":", max(expected_years), ": ", paste(missing_years, collapse = ", "))
}

file_manifest <- rbindlist(lapply(year_dirs, function(dir) {
  year <- as.integer(basename(dir))
  sas_files <- list.files(dir, pattern = "\\.sas7bdat$", full.names = TRUE, ignore.case = TRUE)
  pdf_files <- list.files(dir, pattern = "\\.pdf$", full.names = TRUE, ignore.case = TRUE)
  sas_files <- sort(sas_files)
  pdf_files <- sort(pdf_files)

  pdf_manifest <- data.table(
    year = year,
    pdf_file = pdf_files,
    pdf_role = classify_pdf(pdf_files)
  )

  data.table(
    year = year,
    year_dir = dir,
    sas_file_count = length(sas_files),
    sas_file = paste(sas_files, collapse = " | "),
    pdf_file_count = length(pdf_files),
    codebook_pdf = paste(pdf_manifest[pdf_role == "codebook", pdf_file], collapse = " | "),
    questionnaire_pdf = paste(pdf_manifest[pdf_role == "questionnaire", pdf_file], collapse = " | "),
    methodology_pdf = paste(pdf_manifest[pdf_role == "methodology", pdf_file], collapse = " | "),
    other_pdf = paste(pdf_manifest[pdf_role == "other", pdf_file], collapse = " | ")
  )
}), use.names = TRUE, fill = TRUE)

sas_files_long <- rbindlist(lapply(year_dirs, function(dir) {
  year <- as.integer(basename(dir))
  sas_files <- list.files(dir, pattern = "\\.sas7bdat$", full.names = TRUE, ignore.case = TRUE)

  data.table(
    year = year,
    sas_file = sort(sas_files)
  )
}), use.names = TRUE, fill = TRUE)

sas_headers <- lapply(sas_files_long$sas_file, read_sas_header)

variable_metadata <- rbindlist(lapply(seq_along(sas_headers), function(i) {
  extract_variable_metadata(
    sas_headers[[i]],
    sas_files_long$year[i],
    sas_files_long$sas_file[i]
  )
}), use.names = TRUE, fill = TRUE)

sas_inventory <- variable_metadata[
  ,
  .(
    variable_count = sum(!is.na(raw_name)),
    read_status = read_status[1L],
    read_encoding = read_encoding[1L],
    read_error = read_error[1L]
  ),
  by = .(year, sas_file)
]
sas_inventory_year <- sas_inventory[
  ,
  .(
    variable_count = sum(variable_count, na.rm = TRUE),
    read_status = paste(unique(read_status), collapse = " | "),
    read_encoding = paste(unique(read_encoding), collapse = " | "),
    read_error = paste(unique(na.omit(read_error)), collapse = " | ")
  ),
  by = year
]

value_labels <- rbindlist(lapply(seq_along(sas_headers), function(i) {
  extract_value_labels(
    sas_headers[[i]],
    sas_files_long$year[i],
    sas_files_long$sas_file[i]
  )
}), use.names = TRUE, fill = TRUE)
if (ncol(value_labels) == 0L) {
  value_labels <- data.table(
    year = integer(),
    sas_file = character(),
    raw_name = character(),
    name_lower = character(),
    raw_value = character(),
    raw_value_label = character()
  )
}

design_variables <- c(
  "year", "psu", "stratum", "stratum2", "wt", "wtd", "wtp",
  "schoolid", "studntid", "studentloginid", "newid", "location"
)

design_availability <- variable_metadata[
  read_status == "ok" & name_lower %in% design_variables,
  .(available_raw_names = paste(raw_name, collapse = " | ")),
  by = .(year, name_lower)
]
design_availability[name_lower == "year", name_lower := "sas_year"]
design_availability <- dcast(
  design_availability,
  year ~ name_lower,
  value.var = "available_raw_names"
)
design_columns <- setdiff(names(design_availability), "year")
setnames(design_availability, design_columns, paste0("design_", design_columns))

file_manifest <- merge(file_manifest, sas_inventory_year, by = "year", all.x = TRUE)
file_manifest <- merge(file_manifest, design_availability, by = "year", all.x = TRUE)
setorder(file_manifest, year)
setorder(variable_metadata, year, sas_file, variable_order)
setorder(value_labels, year, sas_file, raw_name, raw_value)

fwrite(file_manifest, file.path(metadata_dir, "nyts_file_manifest.csv"))
fwrite(variable_metadata, file.path(metadata_dir, "nyts_variable_metadata.csv"))
fwrite(value_labels, file.path(metadata_dir, "nyts_value_labels.csv"))

message("Wrote: ", file.path(metadata_dir, "nyts_file_manifest.csv"))
message("Wrote: ", file.path(metadata_dir, "nyts_variable_metadata.csv"))
message("Wrote: ", file.path(metadata_dir, "nyts_value_labels.csv"))
