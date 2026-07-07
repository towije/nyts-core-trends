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

weighted_mean_binary <- function(indicator, weight) {
  ok <- !is.na(indicator)
  if (!any(ok)) {
    return(NA_real_)
  }

  w <- suppressWarnings(as.numeric(weight))
  weighted_ok <- ok & !is.na(w) & w > 0
  if (!any(weighted_ok)) {
    return(mean(indicator[ok]))
  }

  sum(w[weighted_ok] * indicator[weighted_ok]) / sum(w[weighted_ok])
}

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
    return(NA_real_)
  }

  days <- suppressWarnings(as.numeric(dt[[col]]))
  users <- !is.na(days) & days >= 1 & days <= 30
  if (!any(users)) {
    return(NA_real_)
  }

  weighted_mean_binary(as.numeric(days[users] == 30), dt$design__weight[users])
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

fda_cdc_products <- c(
  "e_cigarette",
  "nicotine_pouch",
  "cigarette",
  "cigar",
  "smokeless",
  "snus",
  "dissolvable",
  "heated_tobacco",
  "hookah",
  "oral_nicotine",
  "pipe",
  "bidis"
)
combusted_products <- c("cigarette", "cigar", "hookah", "pipe", "bidis")

benchmark <- data.table(
  metric = c(
    "e-cigarette current use",
    "nicotine pouch current use",
    "cigarette current use",
    "any combusted tobacco use",
    "any FDA/CDC tobacco-product use",
    "multiple-product use",
    "daily e-cigarette use among current users",
    "daily nicotine pouch use among current users"
  ),
  official_pct = c(5.2, 1.7, 1.4, 2.6, 7.2, 2.7, 27.5, 17.6),
  local_pct = c(
    100 * weighted_mean_binary(current_indicator("e_cigarette"), dt$design__weight),
    100 * weighted_mean_binary(current_indicator("nicotine_pouch"), dt$design__weight),
    100 * weighted_mean_binary(current_indicator("cigarette"), dt$design__weight),
    100 * weighted_mean_binary(any_current(combusted_products), dt$design__weight),
    100 * weighted_mean_binary(any_current(fda_cdc_products), dt$design__weight),
    100 * weighted_mean_binary(multiple_current(fda_cdc_products), dt$design__weight),
    100 * daily_share_among_current_users("e_cigarette"),
    100 * daily_share_among_current_users("nicotine_pouch")
  ),
  official_source = "FDA 2025 NYTS results page, content current as of 2026-06-23",
  official_url = "https://www.fda.gov/tobacco-products/youth-and-tobacco/results-annual-national-youth-tobacco-survey-nyts"
)
benchmark[, local_pct_rounded_1 := round(local_pct, 1)]
benchmark[, diff_pct_point := local_pct - official_pct]
benchmark[, abs_diff_pct_point := abs(diff_pct_point)]

setcolorder(
  benchmark,
  c(
    "metric",
    "official_pct",
    "local_pct",
    "local_pct_rounded_1",
    "diff_pct_point",
    "abs_diff_pct_point",
    "official_source",
    "official_url"
  )
)

benchmark_file <- file.path(output_dir, "nyts_2025_fda_benchmark.csv")
fwrite(benchmark, benchmark_file)
print(benchmark)
message("Wrote benchmark: ", benchmark_file)
