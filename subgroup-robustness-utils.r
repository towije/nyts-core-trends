# Analysis-only demographic recovery for the limited subgroup robustness check.
subgroup_from_label <- function(label, dimension) {
  label <- tolower(trimws(as.character(label)))
  if (dimension == "sex") {
    return(ifelse(label %in% c("female", "male"), label, NA_character_))
  }
  if (dimension != "school_level") stop("Unknown subgroup dimension.")
  ifelse(label %in% c("6th", "7th", "8th"), "middle_school",
    ifelse(label %in% c("9th", "10th", "11th", "12th"), "high_school", NA_character_))
}

subgroup_code <- function(x) {
  if (inherits(x, "haven_labelled")) x <- unclass(x)
  x <- trimws(as.character(x))
  numeric_code <- !is.na(x) & grepl("^[0-9]+$", x)
  x[numeric_code] <- as.character(as.integer(x[numeric_code]))
  x
}

decode_subgroup <- function(x, value_map, dimension) {
  value_map <- unique(data.table(code = subgroup_code(value_map$raw_value), label = value_map$raw_value_label))
  if (anyDuplicated(value_map$code)) stop("Conflicting demographic value labels.")
  code <- subgroup_code(x)
  if (any(!is.na(code) & !code %in% value_map$code)) {
    stop("Unlabelled nonmissing demographic code: ", paste(unique(code[!is.na(code) & !code %in% value_map$code]), collapse = ", "))
  }
  subgroup_from_label(value_map$label[match(code, value_map$code)], dimension)
}

recover_wave_subgroups <- function(dt, value_labels, variable_metadata, harmonized_log) {
  year_i <- unique(dt$nyts_survey_year)
  stopifnot(length(year_i) == 1L, !anyDuplicated(dt$nyts_row_id))
  fields <- c(school_level = "respondent__grade_school_level", sex = "respondent__sex")
  groups <- list()
  sources <- list()
  mappings <- list()
  raw <- NULL
  for (dimension in names(fields)) {
    value <- as.character(dt[[fields[[dimension]]]])
    # Before 2015 both harmonized fields are absent; 2019 retains numeric codes.
    recover <- all(is.na(value)) || any(!is.na(value) & grepl("^[0-9]+$", value))
    if (recover) {
      path <- sprintf("data/raw/nyts_%s_raw.rds", year_i)
      if (!file.exists(path)) stop("Demographic recovery requires ", path)
      if (is.null(raw)) {
        raw <- as.data.table(readRDS(path))
        stopifnot(nrow(raw) == nrow(dt), all(raw$nyts_survey_year == year_i),
          setequal(dt$nyts_row_id, seq_len(nrow(raw))),
          all(basename(dt$nyts_source_file) == basename(path)),
          all(dt$nyts_case_id == paste(year_i, dt$nyts_row_id, sep = "_")))
        id_source <- harmonized_log[year == year_i & output_name == "design__student_id", raw_name]
        if (length(id_source) == 1L && id_source %in% names(raw)) {
          id_values <- raw[[id_source]][dt$nyts_row_id]
          if (inherits(id_values, "haven_labelled")) id_values <- unclass(id_values)
          a <- as.character(id_values)
          b <- as.character(dt$design__student_id)
          stopifnot(all(a[!is.na(a) & !is.na(b)] == b[!is.na(a) & !is.na(b)]))
        }
      }
      if (year_i == 2019L) {
        # Direct Q2/Q3 have recovered labels; QN2/QN3 in the harmonized file do not.
        source <- if (dimension == "sex") "Q2" else "Q3"
      } else {
        wanted <- if (dimension == "sex") c("sex", "gender") else "grade"
        source <- variable_metadata[year == year_i & tolower(trimws(label)) %in% wanted, raw_name]
      }
      if (length(source) != 1L || !source %in% names(raw)) stop("Ambiguous demographic source in ", year_i)
      map <- value_labels[year == year_i & raw_name == source, .(raw_value, raw_value_label)]
      if (!nrow(map)) stop("Missing demographic value labels for ", year_i, " ", source)
      groups[[dimension]] <- decode_subgroup(raw[[source]][dt$nyts_row_id], map, dimension)
      if (any(!is.na(value))) {
        decoded_existing <- decode_subgroup(value, map, dimension)
        recovered <- groups[[dimension]]
        same <- (is.na(decoded_existing) & is.na(recovered)) |
          (!is.na(decoded_existing) & !is.na(recovered) & decoded_existing == recovered)
        if (any(!same & !is.na(value))) stop("Recovered and existing demographic responses disagree.")
      }
      mappings[[dimension]] <- unique(data.table(nyts_survey_year = year_i, dimension = dimension,
        source_file = path, source_variable = source, raw_value = map$raw_value,
        source_label = map$raw_value_label, subgroup = subgroup_from_label(map$raw_value_label, dimension)))
      sources[[dimension]] <- paste0(path, ":", source, " (recovered using source value labels)")
    } else {
      valid <- if (dimension == "sex") c("male", "female") else c("6th", "7th", "8th", "9th", "10th", "11th", "12th", "ungraded_other")
      if (any(!is.na(value) & !value %in% valid)) stop("Unexpected harmonized demographic label.")
      groups[[dimension]] <- subgroup_from_label(value, dimension)
      sources[[dimension]] <- paste0("final harmonized file:", fields[[dimension]])
    }
  }
  list(groups = groups, sources = sources, mappings = rbindlist(mappings, fill = TRUE))
}
