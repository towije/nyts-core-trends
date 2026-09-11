# ------------------------------------------------------------------------------
# title NYTS 2025 FDA benchmark check
# Created by: Tomasz Jerzynski
# Date: 2026-07-07
# ------------------------------------------------------------------------------
rm(list = ls())
library(data.table)
# ------------------------------------------------------------------------------
# sessionInfo()
# ------------------------------------------------------------------------------
# eoh
# ------------------------------------------------------------------------------

root_dir <- getwd()
source(file.path(root_dir, "survey-design-utils.r"))
final_data_files <- list.files(
  file.path(root_dir, "data", "final"),
  pattern = "^nyts_[0-9]{4}_[0-9]{4}_crosssection\\.rds$",
  full.names = TRUE
)
if (length(final_data_files) == 0L) {
  stop("No final cross-section RDS file found in data/final.")
}

extract_end_year <- function(path) {
  as.integer(sub("^nyts_[0-9]{4}_([0-9]{4})_crosssection\\.rds$", "\\1", basename(path)))
}

final_data_file <- final_data_files[which.max(extract_end_year(final_data_files))]
output_dir <- file.path(root_dir, "figures")
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

nyts <- as.data.table(readRDS(final_data_file))
dt <- nyts[nyts_survey_year == 2025]
if (nrow(dt) == 0L) {
  stop("No 2025 rows found in final cross-section.")
}

current_col <- function(product) {
  paste0("synthetic__", product, "_current_use__past_30_day")
}

frequency_col <- function(product) {
  paste0("synthetic__", product, "_use_frequency_days__past_30_day")
}

current_indicator <- function(product) {
  col <- current_col(product)
  if (!col %in% names(dt)) {
    return(rep(NA_real_, nrow(dt)))
  }

  as.numeric(dt[[col]] == "yes")
}

daily_share_among_current_users <- function(product) {
  col <- frequency_col(product)
  if (!col %in% names(dt)) {
    return(empty_survey_result())
  }

  days <- suppressWarnings(as.numeric(dt[[col]]))
  users <- !is.na(days) & days >= 1 & days <= 30
  if (!any(users)) {
    return(empty_survey_result())
  }

  survey_mean_result(dt[users], as.numeric(days[users] == 30), binary = TRUE)
}

any_current <- function(products) {
  mat <- as.data.table(setNames(lapply(products, current_indicator), products))
  available <- names(mat)[vapply(mat, function(x) any(!is.na(x)), logical(1L))]
  if (length(available) == 0L) {
    return(rep(NA_real_, nrow(dt)))
  }

  as.numeric(rowSums(mat[, available, with = FALSE], na.rm = TRUE) > 0)
}

multiple_current <- function(products) {
  mat <- as.data.table(setNames(lapply(products, current_indicator), products))
  available <- names(mat)[vapply(mat, function(x) any(!is.na(x)), logical(1L))]
  if (length(available) == 0L) {
    return(rep(NA_real_, nrow(dt)))
  }

  as.numeric(rowSums(mat[, available, with = FALSE], na.rm = TRUE) >= 2)
}

category_indicator <- function(products) {
  any_current(products)
}

multiple_category_current <- function(category_map) {
  mat <- as.data.table(setNames(
    lapply(category_map, category_indicator),
    names(category_map)
  ))
  available <- names(mat)[vapply(mat, function(x) any(!is.na(x)), logical(1L))]
  if (length(available) == 0L) {
    return(rep(NA_real_, nrow(dt)))
  }

  as.numeric(rowSums(mat[, available, with = FALSE], na.rm = TRUE) >= 2)
}

fda_cdc_category_map <- list(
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
detailed_harmonized_products <- c(
  "e_cigarette", "nicotine_pouch", "cigarette", "cigar",
  "smokeless", "snus", "dissolvable", "heated_tobacco",
  "hookah", "oral_nicotine", "pipe", "bidis"
)
combusted_products <- c("cigarette", "cigar", "hookah", "pipe", "bidis")

local_prevalence <- function(indicator) {
  survey_mean_result(dt, indicator, binary = TRUE)
}

benchmark_inputs <- list(
  list("e-cigarette current use", 5.2, 4.7, 5.9, local_prevalence(current_indicator("e_cigarette"))),
  list("nicotine pouch current use", 1.7, 1.4, 2.1, local_prevalence(current_indicator("nicotine_pouch"))),
  list("cigarette current use", 1.4, 1.2, 1.7, local_prevalence(current_indicator("cigarette"))),
  list("cigar current use", 1.1, 0.8, 1.3, local_prevalence(current_indicator("cigar"))),
  list(
    "smokeless tobacco current use",
    0.9,
    0.8,
    1.2,
    local_prevalence(category_indicator(fda_cdc_category_map$smokeless_tobacco))
  ),
  list(
    "other oral nicotine product current use",
    0.6,
    0.5,
    0.8,
    local_prevalence(category_indicator(fda_cdc_category_map$other_oral_nicotine))
  ),
  list("heated tobacco product current use", 0.7, 0.5, 0.8, local_prevalence(current_indicator("heated_tobacco"))),
  list("hookah current use", 0.7, 0.5, 0.8, local_prevalence(current_indicator("hookah"))),
  list("pipe tobacco current use", 0.4, 0.3, 0.5, local_prevalence(current_indicator("pipe"))),
  list("bidis current use", 0.5, 0.4, 0.6, local_prevalence(current_indicator("bidis"))),
  list("any combusted tobacco use", 2.6, 2.3, 3.0, local_prevalence(any_current(combusted_products))),
  list(
    "any FDA/CDC tobacco-product use",
    7.2,
    6.5,
    8.1,
    local_prevalence(any_current(unlist(fda_cdc_category_map, use.names = FALSE)))
  ),
  list("multiple-product use", 2.7, 2.3, 3.1, local_prevalence(multiple_category_current(fda_cdc_category_map))),
  list("daily e-cigarette use among current users", 27.5, NA_real_, NA_real_, daily_share_among_current_users("e_cigarette")),
  list("daily nicotine pouch use among current users", 17.6, NA_real_, NA_real_, daily_share_among_current_users("nicotine_pouch")),
  list(
    "any detailed harmonized measured-product use",
    NA_real_,
    NA_real_,
    NA_real_,
    local_prevalence(any_current(detailed_harmonized_products))
  ),
  list(
    "multiple detailed harmonized measured-product use",
    NA_real_,
    NA_real_,
    NA_real_,
    local_prevalence(multiple_current(detailed_harmonized_products))
  )
)

benchmark <- rbindlist(lapply(benchmark_inputs, function(row) {
  as.data.table(c(
    list(
      metric = row[[1L]],
      official_pct = row[[2L]],
      official_ci_low_pct = row[[3L]],
      official_ci_high_pct = row[[4L]]
    ),
    survey_result_columns(row[[5L]], "local", pct = TRUE),
    list(
      count_definition = ifelse(
        grepl("detailed harmonized", row[[1L]]),
        "detailed_harmonized_product_count",
        "exact_fda_cdc_10_category"
      ),
      official_source = ifelse(
        is.na(row[[2L]]),
        NA_character_,
        "Tobacco product use among middle and high school students in the United States: National Youth Tobacco Survey, 2025"
      ),
      official_url = ifelse(
        is.na(row[[2L]]),
        NA_character_,
        "https://doi.org/10.1093/ntr/ntag116"
      )
    )
  ))
}), fill = TRUE)

benchmark[, official_se_from_ci_pct := ifelse(
  is.na(official_ci_low_pct) | is.na(official_ci_high_pct),
  NA_real_,
  (official_ci_high_pct - official_ci_low_pct) / (2 * 1.96)
)]
benchmark[, local_pct_rounded_1 := round(local_pct, 1)]
benchmark[, diff_pct_point := local_pct - official_pct]
benchmark[, abs_diff_pct_point := abs(diff_pct_point)]
benchmark[, local_ci_contains_official_pct := official_pct >= local_ci_low_pct &
  official_pct <= local_ci_high_pct]
benchmark[, official_ci_contains_local_pct := local_pct >= official_ci_low_pct &
  local_pct <= official_ci_high_pct]

setcolorder(
  benchmark,
  c(
    "metric",
    "official_pct",
    "official_ci_low_pct",
    "official_ci_high_pct",
    "official_se_from_ci_pct",
    "local_pct",
    "local_pct_rounded_1",
    "local_se_pct",
    "local_ci_low_pct",
    "local_ci_high_pct",
    "local_rse_pct",
    "diff_pct_point",
    "abs_diff_pct_point",
    "local_ci_contains_official_pct",
    "official_ci_contains_local_pct",
    "local_n_unweighted_denominator",
    "local_n_unweighted_numerator",
    "local_weighted_denominator",
    "local_degf",
    "local_suppressed",
    "local_reliability_status",
    "local_estimation_method",
    "count_definition",
    "official_source",
    "official_url"
  )
)

assert_no_unweighted_estimation(benchmark)
benchmark_file <- file.path(output_dir, "nyts_2025_fda_benchmark.csv")
fwrite(benchmark, benchmark_file)
print(benchmark)
message("Wrote benchmark: ", benchmark_file)
