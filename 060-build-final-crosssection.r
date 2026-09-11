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
output_dir <- file.path(root_dir, "figures")
dir.create(final_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

crosswalk_version <- "v0.1.0"

extract_year <- function(path) {
  as.integer(sub(".*nyts_([0-9]{4})_harmonized\\.rds$", "\\1", basename(path)))
}

classify_column <- function(x) {
  fcase(
    grepl("^nyts_", x), "technical",
    grepl("^design__", x), "design",
    grepl("^respondent__", x), "respondent",
    grepl("^academic__", x), "academic_synthetic",
    grepl("^synthetic__", x), "synthetic_index",
    default = "harmonized_concept"
  )
}

safe_pct <- function(num, den) {
  ifelse(den == 0, NA_real_, 100 * num / den)
}

current_values <- c(
  as.character(1:30),
  "1_or_2_days",
  "3_5_days",
  "3_to_5_days",
  "3_to_9_days",
  "6_9_days",
  "6_to_9_days",
  "10_19_days",
  "10_to_19_days",
  "20_29_days",
  "20_to_29_days",
  "all_30_days"
)

valid_frequency_values <- c("0", "0_days", current_values)

product_current_cols <- c(
  cigarette = "cigarette__past_30_day_frequency__past_30_day",
  cigar = "cigar__past_30_day_frequency__past_30_day",
  e_cigarette = "e_cigarette__past_30_day_frequency__past_30_day",
  smokeless = "smokeless__past_30_day_frequency__past_30_day",
  snus = "snus__past_30_day_frequency__past_30_day",
  dissolvable = "dissolvable__past_30_day_frequency__past_30_day",
  nicotine_pouch = "nicotine_pouch__past_30_day_frequency__past_30_day",
  oral_nicotine = "oral_nicotine__past_30_day_frequency__past_30_day",
  heated_tobacco = "heated_tobacco__past_30_day_frequency__past_30_day",
  hookah = "hookah__past_30_day_frequency__past_30_day",
  pipe = "pipe__past_30_day_frequency__past_30_day",
  bidis = "bidis__past_30_day_frequency__past_30_day"
)

product_binary_current_cols <- c(
  pipe = "pipe__current_use__past_30_day"
)

current_flag <- function(x) {
  unknown <- !is.na(x) & !(x %in% valid_frequency_values)
  if (any(unknown)) {
    stop(
      "Unexpected nonmissing past-30-day frequency value(s): ",
      paste(sort(unique(x[unknown])), collapse = ", ")
    )
  }

  as.integer(x %in% current_values)
}

binary_current_flag <- function(x) {
  valid <- c("yes", "no", "missing", "not_answered", "skipped", "not_displayed", "edit_missing")
  unknown <- !is.na(x) & !(x %in% valid)
  if (any(unknown)) {
    stop(
      "Unexpected nonmissing binary current-use value(s): ",
      paste(sort(unique(x[unknown])), collapse = ", ")
    )
  }

  as.integer(x == "yes")
}

frequency_days <- function(x) {
  out <- rep(0, length(x))

  unknown <- !is.na(x) & !(x %in% valid_frequency_values)
  if (any(unknown)) {
    stop(
      "Unexpected nonmissing past-30-day frequency value(s): ",
      paste(sort(unique(x[unknown])), collapse = ", ")
    )
  }

  exact_day <- x %in% as.character(0:30)
  out[exact_day] <- as.numeric(x[exact_day])

  out[x == "0_days"] <- 0
  out[x == "1_or_2_days"] <- 1.5
  out[x %in% c("3_5_days", "3_to_5_days")] <- 4
  out[x == "3_to_9_days"] <- 6
  out[x %in% c("6_9_days", "6_to_9_days")] <- 7.5
  out[x %in% c("10_19_days", "10_to_19_days")] <- 14.5
  out[x %in% c("20_29_days", "20_to_29_days")] <- 24.5
  out[x == "all_30_days"] <- 30

  out
}

yes_no <- function(x) {
  fifelse(x == 1L, "yes", "no")
}

build_any_current <- function(dt, component_cols, concept_years) {
  out <- rep(NA_character_, nrow(dt))

  for (year_i in sort(unique(dt$nyts_survey_year))) {
    available_cols <- component_cols[vapply(
      names(component_cols),
      function(nm) !is.null(concept_years[[nm]]) && year_i %in% concept_years[[nm]],
      logical(1L)
    )]

    if (length(available_cols) == 0L) {
      next
    }

    rows <- dt$nyts_survey_year == year_i
    current_mat <- dt[
      rows,
      lapply(.SD, current_flag),
      .SDcols = unname(available_cols)
    ]
    out[rows] <- yes_no(as.integer(rowSums(current_mat) > 0L))
  }

  out
}

build_any_current_from_flags <- function(dt, component_cols) {
  out <- rep(NA_character_, nrow(dt))

  for (year_i in sort(unique(dt$nyts_survey_year))) {
    rows <- dt$nyts_survey_year == year_i
    available_cols <- component_cols[vapply(
      component_cols,
      function(col) col %in% names(dt) && any(!is.na(dt[[col]][rows])),
      logical(1L)
    )]

    if (length(available_cols) == 0L) {
      next
    }

    current_mat <- dt[
      rows,
      lapply(.SD, function(x) as.integer(x == "yes")),
      .SDcols = available_cols
    ]
    out[rows] <- yes_no(as.integer(rowSums(current_mat) > 0L))
  }

  out
}

build_category_current_from_flags <- function(dt, component_cols) {
  cols <- component_cols[component_cols %in% names(dt)]
  if (length(cols) == 0L) {
    return(rep(NA_character_, nrow(dt)))
  }

  build_any_current_from_flags(dt, cols)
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

missing_product_cols <- setdiff(product_current_cols, names(nyts))
if (length(missing_product_cols) > 0L) {
  stop("Missing expected product current-use columns: ", paste(missing_product_cols, collapse = ", "))
}

harmonized_log_file <- file.path(metadata_dir, "nyts_harmonized_yearly_log.csv")
if (!file.exists(harmonized_log_file)) {
  stop("Missing harmonized yearly log: ", harmonized_log_file)
}

harmonized_log <- fread(harmonized_log_file)
concept_years_dt <- harmonized_log[
  concept_id %in% product_current_cols,
  .(available_years = list(sort(unique(year)))),
  by = concept_id
]
concept_years <- setNames(
  concept_years_dt$available_years,
  names(product_current_cols)[match(concept_years_dt$concept_id, product_current_cols)]
)

binary_current_cols_present <- product_binary_current_cols[
  product_binary_current_cols %in% names(nyts)
]
binary_concept_years_dt <- harmonized_log[
  concept_id %in% binary_current_cols_present,
  .(available_years = list(sort(unique(year)))),
  by = concept_id
]
binary_concept_years <- setNames(
  binary_concept_years_dt$available_years,
  names(binary_current_cols_present)[match(binary_concept_years_dt$concept_id, binary_current_cols_present)]
)

for (product_i in names(product_current_cols)) {
  source_col <- product_current_cols[[product_i]]
  output_col <- paste0("synthetic__", product_i, "_use_frequency_days__past_30_day")
  out <- rep(NA_real_, nrow(nyts))

  for (year_i in concept_years[[product_i]]) {
    rows <- nyts$nyts_survey_year == year_i
    out[rows] <- frequency_days(nyts[[source_col]][rows])
  }

  nyts[, (output_col) := out]
}

all_product_names <- union(names(product_current_cols), names(binary_current_cols_present))
for (product_i in all_product_names) {
  output_col <- paste0("synthetic__", product_i, "_current_use__past_30_day")
  out <- rep(NA_character_, nrow(nyts))

  for (year_i in sort(unique(nyts$nyts_survey_year))) {
    rows <- nyts$nyts_survey_year == year_i
    flag <- rep(NA_integer_, sum(rows))

    if (!is.null(concept_years[[product_i]]) && year_i %in% concept_years[[product_i]]) {
      source_col <- product_current_cols[[product_i]]
      flag <- current_flag(nyts[[source_col]][rows])
    } else if (!is.null(binary_concept_years[[product_i]]) && year_i %in% binary_concept_years[[product_i]]) {
      source_col <- binary_current_cols_present[[product_i]]
      flag <- binary_current_flag(nyts[[source_col]][rows])
    }

    if (!all(is.na(flag))) {
      out[rows] <- yes_no(flag)
    }
  }

  nyts[, (output_col) := out]
}

oral_product_cols <- product_current_cols[
  c("smokeless", "snus", "dissolvable", "nicotine_pouch", "oral_nicotine")
]
tobacco_product_cols <- product_current_cols[
  c("cigarette", "cigar", "smokeless", "snus", "dissolvable", "heated_tobacco", "hookah", "pipe", "bidis")
]
non_tobacco_nicotine_cols <- product_current_cols[
  c("e_cigarette", "nicotine_pouch", "oral_nicotine")
]
product_current_flag_cols <- setNames(
  paste0("synthetic__", all_product_names, "_current_use__past_30_day"),
  all_product_names
)

scientific_product_taxonomy <- data.table(
  product_id = c(
    "cigarette",
    "cigar",
    "smokeless",
    "snus",
    "dissolvable",
    "heated_tobacco",
    "hookah",
    "pipe",
    "bidis",
    "nicotine_pouch",
    "e_cigarette",
    "oral_nicotine"
  ),
  product_label = c(
    "Cigarettes",
    "Cigars",
    "Smokeless tobacco",
    "Snus",
    "Dissolvable tobacco products",
    "Heated tobacco products",
    "Hookah or waterpipe tobacco",
    "Pipe tobacco",
    "Bidis",
    "Nicotine pouches",
    "E-cigarettes",
    "Other oral nicotine products"
  ),
  tobacco_content = c(
    rep("tobacco_containing", 9L),
    "non_tobacco",
    "non_tobacco",
    "indeterminate_or_mixed"
  ),
  nicotine_content = c(
    rep("tobacco_nicotine_expected", 9L),
    "questionnaire_confirmed_nicotine",
    "not_confirmed_by_product_current_use_item",
    "questionnaire_nicotine_wording_but_content_heterogeneous"
  ),
  delivery_route = c(
    "inhaled",
    "inhaled",
    "oral",
    "oral",
    "oral",
    "inhaled_aerosol",
    "inhaled",
    "inhaled",
    "inhaled",
    "oral",
    "inhaled_aerosol",
    "oral"
  ),
  combustion_status = c(
    "combusted",
    "combusted",
    "noncombusted",
    "noncombusted",
    "noncombusted",
    "heated_noncombusted",
    "combusted",
    "combusted",
    "combusted",
    "noncombusted",
    "electronic_aerosol_noncombusted",
    "noncombusted_content_indeterminate"
  ),
  scientific_product_family = c(
    "combusted_tobacco",
    "combusted_tobacco",
    "oral_tobacco",
    "oral_tobacco",
    "oral_tobacco",
    "heated_tobacco",
    "combusted_tobacco",
    "combusted_tobacco",
    "combusted_tobacco",
    "non_tobacco_oral_nicotine",
    "non_tobacco_electronic_aerosol",
    "oral_nicotine_indeterminate"
  ),
  fda_cdc_surveillance_category = c(
    "cigarette",
    "cigar",
    "smokeless_tobacco",
    "smokeless_tobacco",
    "other_oral_nicotine",
    "heated_tobacco",
    "hookah",
    "pipe",
    "bidis",
    "nicotine_pouch",
    "e_cigarette",
    "other_oral_nicotine"
  ),
  scientific_note = c(
    "Tobacco-containing combusted inhaled product.",
    "Tobacco-containing combusted inhaled product.",
    "Tobacco-containing noncombusted oral product.",
    "Tobacco-containing noncombusted oral product, retained separately but grouped with smokeless tobacco in FDA/CDC surveillance counts.",
    "Tobacco-containing noncombusted oral product; grouped with other oral nicotine products only for FDA/CDC surveillance replication.",
    "Tobacco-containing heated aerosol product; not classified as combusted in the scientific taxonomy.",
    "Tobacco-containing combusted inhaled product as worded in NYTS.",
    "Tobacco-containing combusted inhaled product as worded in NYTS.",
    "Tobacco-containing combusted inhaled product.",
    "Non-tobacco oral nicotine product by questionnaire wording.",
    "Non-tobacco electronic aerosol product; current-use item does not by itself confirm nicotine-containing e-liquid.",
    "Questionnaire-defined oral nicotine construct; content/examples can be heterogeneous, so tobacco content is treated as indeterminate."
  )
)
scientific_product_taxonomy <- scientific_product_taxonomy[
  product_id %in% names(product_current_flag_cols)
]

taxonomy_cols <- function(predicate) {
  ids <- scientific_product_taxonomy[eval(predicate), product_id]
  product_current_flag_cols[ids]
}

scientific_tobacco_cols <- taxonomy_cols(
  quote(tobacco_content == "tobacco_containing")
)
scientific_non_tobacco_confirmed_nicotine_cols <- taxonomy_cols(
  quote(
    tobacco_content == "non_tobacco" &
      nicotine_content == "questionnaire_confirmed_nicotine"
  )
)
scientific_non_tobacco_product_cols <- taxonomy_cols(
  quote(tobacco_content == "non_tobacco")
)
scientific_content_indeterminate_cols <- taxonomy_cols(
  quote(tobacco_content == "indeterminate_or_mixed")
)
scientific_combusted_tobacco_cols <- taxonomy_cols(
  quote(
    tobacco_content == "tobacco_containing" &
      combustion_status == "combusted"
  )
)
scientific_noncombusted_tobacco_cols <- taxonomy_cols(
  quote(
    tobacco_content == "tobacco_containing" &
      combustion_status != "combusted"
  )
)
scientific_oral_product_cols <- taxonomy_cols(
  quote(delivery_route == "oral")
)
scientific_inhaled_aerosol_noncombusted_cols <- taxonomy_cols(
  quote(delivery_route == "inhaled_aerosol" & combustion_status != "combusted")
)

fda_cdc_category_component_products <- list(
  e_cigarette = "e_cigarette",
  nicotine_pouch = "nicotine_pouch",
  cigarette = "cigarette",
  cigar = "cigar",
  smokeless_tobacco = c("smokeless", "snus"),
  other_oral_nicotine = c("oral_nicotine", "dissolvable"),
  heated_tobacco = "heated_tobacco",
  hookah = "hookah",
  pipe = "pipe",
  bidis = "bidis"
)
fda_cdc_category_cols <- c(
  e_cigarette = product_current_flag_cols[["e_cigarette"]],
  nicotine_pouch = product_current_flag_cols[["nicotine_pouch"]],
  cigarette = product_current_flag_cols[["cigarette"]],
  cigar = product_current_flag_cols[["cigar"]],
  heated_tobacco = product_current_flag_cols[["heated_tobacco"]],
  hookah = product_current_flag_cols[["hookah"]],
  pipe = product_current_flag_cols[["pipe"]],
  bidis = product_current_flag_cols[["bidis"]]
)

nyts[
  ,
  academic__oral_family_current_use__past_30_day :=
    build_any_current_from_flags(.SD, product_current_flag_cols[names(product_current_flag_cols) %in% names(oral_product_cols)])
]

nyts[
  ,
  academic__any_tobacco_containing_product_current_use__past_30_day :=
    build_any_current_from_flags(.SD, scientific_tobacco_cols)
]

nyts[
  ,
  academic__any_combusted_tobacco_product_current_use__past_30_day :=
    build_any_current_from_flags(.SD, scientific_combusted_tobacco_cols)
]

nyts[
  ,
  academic__any_noncombusted_tobacco_product_current_use__past_30_day :=
    build_any_current_from_flags(.SD, scientific_noncombusted_tobacco_cols)
]

nyts[
  ,
  academic__any_non_tobacco_confirmed_nicotine_product_current_use__past_30_day :=
    build_any_current_from_flags(.SD, scientific_non_tobacco_confirmed_nicotine_cols)
]

nyts[
  ,
  academic__any_non_tobacco_product_current_use__past_30_day :=
    build_any_current_from_flags(.SD, scientific_non_tobacco_product_cols)
]

nyts[
  ,
  academic__any_content_indeterminate_oral_nicotine_product_current_use__past_30_day :=
    build_any_current_from_flags(.SD, scientific_content_indeterminate_cols)
]

nyts[
  ,
  academic__any_oral_product_current_use__past_30_day :=
    build_any_current_from_flags(.SD, scientific_oral_product_cols)
]

nyts[
  ,
  academic__any_inhaled_noncombusted_aerosol_product_current_use__past_30_day :=
    build_any_current_from_flags(.SD, scientific_inhaled_aerosol_noncombusted_cols)
]

nyts[
  ,
  synthetic__any_tobacco_product_current_use__past_30_day :=
    academic__any_tobacco_containing_product_current_use__past_30_day
]

nyts[
  ,
  synthetic__any_non_tobacco_nicotine_product_current_use__past_30_day :=
    build_any_current_from_flags(
      .SD,
      c(
        scientific_non_tobacco_confirmed_nicotine_cols,
        scientific_content_indeterminate_cols
      )
    )
]

nyts[
  ,
  synthetic__any_fda_cdc_tobacco_product_current_use__past_30_day :=
    NA_character_
]

nyts[
  ,
  synthetic__fda_cdc_smokeless_tobacco_current_use__past_30_day :=
    build_category_current_from_flags(
      .SD,
      product_current_flag_cols[
        fda_cdc_category_component_products[["smokeless_tobacco"]]
      ]
    )
]
nyts[
  ,
  synthetic__fda_cdc_other_oral_nicotine_current_use__past_30_day :=
    build_category_current_from_flags(
      .SD,
      product_current_flag_cols[
        fda_cdc_category_component_products[["other_oral_nicotine"]]
      ]
    )
]

fda_cdc_category_cols <- c(
  fda_cdc_category_cols,
  smokeless_tobacco = "synthetic__fda_cdc_smokeless_tobacco_current_use__past_30_day",
  other_oral_nicotine = "synthetic__fda_cdc_other_oral_nicotine_current_use__past_30_day"
)
fda_cdc_category_cols <- fda_cdc_category_cols[!is.na(fda_cdc_category_cols)]
fda_cdc_category_cols <- fda_cdc_category_cols[
  c(
    "e_cigarette",
    "nicotine_pouch",
    "cigarette",
    "cigar",
    "smokeless_tobacco",
    "other_oral_nicotine",
    "heated_tobacco",
    "hookah",
    "pipe",
    "bidis"
  )
]

nyts[, synthetic__fda_cdc_product_count__past_30_day := NA_integer_]
nyts[, synthetic__fda_cdc_products_available__past_30_day := NA_integer_]
for (year_i in sort(unique(nyts$nyts_survey_year))) {
  rows <- nyts$nyts_survey_year == year_i
  available_categories <- fda_cdc_category_cols[vapply(
    fda_cdc_category_cols,
    function(col) col %in% names(nyts) && any(!is.na(nyts[[col]][rows])),
    logical(1L)
  )]

  if (length(available_categories) == 0L) {
    next
  }

  category_mat <- nyts[
    rows,
    lapply(.SD, function(x) as.integer(x == "yes")),
    .SDcols = unname(available_categories)
  ]
  product_count <- rowSums(category_mat)

  nyts[rows, synthetic__fda_cdc_product_count__past_30_day := product_count]
  nyts[
    rows,
    synthetic__fda_cdc_products_available__past_30_day :=
      length(available_categories)
  ]
  nyts[
    rows,
    synthetic__any_fda_cdc_tobacco_product_current_use__past_30_day :=
      yes_no(as.integer(product_count >= 1L))
  ]
}
nyts[
  ,
  synthetic__fda_cdc_multiple_product_current_use__past_30_day :=
    fifelse(
      is.na(synthetic__fda_cdc_product_count__past_30_day),
      NA_character_,
      yes_no(as.integer(synthetic__fda_cdc_product_count__past_30_day >= 2L))
    )
]

nyts[, academic__other_oral_nicotine_current_use__past_30_day := NA_character_]
for (year_i in sort(unique(nyts$nyts_survey_year))) {
  if (!year_i %in% concept_years[["oral_nicotine"]]) {
    next
  }

  rows <- nyts$nyts_survey_year == year_i
  oral_nicotine_current <- as.integer(
    nyts[[product_current_flag_cols[["oral_nicotine"]]]][rows] == "yes"
  )
  other_oral_current <- nyts[
    rows,
    lapply(.SD, function(x) as.integer(x == "yes")),
    .SDcols = unname(product_current_flag_cols[
      names(product_current_flag_cols) %in% names(oral_product_cols) &
        names(product_current_flag_cols) != "oral_nicotine"
    ])
  ]

  nyts[
    rows,
    academic__other_oral_nicotine_current_use__past_30_day :=
      yes_no(as.integer(oral_nicotine_current == 1L & rowSums(other_oral_current) == 0L))
  ]
}

academic_family_cols <- c(
  cigarette = product_current_flag_cols[["cigarette"]],
  cigar = product_current_flag_cols[["cigar"]],
  e_cigarette = product_current_flag_cols[["e_cigarette"]],
  heated_tobacco = product_current_flag_cols[["heated_tobacco"]],
  hookah = product_current_flag_cols[["hookah"]],
  pipe = product_current_flag_cols[["pipe"]],
  bidis = product_current_flag_cols[["bidis"]],
  oral_family = "academic__oral_family_current_use__past_30_day"
)
academic_family_cols <- academic_family_cols[!is.na(academic_family_cols)]

nyts[, academic__mutually_cautious_product_count__past_30_day := NA_integer_]
nyts[, academic__mutually_cautious_product_families_available__past_30_day := NA_integer_]
for (year_i in sort(unique(nyts$nyts_survey_year))) {
  available_families <- names(academic_family_cols)[vapply(
    names(academic_family_cols),
    function(nm) {
      if (nm == "oral_family") {
        return(any(vapply(names(oral_product_cols), function(x) year_i %in% concept_years[[x]], logical(1L))))
      }

      col <- academic_family_cols[[nm]]
      any(!is.na(nyts[[col]][nyts$nyts_survey_year == year_i]))
    },
    logical(1L)
  )]

  if (length(available_families) == 0L) {
    next
  }

  rows <- nyts$nyts_survey_year == year_i
  family_mat <- as.data.table(lapply(available_families, function(nm) {
    col <- academic_family_cols[[nm]]
    as.integer(nyts[[col]][rows] == "yes")
  }))

  nyts[rows, academic__mutually_cautious_product_count__past_30_day := rowSums(family_mat)]
  nyts[
    rows,
    academic__mutually_cautious_product_families_available__past_30_day :=
      length(available_families)
  ]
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
fwrite(scientific_product_taxonomy, file.path(output_dir, "nyts_scientific_product_taxonomy.csv"))

message("Wrote final RDS: ", output_rds)
message("Wrote final CSV: ", csv_written)
message("Wrote scientific product taxonomy: ", file.path(output_dir, "nyts_scientific_product_taxonomy.csv"))
message("Rows: ", nrow(nyts))
message("Columns: ", ncol(nyts))
message("Years: ", paste(range(nyts$nyts_survey_year), collapse = "-"))
