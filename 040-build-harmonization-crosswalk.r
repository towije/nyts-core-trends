# ------------------------------------------------------------------------------
# title NYTS harmonization crosswalk template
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
harmonization_dir <- file.path(metadata_dir, "harmonization")
crosswalk_version <- "v0.1.0"
crosswalk_dir <- file.path(harmonization_dir, crosswalk_version)
dir.create(crosswalk_dir, showWarnings = FALSE, recursive = TRUE)

`%||%` <- function(x, y) {
  if (is.null(x) || length(x) == 0L) y else x
}

has_pat <- function(x, pattern) {
  grepl(pattern, x, ignore.case = TRUE, perl = TRUE)
}

slugify <- function(x) {
  x <- iconv(x, from = "", to = "ASCII//TRANSLIT", sub = "")
  x <- tolower(x)
  x <- gsub("[^a-z0-9]+", "_", x)
  x <- gsub("^_+|_+$", "", x)
  x
}

clean_label <- function(x) {
  x <- iconv(x, from = "", to = "UTF-8", sub = "")
  x <- gsub("[[:space:]]+", " ", x)
  trimws(x)
}

collapse_unique <- function(x) {
  x <- unique(x[!is.na(x) & x != ""])
  if (length(x) == 0L) NA_character_ else paste(x, collapse = " | ")
}

extract_first_integer <- function(x) {
  hit <- regmatches(x, regexpr("[0-9]+", x))
  out <- suppressWarnings(as.integer(hit))
  out[is.na(out)] <- NA_integer_
  out
}

classify_value <- function(raw_value, raw_value_label, concept_id, measure) {
  label <- clean_label(raw_value_label %||% "")
  label_l <- tolower(label)
  raw_value_l <- tolower(trimws(raw_value %||% ""))

  missing_map <- list(
    missing = "missing",
    not_answered = "not_answered",
    displayed_not_answered = "not_answered",
    skipped = "skipped",
    legitimate_skip = "skipped",
    not_displayed = "not_displayed",
    missing_due_to_edit_checks = "edit_missing"
  )

  if (
    label_l %in% names(missing_map) ||
      label_l %in% c("<missing>", "displayed, not answered", "legitimate skip") ||
      raw_value_l %in% c(".", ".d", ".n", ".s", ".z", "e", "n", "s", "z", "")
  ) {
    key <- slugify(label_l)
    harmonized_value <- missing_map[[key]] %||%
      fifelse(
        raw_value_l %in% c("n", ".n", ".d"), "not_answered",
        fifelse(
          raw_value_l %in% c("s", ".s"), "skipped",
          fifelse(raw_value_l %in% c("z", ".z"), "not_displayed",
            fifelse(raw_value_l == "e", "edit_missing", "missing")
          )
        )
      )

    return(data.table(
      harmonized_value = harmonized_value,
      harmonized_label = gsub("_", " ", harmonized_value),
      harmonized_value_type = "missing",
      analytic_missing = TRUE,
      harmonization_status = "auto",
      harmonization_rule = "standard_missing_code"
    ))
  }

  if (label_l %in% c("yes", "no")) {
    return(data.table(
      harmonized_value = label_l,
      harmonized_label = label,
      harmonized_value_type = "binary_yes_no",
      analytic_missing = FALSE,
      harmonization_status = "auto",
      harmonization_rule = "yes_no_label"
    ))
  }

  if (label_l %in% c("male", "female")) {
    return(data.table(
      harmonized_value = label_l,
      harmonized_label = label,
      harmonized_value_type = "sex",
      analytic_missing = FALSE,
      harmonization_status = "auto",
      harmonization_rule = "sex_label"
    ))
  }

  if (has_pat(concept_id %||% "", "respondent__age|age_first_use") && has_pat(label_l, "[0-9]+\\s*(years?|yrs?) old")) {
    age <- extract_first_integer(label_l)
    return(data.table(
      harmonized_value = ifelse(has_pat(label_l, "older|or more"), paste0(age, "_plus"), as.character(age)),
      harmonized_label = label,
      harmonized_value_type = "age_years",
      analytic_missing = FALSE,
      harmonization_status = "auto",
      harmonization_rule = "age_years_label"
    ))
  }

  if (has_pat(concept_id %||% "", "grade|school_level") || has_pat(label_l, "^(6th|7th|8th|9th|10th|11th|12th)$|ungraded")) {
    return(data.table(
      harmonized_value = fifelse(has_pat(label_l, "ungraded|other grade"), "ungraded_other", slugify(label_l)),
      harmonized_label = label,
      harmonized_value_type = "grade",
      analytic_missing = FALSE,
      harmonization_status = "auto",
      harmonization_rule = "grade_label"
    ))
  }

  if (measure %in% c("past_30_day_frequency", "lifetime_frequency", "quantity_per_use_day") &&
      has_pat(label_l, "^[0-9]+$|^[0-9]+\\s*(days?|times?|cigarettes?)?$|^[0-9]+\\s+to\\s+[0-9]+|over\\s+[0-9]+|[0-9]+\\s+or\\s+more")) {
    return(data.table(
      harmonized_value = slugify(label),
      harmonized_label = label,
      harmonized_value_type = "ordered_frequency",
      analytic_missing = FALSE,
      harmonization_status = "auto",
      harmonization_rule = "frequency_label"
    ))
  }

  data.table(
    harmonized_value = slugify(label),
    harmonized_label = label,
    harmonized_value_type = "category",
    analytic_missing = FALSE,
    harmonization_status = "needs_review",
    harmonization_rule = "unreviewed_category"
  )
}

candidates <- fread(file.path(metadata_dir, "nyts_candidate_variables.csv"))
value_labels <- fread(file.path(metadata_dir, "nyts_value_labels.csv"))

versions <- data.table(
  crosswalk_version = crosswalk_version,
  created_date = as.character(Sys.Date()),
  status = "draft",
  description = "Initial generated NYTS harmonization crosswalk template. Auto harmonization is limited to standard missing codes, yes/no, sex, age, grade, and simple frequency labels."
)
fwrite(versions, file.path(harmonization_dir, "versions.csv"))

concept_dictionary <- candidates[
  !is.na(concept_id) & concept_id != "",
  .(
    crosswalk_version = crosswalk_version,
    domain = collapse_unique(domain),
    product_primary = collapse_unique(product_primary),
    product_all = collapse_unique(product_all),
    measure = collapse_unique(measure),
    time_frame = collapse_unique(time_frame),
    first_year = min(year),
    last_year = max(year),
    n_years = uniqueN(year),
    years = paste(sort(unique(year)), collapse = ","),
    n_variables = .N,
    candidate_priorities = collapse_unique(candidate_priority),
    example_labels = paste(head(unique(label), 6L), collapse = " || "),
    concept_status = fifelse(
      any(candidate_priority == "core_product_candidate"), "candidate_core_product",
      fifelse(any(candidate_priority == "core_keep"), "candidate_core_metadata", "candidate_review")
    ),
    concept_note = NA_character_
  ),
  by = concept_id
]
setorder(concept_dictionary, domain, product_primary, measure, first_year, concept_id)

variable_crosswalk <- candidates[
  ,
  .(
    crosswalk_version = crosswalk_version,
    year,
    raw_name,
    name_lower,
    variable_order,
    concept_id,
    domain,
    product_primary,
    product_all,
    measure,
    time_frame,
    source_label = label,
    has_value_labels,
    n_value_labels,
    value_label_source,
    candidate_priority,
    is_recode,
    include_in_harmonized = candidate_priority %in% c("core_keep", "core_product_candidate"),
    variable_status = fifelse(
      candidate_priority %in% c("core_keep", "core_product_candidate"), "candidate",
      fifelse(candidate_priority %in% c("module_candidate", "context_candidate"), "candidate_optional", "needs_review")
    ),
    review_note,
    harmonized_variable = fifelse(!is.na(concept_id) & concept_id != "", concept_id, paste0("review__", year, "__", name_lower))
  )
]
setorder(variable_crosswalk, year, candidate_priority, domain, product_primary, measure, variable_order)

value_source <- merge(
  value_labels,
  variable_crosswalk[
    ,
    .(
      crosswalk_version, year, raw_name, concept_id, domain, product_primary,
      measure, time_frame, source_label, include_in_harmonized,
      variable_status
    )
  ],
  by = c("year", "raw_name"),
  all.x = FALSE,
  allow.cartesian = TRUE
)

value_crosswalk <- rbindlist(lapply(seq_len(nrow(value_source)), function(i) {
  row <- value_source[i]
  auto <- classify_value(
    row$raw_value,
    row$raw_value_label,
    row$concept_id,
    row$measure
  )

  data.table(
    crosswalk_version = crosswalk_version,
    year = row$year,
    raw_name = row$raw_name,
    concept_id = row$concept_id,
    domain = row$domain,
    product_primary = row$product_primary,
    measure = row$measure,
    time_frame = row$time_frame,
    raw_value = row$raw_value,
    raw_value_label = row$raw_value_label,
    source_label = row$source_label,
    harmonized_value = auto$harmonized_value,
    harmonized_label = auto$harmonized_label,
    harmonized_value_type = auto$harmonized_value_type,
    analytic_missing = auto$analytic_missing,
    harmonization_status = auto$harmonization_status,
    harmonization_rule = auto$harmonization_rule,
    include_in_harmonized = row$include_in_harmonized,
    variable_status = row$variable_status,
    review_note = fifelse(
      auto$harmonization_status == "needs_review",
      "Review raw category before using in harmonized analysis.",
      NA_character_
    )
  )
}), use.names = TRUE, fill = TRUE)
value_crosswalk <- value_crosswalk[
  ,
  {
    harmonized_values <- unique(harmonized_value[!is.na(harmonized_value)])
    harmonized_types <- unique(harmonized_value_type[!is.na(harmonized_value_type)])
    statuses <- unique(harmonization_status[!is.na(harmonization_status)])
    rules <- unique(harmonization_rule[!is.na(harmonization_rule)])
    all_missing <- length(harmonized_types) > 0L && all(harmonized_types == "missing")
    has_conflict <- !all_missing && (length(harmonized_values) > 1L || length(harmonized_types) > 1L)

    .(
      crosswalk_version = crosswalk_version[1L],
      year = year[1L],
      raw_name = raw_name[1L],
      domain = domain[1L],
      product_primary = product_primary[1L],
      measure = measure[1L],
      time_frame = time_frame[1L],
      raw_value_label = collapse_unique(raw_value_label),
      source_label = source_label[1L],
      harmonized_value = if (all_missing) "missing" else if (has_conflict) NA_character_ else harmonized_value[1L],
      harmonized_label = if (all_missing) "missing" else if (has_conflict) NA_character_ else harmonized_label[1L],
      harmonized_value_type = if (all_missing) "missing" else if (has_conflict) "conflict" else harmonized_value_type[1L],
      analytic_missing = if (all_missing) TRUE else if (has_conflict) NA else analytic_missing[1L],
      harmonization_status = if (all_missing) "auto" else if (has_conflict || "needs_review" %in% statuses) "needs_review" else harmonization_status[1L],
      harmonization_rule = if (all_missing && length(rules) > 1L) "duplicate_missing_codes_collapsed" else if (has_conflict) "conflicting_duplicate_raw_value" else paste(rules, collapse = " | "),
      include_in_harmonized = include_in_harmonized[1L],
      variable_status = variable_status[1L],
      review_note = if (has_conflict) {
        "Same raw value has conflicting labels or harmonized values; inspect before use."
      } else {
        collapse_unique(review_note)
      }
    )
  },
  by = .(year, raw_name, concept_id, raw_value)
]
setorder(value_crosswalk, year, raw_name, raw_value)

availability <- variable_crosswalk[
  !is.na(concept_id) & concept_id != "",
  .(
    raw_variables = paste(raw_name, collapse = " | "),
    include_any = any(include_in_harmonized),
    variable_status = collapse_unique(variable_status)
  ),
  by = .(concept_id, year)
]
concept_year_availability <- dcast(
  availability,
  concept_id ~ year,
  value.var = "raw_variables"
)

quality_checks <- rbindlist(list(
  data.table(
    check_name = "concepts",
    check_value = nrow(concept_dictionary),
    note = "Number of generated concept rows."
  ),
  data.table(
    check_name = "variable_crosswalk_rows",
    check_value = nrow(variable_crosswalk),
    note = "Number of candidate variable rows mapped to harmonization metadata."
  ),
  data.table(
    check_name = "value_crosswalk_rows",
    check_value = nrow(value_crosswalk),
    note = "Number of raw value labels mapped to proposed harmonized values."
  ),
  data.table(
    check_name = "value_crosswalk_needs_review",
    check_value = value_crosswalk[harmonization_status == "needs_review", .N],
    note = "Rows requiring manual category review."
  ),
  data.table(
    check_name = "included_value_crosswalk_needs_review",
    check_value = value_crosswalk[include_in_harmonized == TRUE & harmonization_status == "needs_review", .N],
    note = "Rows requiring review among variables currently marked for core harmonization."
  )
), use.names = TRUE)

readme <- c(
  "# NYTS harmonization crosswalk",
  "",
  paste0("Version: ", crosswalk_version),
  "",
  "Generated files:",
  "- concepts.csv: concept-level dictionary.",
  "- variable_crosswalk.csv: raw year-variable to concept mapping.",
  "- value_crosswalk.csv: raw value labels to proposed harmonized codes.",
  "- concept_year_availability.csv: wide availability matrix by concept and year.",
  "- quality_checks.csv: counts useful for audit.",
  "",
  "Important: this is a draft generated template. Rows with harmonization_status == needs_review must be inspected before final analysis.",
  "Structural non-availability is represented by absence of a variable for a concept-year in variable_crosswalk, not by a No/0 response."
)

fwrite(concept_dictionary, file.path(crosswalk_dir, "concepts.csv"))
fwrite(variable_crosswalk, file.path(crosswalk_dir, "variable_crosswalk.csv"))
fwrite(value_crosswalk, file.path(crosswalk_dir, "value_crosswalk.csv"))
fwrite(concept_year_availability, file.path(crosswalk_dir, "concept_year_availability.csv"))
fwrite(quality_checks, file.path(crosswalk_dir, "quality_checks.csv"))
writeLines(readme, file.path(crosswalk_dir, "README.md"))

message("Wrote harmonization crosswalk version: ", crosswalk_version)
message("Directory: ", crosswalk_dir)
