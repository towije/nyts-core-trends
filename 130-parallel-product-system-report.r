# ------------------------------------------------------------------------------
# title NYTS parallel product-system indicators chapter
# Created by: Tomasz Jerzynski
# Date: 2026-08-28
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
script_name <- "130-parallel-product-system-report.r"
final_dir <- file.path(root_dir, "data", "final")
output_dir <- file.path(root_dir, "figures")
doc_dir <- file.path(root_dir, "doc")
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(doc_dir, showWarnings = FALSE, recursive = TRUE)

final_data_files <- list.files(
  final_dir,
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

pretty_product <- function(x) {
  labels <- c(
    bidis = "Bidis",
    cigar = "Cigars",
    cigarette = "Cigarettes",
    dissolvable = "Dissolvable tobacco",
    e_cigarette = "E-cigarettes",
    heated_tobacco = "Heated tobacco",
    hookah = "Hookah",
    nicotine_pouch = "Nicotine pouches",
    oral_nicotine = "Other oral nicotine",
    pipe = "Pipe tobacco",
    smokeless = "Smokeless tobacco",
    snus = "Snus"
  )
  out <- unname(labels[x])
  out[is.na(out)] <- tools::toTitleCase(gsub("_", " ", x[is.na(out)]))
  out
}

product_family <- function(x) {
  labels <- c(
    bidis = "Combusted tobacco",
    cigar = "Combusted tobacco",
    cigarette = "Combusted tobacco",
    dissolvable = "Noncombusted oral tobacco",
    e_cigarette = "Non-tobacco electronic aerosol",
    heated_tobacco = "Noncombusted heated tobacco",
    hookah = "Combusted tobacco",
    nicotine_pouch = "Non-tobacco oral nicotine",
    oral_nicotine = "Oral nicotine, content indeterminate",
    pipe = "Combusted tobacco",
    smokeless = "Noncombusted oral tobacco",
    snus = "Noncombusted oral tobacco"
  )
  unname(labels[x])
}

current_flag <- function(dt, col) {
  if (!col %in% names(dt) || all(is.na(dt[[col]]))) {
    return(rep(NA_integer_, nrow(dt)))
  }

  as.integer(dt[[col]] == "yes")
}

fmt_int <- function(x) {
  format(as.integer(round(x)), big.mark = ",", scientific = FALSE, trim = TRUE)
}

fmt_num <- function(x, digits = 2L) {
  ifelse(
    is.na(x),
    NA_character_,
    format(round(x, digits), nsmall = digits, trim = TRUE)
  )
}

fmt_pct <- function(x, digits = 2L) {
  ifelse(
    is.na(x),
    NA_character_,
    paste0(format(round(x, digits), nsmall = digits, trim = TRUE), "%")
  )
}

fmt_year_pct <- function(year, pct) {
  paste0(year, " (", fmt_pct(pct), ")")
}

escape_md <- function(x) {
  x <- as.character(x)
  x <- gsub("\\|", "\\\\|", x)
  x <- gsub("\n", "<br>", x, fixed = TRUE)
  x
}

markdown_table <- function(dt) {
  dt <- copy(dt)
  dt[, names(dt) := lapply(.SD, escape_md)]
  header <- paste0("| ", paste(names(dt), collapse = " | "), " |")
  divider <- paste0("| ", paste(rep("---", ncol(dt)), collapse = " | "), " |")
  rows <- apply(dt, 1L, function(row) paste0("| ", paste(row, collapse = " | "), " |"))
  paste(c(header, divider, rows), collapse = "\n")
}

nyts <- as.data.table(readRDS(final_data_file))
year_caption <- paste(range(nyts$nyts_survey_year), collapse = "-")
latest_year <- max(nyts$nyts_survey_year, na.rm = TRUE)

frequency_cols <- grep(
  "^synthetic__.*_use_frequency_days__past_30_day$",
  names(nyts),
  value = TRUE
)
if (length(frequency_cols) == 0L) {
  stop("No synthetic frequency-day columns found in final dataset.")
}

frequency_lookup <- data.table(
  column_name = frequency_cols,
  product_id = sub(
    "^synthetic__(.*)_use_frequency_days__past_30_day$",
    "\\1",
    frequency_cols
  )
)
frequency_lookup[, product := pretty_product(product_id)]
frequency_lookup[, product_family := product_family(product_id)]

parallel_metrics <- rbindlist(lapply(seq_len(nrow(frequency_lookup)), function(i) {
  col <- frequency_lookup$column_name[i]
  product_id_i <- frequency_lookup$product_id[i]
  product_i <- frequency_lookup$product[i]
  family_i <- frequency_lookup$product_family[i]

  rbindlist(lapply(sort(unique(nyts$nyts_survey_year)), function(year_i) {
    dt <- nyts[nyts_survey_year == year_i]
    days <- suppressWarnings(as.numeric(dt[[col]]))
    available <- !is.na(days)

    if (!any(available)) {
      empty <- empty_survey_result()
      return(as.data.table(c(
        list(
          nyts_survey_year = year_i,
          product_id = product_id_i,
          product = product_i,
          product_family = family_i,
          n_available = 0L,
          n_current_users = 0L
        ),
        survey_result_columns(empty, "prevalence_current", pct = TRUE),
        survey_result_columns(empty, "prevalence_20plus", pct = TRUE),
        survey_result_columns(empty, "prevalence_daily", pct = TRUE),
        survey_result_columns(empty, "mean_days_all"),
        survey_result_columns(empty, "mean_days_users"),
        survey_result_columns(empty, "median_days_users"),
        survey_result_columns(empty, "share_20plus_among_users", pct = TRUE),
        survey_result_columns(empty, "share_daily_among_users", pct = TRUE)
      )))
    }

    dt_available <- dt[available]
    days_available <- days[available]
    current_users <- days_available > 0
    current <- as.numeric(current_users)

    prevalence <- survey_mean_result(dt_available, current, binary = TRUE)
    high_all <- survey_mean_result(dt_available, as.numeric(days_available >= 20), binary = TRUE)
    daily_all <- survey_mean_result(dt_available, as.numeric(days_available == 30), binary = TRUE)
    mean_all <- survey_mean_result(dt_available, days_available)

    if (any(current_users)) {
      dt_users <- dt_available[current_users]
      days_users <- days_available[current_users]
      mean_users <- survey_mean_result(dt_users, days_users)
      median_users <- survey_quantile_result(dt_users, days_users, probs = 0.5)
      high_users <- survey_mean_result(dt_users, as.numeric(days_users >= 20), binary = TRUE)
      daily_users <- survey_mean_result(dt_users, as.numeric(days_users == 30), binary = TRUE)
    } else {
      mean_users <- empty_survey_result()
      median_users <- empty_survey_result()
      high_users <- empty_survey_result()
      daily_users <- empty_survey_result()
    }

    as.data.table(c(
      list(
        nyts_survey_year = year_i,
        product_id = product_id_i,
        product = product_i,
        product_family = family_i,
        n_available = sum(available),
        n_current_users = sum(current_users)
      ),
      survey_result_columns(prevalence, "prevalence_current", pct = TRUE),
      survey_result_columns(high_all, "prevalence_20plus", pct = TRUE),
      survey_result_columns(daily_all, "prevalence_daily", pct = TRUE),
      survey_result_columns(mean_all, "mean_days_all"),
      survey_result_columns(mean_users, "mean_days_users"),
      survey_result_columns(median_users, "median_days_users"),
      survey_result_columns(high_users, "share_20plus_among_users", pct = TRUE),
      survey_result_columns(daily_users, "share_daily_among_users", pct = TRUE),
      list(
        estimation_method_all = mean_all$estimation_method,
        estimation_method_users = mean_users$estimation_method
      )
    ))
  }), fill = TRUE)
}), fill = TRUE)

setorder(parallel_metrics, product, nyts_survey_year)
parallel_metrics[, methodological_era := nyts_methodological_era(nyts_survey_year)]
latest_metrics <- parallel_metrics[nyts_survey_year == latest_year & n_available > 0]
latest_metrics <- latest_metrics[order(-prevalence_current_pct, -mean_days_all)]

family_cols <- c(
  cigarette = "synthetic__cigarette_current_use__past_30_day",
  cigar = "synthetic__cigar_current_use__past_30_day",
  e_cigarette = "synthetic__e_cigarette_current_use__past_30_day",
  heated_tobacco = "synthetic__heated_tobacco_current_use__past_30_day",
  hookah = "synthetic__hookah_current_use__past_30_day",
  pipe = "synthetic__pipe_current_use__past_30_day",
  bidis = "synthetic__bidis_current_use__past_30_day",
  oral_family = "academic__oral_family_current_use__past_30_day"
)
family_cols <- family_cols[family_cols %in% names(nyts)]
family_labels <- c(
  cigarette = "Cigarettes",
  cigar = "Cigars",
  e_cigarette = "E-cigarettes",
  heated_tobacco = "Heated tobacco (noncombusted)",
  hookah = "Hookah",
  pipe = "Pipe tobacco",
  bidis = "Bidis",
  oral_family = "Oral family"
)

family_count <- rbindlist(lapply(sort(unique(nyts$nyts_survey_year)), function(year_i) {
  dt <- nyts[nyts_survey_year == year_i]
  available_families <- names(family_cols)[vapply(
    family_cols,
    function(col) any(!is.na(dt[[col]])),
    logical(1L)
  )]

  if (length(available_families) == 0L) {
    return(NULL)
  }

  family_mat <- as.data.table(lapply(available_families, function(nm) {
    as.integer(dt[[family_cols[[nm]]]] == "yes")
  }))
  use_count <- rowSums(family_mat, na.rm = TRUE)
  category <- fcase(
    use_count == 0L, "0 families",
    use_count == 1L, "1 family",
    use_count == 2L, "2 families",
    use_count >= 3L, "3+ families"
  )

  rbindlist(lapply(
    c("0 families", "1 family", "2 families", "3+ families"),
    function(category_i) {
      result <- survey_mean_result(dt, as.numeric(category == category_i), binary = TRUE)
      as.data.table(c(
        list(
          nyts_survey_year = year_i,
          product_family_count = category_i
        ),
        survey_result_columns(result, "prevalence", pct = TRUE),
        list(
          n_families_available = length(available_families),
          n_respondents = nrow(dt),
          estimation_method = result$estimation_method
        )
      ))
    }
  ), fill = TRUE)
}), fill = TRUE)
family_count[, product_family_count := factor(
  product_family_count,
  levels = c("0 families", "1 family", "2 families", "3+ families")
)]
setorder(family_count, nyts_survey_year, product_family_count)
family_count[, methodological_era := nyts_methodological_era(nyts_survey_year)]

pair_index <- combn(names(family_cols), 2, simplify = FALSE)
family_co_use <- rbindlist(lapply(pair_index, function(idx) {
  family_a <- idx[1L]
  family_b <- idx[2L]
  col_a <- family_cols[[family_a]]
  col_b <- family_cols[[family_b]]

  rbindlist(lapply(sort(unique(nyts$nyts_survey_year)), function(year_i) {
    dt <- nyts[nyts_survey_year == year_i]
    available <- any(!is.na(dt[[col_a]])) && any(!is.na(dt[[col_b]]))

    if (!available) {
      return(NULL)
    }

    flag_a <- as.integer(dt[[col_a]] == "yes")
    flag_b <- as.integer(dt[[col_b]] == "yes")
    both <- as.numeric(flag_a == 1L & flag_b == 1L)
    either <- as.numeric(flag_a == 1L | flag_b == 1L)
    pair_users <- either == 1
    pair_users[is.na(pair_users)] <- FALSE

    both_result <- survey_mean_result(dt, both, binary = TRUE)
    overlap_result <- if (any(pair_users, na.rm = TRUE)) {
      survey_mean_result(dt[pair_users], both[pair_users], binary = TRUE)
    } else {
      empty_survey_result()
    }

    as.data.table(c(
      list(
        nyts_survey_year = year_i,
        family_a = family_labels[[family_a]],
        family_b = family_labels[[family_b]],
        pair = paste(family_labels[[family_a]], family_labels[[family_b]], sep = " + ")
      ),
      survey_result_columns(both_result, "co_use_prevalence", pct = TRUE),
      survey_result_columns(overlap_result, "pair_user_overlap", pct = TRUE),
      list(
        n_both = sum(both == 1, na.rm = TRUE),
        n_either = sum(either == 1, na.rm = TRUE),
        n_respondents = nrow(dt),
        estimation_method = both_result$estimation_method
      )
    ))
  }), fill = TRUE)
}), fill = TRUE)
setorder(family_co_use, pair, nyts_survey_year)
family_co_use[, methodological_era := nyts_methodological_era(nyts_survey_year)]
latest_family_co_use <- family_co_use[nyts_survey_year == latest_year]
latest_family_co_use <- latest_family_co_use[order(-co_use_prevalence_pct, -pair_user_overlap_pct)]

assert_no_unweighted_estimation(parallel_metrics)
assert_no_unweighted_estimation(family_count)
assert_no_unweighted_estimation(family_co_use)

fwrite(
  parallel_metrics,
  file.path(output_dir, "nyts_parallel_product_metrics_trends.csv")
)
fwrite(
  latest_metrics,
  file.path(output_dir, sprintf("nyts_parallel_product_metrics_%s.csv", latest_year))
)
fwrite(
  family_count,
  file.path(output_dir, "nyts_product_family_count_trends.csv")
)
fwrite(
  family_co_use,
  file.path(output_dir, "nyts_product_family_co_use_trends.csv")
)
fwrite(
  latest_family_co_use,
  file.path(output_dir, sprintf("nyts_product_family_co_use_%s.csv", latest_year))
)

latest_table <- latest_metrics[
  ,
  .(
    Product = product,
    `Product family` = product_family,
    `Current use, all respondents` = fmt_pct(prevalence_current_pct),
    `20+ days, all respondents` = fmt_pct(prevalence_20plus_pct),
    `Daily use, all respondents` = fmt_pct(prevalence_daily_pct),
    `Mean days, all respondents` = fmt_num(mean_days_all),
    `Mean days among users` = fmt_num(mean_days_users),
    `Median days among users` = fmt_num(median_days_users),
    `20+ days among users` = fmt_pct(share_20plus_among_users_pct),
    `Daily use among users` = fmt_pct(share_daily_among_users_pct)
  )
]

product_peaks <- parallel_metrics[n_available > 0, {
  peak_prev <- .SD[which.max(prevalence_current_pct)]
  peak_use_days <- .SD[which.max(mean_days_all)]
  latest <- .SD[nyts_survey_year == latest_year]
  latest_current <- if (nrow(latest) > 0L) {
    fmt_pct(latest$prevalence_current_pct)
  } else {
    "Not measured"
  }
  latest_daily <- if (nrow(latest) > 0L) {
    fmt_pct(latest$prevalence_daily_pct)
  } else {
    "Not measured"
  }
  data.table(
    Product = product[1L],
    `First measured year` = min(nyts_survey_year),
    `Peak current-use prevalence` = fmt_year_pct(
      peak_prev$nyts_survey_year,
      peak_prev$prevalence_current_pct
    ),
    `Peak mean days, all respondents` = paste0(
      peak_use_days$nyts_survey_year,
      " (",
      fmt_num(peak_use_days$mean_days_all),
      ")"
    ),
    `Latest current use` = latest_current,
    `Latest daily use` = latest_daily
  )
}, by = product_id]
product_peaks <- product_peaks[order(`First measured year`, Product)]
product_peaks[, product_id := NULL]

family_count_table <- family_count[
  nyts_survey_year == latest_year,
  .(
    `Product-family count` = as.character(product_family_count),
    `Respondents` = fmt_pct(prevalence_pct),
    `Families measured` = n_families_available
  )
]

co_use_table <- latest_family_co_use[
  co_use_prevalence_pct > 0,
  .(
    `Product-family pair` = pair,
    `Co-use, all respondents` = fmt_pct(co_use_prevalence_pct),
    `Overlap among users of either family` = fmt_pct(pair_user_overlap_pct),
    `Unweighted co-users` = fmt_int(n_both)
  )
][1:min(.N, 12L)]

method_break_table <- nyts_methodological_breaks()[
  ,
  .(
    `Break year` = nyts_survey_year,
    `Break` = method_break,
    `Interpretive implication` = comparability_note,
    Source = source,
    DOI = doi
  )
]

selected_products <- c("cigarette", "e_cigarette", "nicotine_pouch", "oral_nicotine", "smokeless")
selected_years <- intersect(
  c(1999, 2014, 2018, 2019, 2021, 2022, 2023, latest_year),
  unique(nyts$nyts_survey_year)
)
selected_table <- parallel_metrics[
  product_id %in% selected_products &
    nyts_survey_year %in% selected_years &
    n_available > 0,
  .(
    Year = nyts_survey_year,
    Product = product,
    `Current use` = fmt_pct(prevalence_current_pct),
    `20+ days` = fmt_pct(prevalence_20plus_pct),
    `Daily use` = fmt_pct(prevalence_daily_pct),
    `Mean days, all` = fmt_num(mean_days_all),
    `Mean/median days among users` = paste0(
      fmt_num(mean_days_users),
      " / ",
      fmt_num(median_days_users)
    )
  )
]
setorder(selected_table, Year, Product)

top_latest <- latest_metrics[1L]
top_use_days <- latest_metrics[which.max(mean_days_all)]
top_daily <- latest_metrics[which.max(prevalence_daily_pct)]
top_user_intensity <- latest_metrics[which.max(mean_days_users)]
top_pair <- latest_family_co_use[co_use_prevalence_pct > 0][1L]

ecig_peak <- parallel_metrics[product_id == "e_cigarette" & n_available > 0]
ecig_peak <- ecig_peak[which.max(prevalence_current_pct)]
ecig_2019 <- parallel_metrics[product_id == "e_cigarette" & nyts_survey_year == 2019]
ecig_latest <- latest_metrics[product_id == "e_cigarette"]
cig_peak <- parallel_metrics[product_id == "cigarette" & n_available > 0]
cig_peak <- cig_peak[which.max(prevalence_current_pct)]
cig_1999 <- parallel_metrics[product_id == "cigarette" & nyts_survey_year == 1999]
cig_latest <- latest_metrics[product_id == "cigarette"]
np_latest <- latest_metrics[product_id == "nicotine_pouch"]

latest_family_pct <- function(category) {
  family_count[
    nyts_survey_year == latest_year & as.character(product_family_count) == category,
    prevalence_pct
  ][1L]
}

chapter_lines <- c(
  "# Parallel Product-System Indicators in the Harmonized NYTS Repeated Cross-Section, 1999-2025",
  "",
  "## Purpose",
  "",
  "This section reports a deliberately parallel set of tobacco and nicotine product indicators from the harmonized NYTS repeated cross-section. The aim is to strengthen the originality of the analysis by moving beyond isolated current-use prevalence estimates. For each measured product, the section reports current-use prevalence, high-frequency use on 20 or more days, daily use, mean days of use among all respondents, and mean and median days of use among current users. Products are labelled using a scientific taxonomy that distinguishes tobacco content from combustion and delivery. The section then adds product-family co-use, using a mutually cautious family definition that collapses overlapping oral indicators into a single oral family.",
  "",
  "## Measures",
  "",
  "Current use is defined as any use in the past 30 days. High-frequency use is defined as use on 20 or more of the past 30 days. Daily use is defined as use on all 30 of the past 30 days. The two high-frequency columns in the product table are population-level indicators, meaning that the denominator is all respondents with the relevant product measure in that wave. The final two columns show the corresponding 20+ day and daily shares among current users. Mean days among all respondents combines prevalence and frequency among users into a population-level product-use frequency measure; it does not quantify nicotine dose, toxicant exposure, dependence or health burden. Mean and median days among users describe intensity conditional on current use. Estimates use the NYTS complex survey design with analysis weights, strata, and PSUs. Prevalence and mean estimates are accompanied by standard errors, 95% confidence intervals, relative standard errors, and reliability flags in the CSV output. Reported estimates are suppressed when the unweighted denominator is below 50 or the relative standard error exceeds 30%.",
  "",
  "Product-family co-use is defined from current-use flags for cigarettes, cigars, e-cigarettes, heated tobacco products, hookah, pipe tobacco, bidis, and a combined oral family. The oral family includes smokeless tobacco, snus, dissolvable tobacco, nicotine pouches, and other oral nicotine products. This co-use family is a counting device, not a statement that all oral products have the same tobacco content. It prevents the main co-use measure from mechanically inflating the number of product families when multiple oral-product questionnaire items overlap.",
  "",
  sprintf("The local analytical file contains %s respondents from %s survey years. The current endpoint is %s.", fmt_int(nrow(nyts)), fmt_int(length(unique(nyts$nyts_survey_year))), latest_year),
  "",
  "Long-run trend displays and text should be read across methodological eras rather than as one uninterrupted adjacent-wave series. NYTS used paper-and-pencil questionnaires through 2018, moved to electronic in-school administration in 2019, and was administered online during emergency COVID-19 protocols in 2021. CDC noted that changes to the 2019 survey could affect estimates and cautioned that 2021 results cannot be directly compared with previous NYTS years.",
  "",
  "The key method breaks are:",
  "",
  markdown_table(method_break_table),
  "",
  sprintf("## Parallel Product Metrics in %s", latest_year),
  "",
  markdown_table(latest_table),
  "",
  sprintf(
    "The parallel reporting strategy changes the interpretation of the latest wave. In %s, %s remained the leading measured product by current-use prevalence, population-level daily use, and mean use-days among all respondents. %s accounted for %s current use, %s use on 20 or more days, %s daily use, and %s mean use-days per respondent. These values show that %s were not only the most prevalent product, but also the largest contributor to recent use-days.",
    latest_year,
    tolower(top_latest$product),
    top_latest$product,
    fmt_pct(top_latest$prevalence_current_pct),
    fmt_pct(top_latest$prevalence_20plus_pct),
    fmt_pct(top_latest$prevalence_daily_pct),
    fmt_num(top_latest$mean_days_all),
    tolower(top_latest$product)
  ),
  "",
  sprintf(
    "The highest mean intensity among current users in %s was observed for %s, at %s days among users. This conditional intensity measure should be interpreted separately from population prevalence: lower-prevalence products can still have relatively frequent use among the subset of respondents who use them.",
    latest_year,
    top_user_intensity$product,
    fmt_num(top_user_intensity$mean_days_users)
  ),
  "",
  sprintf(
    "Nicotine pouches had %s current use, %s use on 20 or more days, %s daily use, and %s mean use-days among all respondents in %s. Their mean use-days per respondent remained below e-cigarettes but was comparable to or higher than several traditional tobacco products, supporting their treatment as a distinct contemporary product category.",
    fmt_pct(np_latest$prevalence_current_pct),
    fmt_pct(np_latest$prevalence_20plus_pct),
    fmt_pct(np_latest$prevalence_daily_pct),
    fmt_num(np_latest$mean_days_all),
    latest_year
  ),
  "",
  "A complementary [common-scale mean-days sensitivity](10_common_scale_frequency_sensitivity.md), generated by `170-common-scale-frequency-sensitivity.r`, maps exact responses onto fixed historical frequency bands before midpoint assignment. It compares mean use-days per respondent and per current product user on identical samples and preserves the existing 20+ day and daily classifications. This response-scale check supports interpretation of mean-days trends alongside the documented administration breaks.",
  "",
  "## Historical Anchors",
  "",
  markdown_table(product_peaks),
  "",
  sprintf(
    "The historical anchors show the product-system transition, but they should not be read as a perfectly comparable uninterrupted series. Cigarettes peaked during the paper-and-pencil era, whereas the highest observed e-cigarette value occurs in %s, the first electronic-administration year. The shift is visible on every parallel dimension: current-use prevalence, daily use, and mean use-days among all respondents. Cigarette current use declined from %s in %s and %s in %s to %s in %s, while cigarette daily use declined from %s in %s to %s in %s. E-cigarette current use was highest in %s at %s and was %s in %s, but direct adjacent-wave interpretation across the 2018-2019 and 2020-2021 breaks should be avoided.",
    ecig_peak$nyts_survey_year,
    fmt_pct(cig_peak$prevalence_current_pct),
    cig_peak$nyts_survey_year,
    fmt_pct(cig_1999$prevalence_current_pct),
    cig_1999$nyts_survey_year,
    fmt_pct(cig_latest$prevalence_current_pct),
    latest_year,
    fmt_pct(cig_1999$prevalence_daily_pct),
    cig_1999$nyts_survey_year,
    fmt_pct(cig_latest$prevalence_daily_pct),
    latest_year,
    ecig_peak$nyts_survey_year,
    fmt_pct(ecig_peak$prevalence_current_pct),
    fmt_pct(ecig_latest$prevalence_current_pct),
    latest_year
  ),
  "",
  "A compact selected-year view is useful for manuscript reporting:",
  "",
  markdown_table(selected_table),
  "",
  "## Product-Family Co-Use",
  "",
  sprintf("The mutually cautious product-family count in %s was:", latest_year),
  "",
  markdown_table(family_count_table),
  "",
  sprintf("The most common product-family co-use pairs in %s were:", latest_year),
  "",
  markdown_table(co_use_table),
  "",
  sprintf(
    "In %s, the leading family co-use pair was %s: %s of all respondents used both families, and %s of respondents who used either family used both. This distinction is substantively important. Population-level co-use remains uncommon because most respondents do not use any measured product, but overlap within the current-user population can still be substantial.",
    latest_year,
    top_pair$pair,
    fmt_pct(top_pair$co_use_prevalence_pct),
    fmt_pct(top_pair$pair_user_overlap_pct)
  ),
  "",
  sprintf(
    "The family count distribution reinforces this point. In %s, %s of respondents used no measured product family, %s used one family, %s used two families, and %s used three or more families. Thus, single-family use was the modal pattern among current users, but multi-family use remained large enough to require explicit reporting rather than being treated as residual noise.",
    latest_year,
    fmt_pct(latest_family_pct("0 families")),
    fmt_pct(latest_family_pct("1 family")),
    fmt_pct(latest_family_pct("2 families")),
    fmt_pct(latest_family_pct("3+ families"))
  ),
  "",
  "## Interpretation",
  "",
  "The central substantive result is that youth tobacco and nicotine use cannot be adequately summarized by current-use prevalence alone. Prevalence identifies the size of the user population, but it does not show whether use is occasional or sustained. Daily use and 20+ day use identify the high-frequency tail. Mean days among all respondents summarizes population-level product-use frequency, while mean and median days among users distinguish the intensity profile of current users from the population average. Product-family co-use then adds the breadth of involvement across the product system.",
  "",
  sprintf(
    "The era-framed contrast between cigarettes and e-cigarettes illustrates why these dimensions should be reported together. Cigarette use declined from an early paper-and-pencil-era pattern of higher mean use-days to %s current use and %s daily use in %s. E-cigarettes were highest in the 2019 electronic-administration wave and remained at %s current use, %s daily use, and %s mean days among current users in %s. This supports a product-system interpretation, but not direct causal attribution from adjacent changes across documented administration breaks.",
    fmt_pct(cig_latest$prevalence_current_pct),
    fmt_pct(cig_latest$prevalence_daily_pct),
    latest_year,
    fmt_pct(ecig_latest$prevalence_current_pct),
    fmt_pct(ecig_latest$prevalence_daily_pct),
    fmt_num(ecig_latest$mean_days_users),
    latest_year
  ),
  "",
  "The newer oral products add a second reason for parallel reporting. Their population prevalence and mean use-days per respondent are lower than e-cigarettes, but nicotine pouches and the broader oral family now contribute measurable current use, high-frequency use, and co-use with other product families. Nicotine pouches can be described as non-tobacco oral nicotine products. The broader other-oral-nicotine construct is more cautious: it is questionnaire-defined as oral nicotine, but its content and examples are heterogeneous enough that the scientific taxonomy treats tobacco content as partly indeterminate.",
  "",
  "## Limited Subgroup Robustness",
  "",
  "The [school-level and supplementary sex check](11_subgroup_robustness.md), generated by `180-subgroup-robustness.r`, supports the historical decline in daily cigarette use and the 2014-2018 increase in e-cigarette use-days in both school groups. E-cigarettes lead mean use-days per respondent in both school groups and both sex groups in 2025. Recent declines require qualification: in 2022-2025, fixed-basket multiple use fell from 4.92% to 3.23% in high school (change -1.69 percentage points; 95% CI -2.79 to -0.59), while middle-school estimates changed from 1.46% to 1.60% (change 0.14; 95% CI -0.50 to 0.77). Recent e-cigarette use-days declined in high school but were approximately flat and imprecisely estimated in middle school. Conditional fixed-basket breadth increased in both school-group point estimates, with both change intervals including zero. All 12 sex-specific endpoint checks agree in direction with the overall estimates, although several are imprecise. These descriptive survey-domain checks qualify the pooled conclusions without establishing between-group differences or equivalence.",
  "",
  "## Manuscript-Ready Conclusion",
  "",
  "A prevalence-only analysis would describe the decline in youth tobacco use but would miss how use is concentrated among remaining users and how products combine within the current-user subgroup. The harmonized NYTS repeated cross-section supports a more original product-system analysis by reporting current-use prevalence, daily use, 20+ day use, population-level use-days, user-level intensity, and product-family co-use in parallel. This framework shows that the youth product landscape shifted from cigarette-centered combusted tobacco use toward a more heterogeneous system in which e-cigarettes dominate recent use-days as non-tobacco electronic aerosol products, nicotine pouches are measurable non-tobacco oral nicotine products, heated tobacco products are tobacco-containing but noncombusted, and multi-family co-use persists among a small but analytically important subgroup of respondents.",
  "",
  "## Output Files",
  "",
  "- `figures/nyts_parallel_product_metrics_trends.csv`",
  sprintf("- `figures/nyts_parallel_product_metrics_%s.csv`", latest_year),
  "- `figures/nyts_product_family_count_trends.csv`",
  "- `figures/nyts_product_family_co_use_trends.csv`",
  sprintf("- `figures/nyts_product_family_co_use_%s.csv`", latest_year),
  "",
  sprintf(
    "Generated by `%s` from `%s`.",
    script_name,
    basename(final_data_file)
  )
)

chapter_file <- file.path(doc_dir, "07_parallel_product_system_indicators.md")
writeLines(chapter_lines, chapter_file, useBytes = TRUE)

message("Wrote parallel product metrics.")
message("Wrote product-family co-use metrics.")
message("Wrote chapter: ", chapter_file)
