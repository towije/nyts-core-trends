# ------------------------------------------------------------------------------
# title NYTS raw data extraction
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
raw_data_dir <- file.path(root_dir, "data", "raw")
dir.create(metadata_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(raw_data_dir, showWarnings = FALSE, recursive = TRUE)

`%||%` <- function(x, y) {
  if (is.null(x) || length(x) == 0L) y else x
}

normalise_format <- function(x) {
  x <- tolower(trimws(x %||% NA_character_))
  x <- sub("^\\$", "", x)
  x <- sub("\\.$", "", x)
  x
}

read_sas_nyts <- function(data_file, catalog_file = NULL, n_max = Inf) {
  year <- as.integer(basename(dirname(data_file)))
  encodings <- c(NA_character_, "latin1", "windows-1252")
  if (identical(year, 2023L)) {
    encodings <- c("latin1", "windows-1252", NA_character_)
  }

  catalog_options <- list(catalog_file)
  if (!is.null(catalog_file) && file.exists(catalog_file)) {
    catalog_options <- list(catalog_file, NULL)
  }

  errors <- character()
  for (catalog_option in catalog_options) {
    for (encoding in encodings) {
      args <- list(
        data_file = data_file,
        n_max = n_max
      )
      if (!is.null(catalog_option) && file.exists(catalog_option)) {
        args$catalog_file <- catalog_option
      }
      if (!is.na(encoding)) {
        args$encoding <- encoding
        args$catalog_encoding <- encoding
      }

      out <- tryCatch(
        do.call(read_sas, args),
        error = function(e) {
          errors <<- c(errors, paste0(
            "catalog=",
            ifelse(is.null(catalog_option), "none", basename(catalog_option)),
            ", encoding=",
            ifelse(is.na(encoding), "default", encoding),
            ": ",
            conditionMessage(e)
          ))
          NULL
        }
      )

      if (!is.null(out)) {
        attr(out, "nyts_encoding_used") <- ifelse(is.na(encoding), "default", encoding)
        attr(out, "nyts_catalog_file") <- catalog_option %||% NA_character_
        attr(out, "nyts_read_errors") <- paste(errors, collapse = " | ")
        return(out)
      }
    }
  }

  stop(paste(errors, collapse = " | "))
}

find_first_file <- function(dir, pattern) {
  files <- list.files(dir, pattern = pattern, full.names = TRUE, ignore.case = TRUE)
  files <- sort(files)
  files[1L] %||% NA_character_
}

extract_haven_value_labels <- function(x, year, data_file, catalog_file) {
  rbindlist(lapply(seq_along(x), function(i) {
    labels <- attr(x[[i]], "labels", exact = TRUE)
    if (is.null(labels) || length(labels) == 0L) {
      return(data.table())
    }

    data.table(
      year = year,
      data_file = data_file,
      catalog_file = catalog_file %||% NA_character_,
      raw_name = names(x)[i],
      name_lower = tolower(names(x)[i]),
      sas_format = attr(x[[i]], "format.sas", exact = TRUE) %||% NA_character_,
      format_norm = normalise_format(attr(x[[i]], "format.sas", exact = TRUE)),
      raw_value = as.character(unclass(labels)),
      raw_value_label = names(labels),
      label_source = "sas_catalog"
    )
  }), use.names = TRUE, fill = TRUE)
}

parse_sas_format_program <- function(path, year) {
  if (is.na(path) || !file.exists(path)) {
    return(data.table())
  }

  lines <- readLines(path, warn = FALSE, encoding = "latin1")
  lines <- gsub("/\\*.*?\\*/", "", lines)
  lines <- lines[!grepl("^\\s*\\*", lines)]

  out <- list()
  current_format <- NA_character_
  block_id <- 0L
  pending_value <- FALSE

  for (line in lines) {
    if (grepl("^\\s*;\\s*$", line)) {
      current_format <- NA_character_
      pending_value <- FALSE
      next
    }

    if (grepl("^\\s*;\\s*value\\s*$", line, ignore.case = TRUE) ||
        grepl("^\\s*value\\s*$", line, ignore.case = TRUE)) {
      current_format <- NA_character_
      pending_value <- TRUE
      next
    }

    if (pending_value) {
      pending <- regexec("^\\s*([^\\s;]+)", line)
      pending_match <- regmatches(line, pending)[[1L]]
      if (length(pending_match) > 1L) {
        current_format <- pending_match[2L]
        block_id <- block_id + 1L
        pending_value <- FALSE
        next
      }
    }

    start <- regexec("^\\s*value\\s+([^\\s;]+)", line, ignore.case = TRUE)
    start_match <- regmatches(line, start)[[1L]]
    if (length(start_match) > 1L) {
      current_format <- start_match[2L]
      block_id <- block_id + 1L
      pending_value <- FALSE
      next
    }

    if (is.na(current_format)) {
      next
    }

    assignment <- regexec(
      "^\\s*(['\"]?)(.*?)\\1\\s*=\\s*(['\"])(.*)\\3\\s*;?\\s*$",
      line
    )
    assignment_match <- regmatches(line, assignment)[[1L]]

    if (length(assignment_match) > 4L) {
      out[[length(out) + 1L]] <- data.table(
        year = year,
        sas_program = path,
        sas_format = current_format,
        format_norm = normalise_format(current_format),
        raw_value = assignment_match[3L],
        raw_value_label = assignment_match[5L],
        format_block = block_id,
        label_source = "sas_program"
      )
    }
  }

  rbindlist(out, use.names = TRUE, fill = TRUE)
}

year_dirs <- list.dirs(root_dir, recursive = FALSE, full.names = TRUE)
year_dirs <- year_dirs[grepl("^[0-9]{4}$", basename(year_dirs))]
year_dirs <- year_dirs[order(as.integer(basename(year_dirs)))]

file_index <- rbindlist(lapply(year_dirs, function(dir) {
  data.table(
    year = as.integer(basename(dir)),
    year_dir = dir,
    data_file = find_first_file(dir, "\\.sas7bdat$"),
    catalog_file = find_first_file(dir, "\\.sas7bcat$"),
    sas_program = find_first_file(dir, "\\.sas$")
  )
}), use.names = TRUE, fill = TRUE)

file_index[, raw_rds_file := file.path(raw_data_dir, sprintf("nyts_%s_raw.rds", year))]

message("Extracting NYTS raw data for years: ", paste(file_index$year, collapse = ", "))

value_labels_catalog <- rbindlist(lapply(seq_len(nrow(file_index)), function(i) {
  row <- file_index[i]
  message("Reading labelled header: ", row$year)
  header <- read_sas_nyts(row$data_file, row$catalog_file, n_max = 0)
  extract_haven_value_labels(header, row$year, row$data_file, row$catalog_file)
}), use.names = TRUE, fill = TRUE)

value_labels_program <- rbindlist(lapply(seq_len(nrow(file_index)), function(i) {
  row <- file_index[i]
  parse_sas_format_program(row$sas_program, row$year)
}), use.names = TRUE, fill = TRUE)

if (nrow(value_labels_program) > 0L) {
  variable_metadata <- fread(file.path(metadata_dir, "nyts_variable_metadata.csv"))
  format_lookup <- unique(variable_metadata[
    !is.na(sas_format) & sas_format != "",
    .(year, raw_name, name_lower, sas_format, format_norm = normalise_format(sas_format))
  ])

  value_labels_program <- merge(
    value_labels_program,
    format_lookup,
    by = c("year", "format_norm"),
    allow.cartesian = TRUE,
    all.x = TRUE
  )
  value_labels_program[
    ,
    `:=`(
      data_file = NA_character_,
      catalog_file = NA_character_,
      sas_format = fcoalesce(sas_format.y, sas_format.x)
    )
  ]
  value_labels_program[
    ,
    c("sas_format.x", "sas_format.y", "sas_program", "format_block") := NULL
  ]
}

value_labels <- rbindlist(
  list(value_labels_catalog, value_labels_program),
  use.names = TRUE,
  fill = TRUE
)

if (nrow(value_labels) == 0L) {
  value_labels <- data.table(
    year = integer(),
    data_file = character(),
    catalog_file = character(),
    raw_name = character(),
    name_lower = character(),
    sas_format = character(),
    format_norm = character(),
    raw_value = character(),
    raw_value_label = character(),
    label_source = character()
  )
}

setcolorder(
  value_labels,
  c(
    "year", "data_file", "catalog_file", "raw_name", "name_lower",
    "sas_format", "format_norm", "raw_value", "raw_value_label", "label_source"
  )
)
setorder(value_labels, year, raw_name, raw_value)
fwrite(value_labels, file.path(metadata_dir, "nyts_value_labels.csv"))

extraction_log <- rbindlist(lapply(seq_len(nrow(file_index)), function(i) {
  row <- file_index[i]
  message("Reading full data: ", row$year)
  raw <- read_sas_nyts(row$data_file, row$catalog_file)
  read_encoding <- attr(raw, "nyts_encoding_used", exact = TRUE)
  catalog_used <- attr(raw, "nyts_catalog_file", exact = TRUE)
  read_errors <- attr(raw, "nyts_read_errors", exact = TRUE)
  dt <- as.data.table(raw)
  dt[, nyts_survey_year := row$year]
  dt[, nyts_source_file := row$data_file]
  saveRDS(dt, row$raw_rds_file, compress = "xz")

  data.table(
    year = row$year,
    data_file = row$data_file,
    catalog_file = row$catalog_file,
    raw_rds_file = row$raw_rds_file,
    row_count = nrow(dt),
    variable_count = ncol(dt),
    read_encoding = read_encoding,
    catalog_used = catalog_used,
    read_errors = read_errors,
    labelled_variable_count = sum(vapply(
      dt,
      function(x) !is.null(attr(x, "labels", exact = TRUE)),
      logical(1)
    )),
    extraction_status = "ok"
  )
}), use.names = TRUE, fill = TRUE)

setorder(extraction_log, year)
fwrite(extraction_log, file.path(metadata_dir, "nyts_extraction_log.csv"))

message("Wrote: ", file.path(metadata_dir, "nyts_value_labels.csv"))
message("Wrote: ", file.path(metadata_dir, "nyts_extraction_log.csv"))
message("Wrote raw yearly RDS files to: ", raw_data_dir)
