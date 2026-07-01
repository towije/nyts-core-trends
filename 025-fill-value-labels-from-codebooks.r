# ------------------------------------------------------------------------------
# title NYTS value labels from codebooks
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
codebook_text_dir <- file.path(metadata_dir, "codebook_text")
dir.create(codebook_text_dir, showWarnings = FALSE, recursive = TRUE)

`%||%` <- function(x, y) {
  if (is.null(x) || length(x) == 0L) y else x
}

clean_text <- function(x) {
  x <- gsub("\f", "", x, fixed = TRUE)
  x <- gsub("[[:space:]]+", " ", x)
  trimws(x)
}

is_variable_header <- function(line, known_names_upper) {
  line <- clean_text(line)
  match <- regexec("^([A-Za-z][A-Za-z0-9_]*):\\s*(.*)$", line)
  parts <- regmatches(line, match)[[1L]]

  if (length(parts) < 2L) {
    return(FALSE)
  }

  toupper(parts[2L]) %in% known_names_upper
}

extract_variable_name <- function(line, known_name_map = NULL) {
  line <- clean_text(line)
  match <- regexec("^([A-Za-z][A-Za-z0-9_]*):\\s*(.*)$", line)
  parts <- regmatches(line, match)[[1L]]
  if (length(parts) < 2L) {
    return(NA_character_)
  }

  if (!is.null(known_name_map)) {
    mapped <- known_name_map[[toupper(parts[2L])]]
    if (!is.null(mapped) && length(mapped) == 1L) {
      return(mapped)
    }
  }

  parts[2L]
}

is_table_noise <- function(line) {
  line <- clean_text(line)

  line == "" ||
    grepl("^Page( of)? [0-9]+", line, ignore.case = TRUE) ||
    grepl("^Value\\s+Label", line, ignore.case = TRUE) ||
    grepl("^Unwtd\\s+Unwtd\\s+Wtd$", line, ignore.case = TRUE) ||
    grepl("^Freq\\s+Percent\\s+Percent$", line, ignore.case = TRUE) ||
    grepl("^Numeric,\\s*Length=", line, ignore.case = TRUE) ||
    grepl("^Character,\\s*Length=", line, ignore.case = TRUE) ||
    grepl("^Minimum\\.+", line, ignore.case = TRUE) ||
    grepl("^Maximum\\.+", line, ignore.case = TRUE) ||
    grepl("^Total Missing\\.+", line, ignore.case = TRUE) ||
    grepl("^Total Nonmissing\\.+", line, ignore.case = TRUE)
}

parse_value_table <- function(lines) {
  rows <- list()
  last_row <- 0L
  in_value_table <- FALSE

  for (line in lines) {
    line <- clean_text(line)

    if (grepl("^Value\\s+Label", line, ignore.case = TRUE)) {
      in_value_table <- TRUE
      next
    }

    if (!in_value_table || is_table_noise(line)) {
      next
    }

    # Some PDF lines lose the missing-value code and begin with the label.
    # Preserve these as missing-value rows rather than dropping them.
    missing_match <- regexec(
      "^(Missing|Not Answered|Skipped|SKIPPED|Not Displayed|Missing due to edit checks)\\s+([0-9,]+)\\s+([0-9.]+)\\s+([0-9.]+)$",
      line,
      ignore.case = TRUE
    )
    missing_parts <- regmatches(line, missing_match)[[1L]]

    if (length(missing_parts) == 5L) {
      rows[[length(rows) + 1L]] <- data.table(
        raw_value = NA_character_,
        raw_value_label = missing_parts[2L],
        unwtd_freq = as.integer(gsub(",", "", missing_parts[3L])),
        unwtd_percent = as.numeric(missing_parts[4L]),
        wtd_percent = as.numeric(missing_parts[5L])
      )
      last_row <- length(rows)
      next
    }

    # Most codebook rows have: value, label, unweighted frequency,
    # unweighted percent, weighted percent. Labels can wrap to later lines.
    match <- regexec(
      "^([A-Za-z0-9_.-]+)\\s+(.+?)\\s+([0-9,]+)\\s+([0-9.]+)\\s+([0-9.]+)$",
      line
    )
    parts <- regmatches(line, match)[[1L]]

    if (length(parts) == 6L) {
      rows[[length(rows) + 1L]] <- data.table(
        raw_value = parts[2L],
        raw_value_label = parts[3L],
        unwtd_freq = as.integer(gsub(",", "", parts[4L])),
        unwtd_percent = as.numeric(parts[5L]),
        wtd_percent = as.numeric(parts[6L])
      )
      last_row <- length(rows)
      next
    }

    if (last_row > 0L && !grepl("[0-9,]+\\s+[0-9.]+\\s+[0-9.]+$", line)) {
      rows[[last_row]][
        ,
        raw_value_label := clean_text(paste(raw_value_label, line))
      ]
    }
  }

  rbindlist(rows, use.names = TRUE, fill = TRUE)
}

parse_codebook_value_labels <- function(text_file, year, known_names) {
  lines <- readLines(text_file, warn = FALSE, encoding = "UTF-8")
  known_name_map <- known_names
  names(known_name_map) <- toupper(known_names)
  known_names_upper <- names(known_name_map)
  header_lines <- which(vapply(lines, is_variable_header, logical(1), known_names_upper))

  if (length(header_lines) == 0L) {
    return(data.table())
  }

  rbindlist(lapply(seq_along(header_lines), function(i) {
    start <- header_lines[i]
    end <- if (i < length(header_lines)) header_lines[i + 1L] - 1L else length(lines)
    raw_name <- extract_variable_name(lines[start], known_name_map)
    block <- lines[start:end]
    labels <- parse_value_table(block)

    if (nrow(labels) == 0L) {
      return(data.table())
    }

    labels[
      ,
      `:=`(
        year = year,
        raw_name = raw_name,
        name_lower = tolower(raw_name),
        label_source = "codebook_pdf"
      )
    ]
    labels
  }), use.names = TRUE, fill = TRUE)
}

metadata <- fread(file.path(metadata_dir, "nyts_variable_metadata.csv"))
existing_labels <- fread(file.path(metadata_dir, "nyts_value_labels.csv"))
existing_labels <- existing_labels[
  !(year %in% 2021:2025 & label_source == "codebook_pdf")
]

target_years <- 2021:2025
codebooks <- data.table(
  year = target_years,
  pdf_file = c(
    file.path(root_dir, "2021", "2021-NYTS-Codebook.pdf"),
    file.path(root_dir, "2022", "2022-NYTS-Codebook_508.pdf"),
    file.path(root_dir, "2023", "2023_NYTS Codebook_508.pdf"),
    file.path(root_dir, "2024", "2024_NYTS_Codebook_508_PUF.pdf"),
    file.path(root_dir, "2025", "2025 National Youth Tobacco Survey Codebook - Version 2-28-26.pdf")
  )
)
codebooks[
  ,
  text_file := file.path(codebook_text_dir, sprintf("nyts_%s_codebook.txt", year))
]

pdftotext <- Sys.which("pdftotext")
if (pdftotext == "") {
  stop("pdftotext is required to extract value labels from PDF codebooks.")
}

for (i in seq_len(nrow(codebooks))) {
  if (!file.exists(codebooks$text_file[i])) {
    message("Extracting text from PDF: ", codebooks$year[i])
    status <- system2(
      pdftotext,
      args = c("-layout", shQuote(codebooks$pdf_file[i]), shQuote(codebooks$text_file[i]))
    )
    if (!identical(status, 0L)) {
      stop("pdftotext failed for ", codebooks$pdf_file[i])
    }
  }
}

codebook_labels <- rbindlist(lapply(seq_len(nrow(codebooks)), function(i) {
  target_year <- codebooks$year[i]
  known_names <- metadata[year == target_year, raw_name]

  message("Parsing value labels from codebook: ", target_year)
  parse_codebook_value_labels(codebooks$text_file[i], target_year, known_names)
}), use.names = TRUE, fill = TRUE)

if (nrow(codebook_labels) > 0L) {
  codebook_labels <- unique(codebook_labels)
  codebook_labels <- merge(
    codebook_labels,
    metadata[
      ,
      .(year, raw_name, data_file = sas_file, sas_format)
    ],
    by = c("year", "raw_name"),
    all.x = TRUE
  )
  codebook_labels[
    ,
    `:=`(
      catalog_file = NA_character_,
      format_norm = NA_character_
    )
  ]
}

combined_labels <- rbindlist(
  list(existing_labels, codebook_labels),
  use.names = TRUE,
  fill = TRUE
)
combined_labels <- unique(
  combined_labels,
  by = c("year", "raw_name", "raw_value", "raw_value_label", "label_source")
)

setcolorder(
  combined_labels,
  c(
    "year", "data_file", "catalog_file", "raw_name", "name_lower",
    "sas_format", "format_norm", "raw_value", "raw_value_label", "label_source",
    "unwtd_freq", "unwtd_percent", "wtd_percent"
  )
)
setorder(combined_labels, year, raw_name, raw_value)

fwrite(combined_labels, file.path(metadata_dir, "nyts_value_labels.csv"))
fwrite(codebook_labels, file.path(metadata_dir, "nyts_value_labels_2021_2025_codebook.csv"))

coverage <- combined_labels[
  ,
  .(value_label_rows = .N, value_label_variables = uniqueN(raw_name)),
  by = year
][order(year)]

fwrite(coverage, file.path(metadata_dir, "nyts_value_label_coverage.csv"))

message("Wrote: ", file.path(metadata_dir, "nyts_value_labels.csv"))
message("Wrote: ", file.path(metadata_dir, "nyts_value_labels_2021_2025_codebook.csv"))
message("Wrote: ", file.path(metadata_dir, "nyts_value_label_coverage.csv"))
