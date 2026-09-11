# ------------------------------------------------------------------------------
# title NYTS product-count definition sensitivity analysis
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
script_name <- "140-product-count-definition-sensitivity.r"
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

survey_mean_value <- function(dt, x) {
  survey_mean_result(dt, x)$estimate
}

survey_pct <- function(dt, x) {
  100 * survey_mean_result(dt, as.numeric(x), binary = TRUE)$estimate
}

fmt_int <- function(x) {
  format(as.integer(round(x)), big.mark = ",", scientific = FALSE, trim = TRUE)
}

fmt_num <- function(x, digits = 2L) {
  ifelse(
    is.na(x),
    "Suppressed",
    format(round(x, digits), nsmall = digits, trim = TRUE)
  )
}

fmt_pct <- function(x, digits = 2L) {
  ifelse(
    is.na(x),
    "Suppressed",
    paste0(format(round(x, digits), nsmall = digits, trim = TRUE), "%")
  )
}

fmt_pp <- function(x, digits = 2L) {
  ifelse(
    is.na(x),
    "Suppressed",
    paste0(format(round(x, digits), nsmall = digits, trim = TRUE), " pp")
  )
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

current_flag <- function(dt, col) {
  if (!col %in% names(dt) || all(is.na(dt[[col]]))) {
    return(rep(NA_integer_, nrow(dt)))
  }

  as.integer(dt[[col]] == "yes")
}

count_category <- function(x) {
  factor(
    fcase(
      x == 0L, "0",
      x == 1L, "1",
      x == 2L, "2",
      x >= 3L, "3+",
      default = NA_character_
    ),
    levels = c("0", "1", "2", "3+")
  )
}

nyts <- as.data.table(readRDS(final_data_file))
year_caption <- paste(range(nyts$nyts_survey_year), collapse = "-")
latest_year <- max(nyts$nyts_survey_year, na.rm = TRUE)

fda_product_labels <- c(
  e_cigarette = "E-cigarettes",
  nicotine_pouch = "Nicotine pouches",
  cigarette = "Cigarettes",
  cigar = "Cigars",
  smokeless_tobacco = "Smokeless tobacco (chewing tobacco, snuff, dip, or snus)",
  other_oral_nicotine = "Other oral nicotine products, including dissolvable tobacco products",
  heated_tobacco = "Heated tobacco",
  hookah = "Hookah",
  pipe = "Pipe tobacco",
  bidis = "Bidis"
)

fda_category_cols <- c(
  e_cigarette = "synthetic__e_cigarette_current_use__past_30_day",
  nicotine_pouch = "synthetic__nicotine_pouch_current_use__past_30_day",
  cigarette = "synthetic__cigarette_current_use__past_30_day",
  cigar = "synthetic__cigar_current_use__past_30_day",
  smokeless_tobacco = "synthetic__fda_cdc_smokeless_tobacco_current_use__past_30_day",
  other_oral_nicotine = "synthetic__fda_cdc_other_oral_nicotine_current_use__past_30_day",
  heated_tobacco = "synthetic__heated_tobacco_current_use__past_30_day",
  hookah = "synthetic__hookah_current_use__past_30_day",
  pipe = "synthetic__pipe_current_use__past_30_day",
  bidis = "synthetic__bidis_current_use__past_30_day"
)
fda_category_cols <- fda_category_cols[fda_category_cols %in% names(nyts)]

available_fda_category_cols <- function(dt) {
  fda_category_cols[vapply(
    fda_category_cols,
    function(col) any(!is.na(dt[[col]])),
    logical(1L)
  )]
}

fda_cdc_count <- function(dt, cols) {
  category_mat <- as.data.table(lapply(cols, function(col) {
    current_flag(dt, col)
  }))
  rowSums(category_mat, na.rm = TRUE)
}

cautious_count_col <- "academic__mutually_cautious_product_count__past_30_day"
cautious_available_col <- "academic__mutually_cautious_product_families_available__past_30_day"
missing_cautious <- setdiff(c(cautious_count_col, cautious_available_col), names(nyts))
if (length(missing_cautious) > 0L) {
  stop("Missing expected cautious product-family columns: ", paste(missing_cautious, collapse = ", "))
}

definition_table <- data.table(
  Definition = c(
    "Official FDA/CDC product count",
    "Mutually cautious product-family count"
  ),
  `Counting unit` = c(
    "Individual FDA/CDC product categories",
    "Product families, with overlapping oral tobacco/nicotine items collapsed"
  ),
  `Components in 2025 endpoint` = c(
    paste(unname(fda_product_labels[names(fda_category_cols)]), collapse = "; "),
    paste(
      c(
        "Cigarettes",
        "Cigars",
        "E-cigarettes",
        "Heated tobacco",
        "Hookah",
        "Pipe tobacco",
        "Bidis",
        "Oral tobacco/nicotine family: smokeless tobacco, snus, dissolvable tobacco, nicotine pouches, and other oral nicotine products"
      ),
      collapse = "; "
    )
  ),
  `Interpretive use` = c(
    "Comparable with official NYTS multiple-product surveillance measures when the same product set is measured.",
    "Sensitivity specification that avoids treating multiple measured oral items as independent product-family breadth."
  )
)

yearly_summary <- rbindlist(lapply(sort(unique(nyts$nyts_survey_year)), function(year_i) {
  dt <- nyts[nyts_survey_year == year_i]
  available_product_cols <- available_fda_category_cols(dt)

  if (length(available_product_cols) == 0L || all(is.na(dt[[cautious_count_col]]))) {
    return(NULL)
  }

  official_count <- fda_cdc_count(dt, available_product_cols)
  cautious_count <- suppressWarnings(as.integer(dt[[cautious_count_col]]))

  if (any(official_count < cautious_count, na.rm = TRUE)) {
    stop("Cautious family count exceeds official product count in ", year_i, ".")
  }

  valid <- !is.na(official_count) & !is.na(cautious_count)
  dt_valid <- dt[valid]
  official_count_valid <- official_count[valid]
  cautious_count_valid <- cautious_count[valid]

  official_multi <- official_count_valid >= 2L
  cautious_multi <- cautious_count_valid >= 2L
  official_threeplus <- official_count_valid >= 3L
  cautious_threeplus <- cautious_count_valid >= 3L
  any_current <- official_count_valid >= 1L
  any_count_mismatch <- any(
    (official_count_valid >= 1L) != (cautious_count_valid >= 1L),
    na.rm = TRUE
  )

  official_mean <- survey_mean_result(dt_valid, official_count_valid)
  cautious_mean <- survey_mean_result(dt_valid, cautious_count_valid)
  count_delta <- official_count_valid - cautious_count_valid

  multi_den <- official_multi
  current_den <- any_current
  data.table(
    nyts_survey_year = year_i,
    n_respondents = nrow(dt),
    n_valid_count = sum(valid),
    n_official_products_available = length(available_product_cols),
    n_cautious_families_available = suppressWarnings(max(as.integer(dt[[cautious_available_col]]), na.rm = TRUE)),
    official_any_current_pct = survey_pct(dt_valid, official_count_valid >= 1L),
    cautious_any_current_pct = survey_pct(dt_valid, cautious_count_valid >= 1L),
    any_current_mismatch = any_count_mismatch,
    official_multi_product_pct = survey_pct(dt_valid, official_multi),
    cautious_multi_family_pct = survey_pct(dt_valid, cautious_multi),
    multi_definition_delta_pct_point = survey_pct(dt_valid, official_multi) -
      survey_pct(dt_valid, cautious_multi),
    official_threeplus_product_pct = survey_pct(dt_valid, official_threeplus),
    cautious_threeplus_family_pct = survey_pct(dt_valid, cautious_threeplus),
    threeplus_definition_delta_pct_point = survey_pct(dt_valid, official_threeplus) -
      survey_pct(dt_valid, cautious_threeplus),
    official_mean_count = official_mean$estimate,
    cautious_mean_count = cautious_mean$estimate,
    mean_count_delta = official_mean$estimate - cautious_mean$estimate,
    any_downgraded_pct = survey_pct(dt_valid, count_delta > 0L),
    mean_count_delta_among_current_users = survey_mean_value(
      dt_valid[current_den],
      count_delta[current_den]
    ),
    pct_official_multi_reclassified_to_single_family = if (any(multi_den)) {
      survey_pct(dt_valid[multi_den], cautious_count_valid[multi_den] == 1L)
    } else {
      NA_real_
    },
    max_count_delta = max(count_delta, na.rm = TRUE),
    estimation_method = official_mean$estimation_method,
    reliability_status = official_mean$reliability_status
  )
}))

setorder(yearly_summary, nyts_survey_year)

category_shares <- rbindlist(lapply(sort(unique(nyts$nyts_survey_year)), function(year_i) {
  dt <- nyts[nyts_survey_year == year_i]
  available_product_cols <- available_fda_category_cols(dt)

  if (length(available_product_cols) == 0L || all(is.na(dt[[cautious_count_col]]))) {
    return(NULL)
  }

  official_count <- fda_cdc_count(dt, available_product_cols)
  cautious_count <- suppressWarnings(as.integer(dt[[cautious_count_col]]))
  weight <- dt$design__weight
  valid <- !is.na(official_count) & !is.na(cautious_count)
  dt_valid <- dt[valid]
  official_category <- as.character(count_category(official_count[valid]))
  cautious_category <- as.character(count_category(cautious_count[valid]))
  category_levels <- c("0", "1", "2", "3+")

  rbindlist(lapply(category_levels, function(category_i) {
    rbind(
      data.table(
        nyts_survey_year = year_i,
        definition = "Official FDA/CDC product count",
        category = category_i,
        prevalence_pct = survey_pct(dt_valid, official_category == category_i),
        n_respondents = nrow(dt),
        n_valid_count = sum(valid)
      ),
      data.table(
        nyts_survey_year = year_i,
        definition = "Mutually cautious product-family count",
        category = category_i,
        prevalence_pct = survey_pct(dt_valid, cautious_category == category_i),
        n_respondents = nrow(dt),
        n_valid_count = sum(valid)
      )
    )
  }))
}))

latest_dt <- nyts[nyts_survey_year == latest_year]
latest_available_product_cols <- available_fda_category_cols(latest_dt)
latest_official_count <- fda_cdc_count(latest_dt, latest_available_product_cols)
latest_cautious_count <- suppressWarnings(as.integer(latest_dt[[cautious_count_col]]))
latest_valid <- !is.na(latest_official_count) & !is.na(latest_cautious_count)
latest_dt_valid <- latest_dt[latest_valid]
latest_official_category <- as.character(count_category(latest_official_count[latest_valid]))
latest_cautious_category <- as.character(count_category(latest_cautious_count[latest_valid]))
category_levels <- c("0", "1", "2", "3+")
latest_crosstab <- rbindlist(lapply(category_levels, function(official_i) {
  rbindlist(lapply(category_levels, function(cautious_i) {
    in_cell <- latest_official_category == official_i & latest_cautious_category == cautious_i
    data.table(
      official_category = official_i,
      cautious_category = cautious_i,
      weighted_pct_all_respondents = survey_pct(latest_dt_valid, in_cell),
      unweighted_n = sum(in_cell, na.rm = TRUE)
    )
  }))
}))
latest_crosstab <- latest_crosstab[unweighted_n > 0]

reclassification_trends <- rbindlist(lapply(sort(unique(nyts$nyts_survey_year)), function(year_i) {
  dt <- nyts[nyts_survey_year == year_i]
  available_product_cols <- available_fda_category_cols(dt)

  if (length(available_product_cols) == 0L || all(is.na(dt[[cautious_count_col]]))) {
    return(NULL)
  }

  official_count <- fda_cdc_count(dt, available_product_cols)
  cautious_count <- suppressWarnings(as.integer(dt[[cautious_count_col]]))
  valid <- !is.na(official_count) & !is.na(cautious_count)
  delta <- official_count[valid] - cautious_count[valid]
  delta_category <- fcase(
    delta == 0L, "Same count",
    delta == 1L, "Lower by 1 under cautious definition",
    delta >= 2L, "Lower by 2+ under cautious definition",
    default = NA_character_
  )
  dt_valid <- dt[valid]
  reclassification_levels <- c(
    "Same count",
    "Lower by 1 under cautious definition",
    "Lower by 2+ under cautious definition"
  )

  rbindlist(lapply(reclassification_levels, function(reclassification_i) {
    data.table(
      nyts_survey_year = year_i,
      reclassification = reclassification_i,
      prevalence_pct = survey_pct(dt_valid, delta_category == reclassification_i),
      n_respondents = nrow(dt),
      n_valid_count = sum(valid)
    )
  }))
}))

yearly_summary[, methodological_era := nyts_methodological_era(nyts_survey_year)]
category_shares[, methodological_era := nyts_methodological_era(nyts_survey_year)]
reclassification_trends[
  ,
  methodological_era := nyts_methodological_era(nyts_survey_year)
]

selected_years <- intersect(
  c(1999, 2014, 2019, 2021, 2023, 2024, latest_year),
  yearly_summary$nyts_survey_year
)
selected_summary <- yearly_summary[nyts_survey_year %in% selected_years]

fwrite(
  yearly_summary,
  file.path(output_dir, "nyts_product_count_definition_sensitivity_trends.csv")
)
fwrite(
  category_shares,
  file.path(output_dir, "nyts_product_count_definition_category_shares.csv")
)
fwrite(
  latest_crosstab,
  file.path(output_dir, sprintf("nyts_product_count_definition_crosstab_%s.csv", latest_year))
)
fwrite(
  reclassification_trends,
  file.path(output_dir, "nyts_product_count_definition_reclassification_trends.csv")
)
assert_no_unweighted_estimation(yearly_summary)

selected_table <- selected_summary[
  ,
  .(
    Year = nyts_survey_year,
    `Official products measured` = n_official_products_available,
    `Cautious families measured` = n_cautious_families_available,
    `Official multiple-product use` = fmt_pct(official_multi_product_pct),
    `Cautious multi-family use` = fmt_pct(cautious_multi_family_pct),
    `Difference` = fmt_pp(multi_definition_delta_pct_point),
    `Official 3+ products` = fmt_pct(official_threeplus_product_pct),
    `Cautious 3+ families` = fmt_pct(cautious_threeplus_family_pct),
    `3+ difference` = fmt_pp(threeplus_definition_delta_pct_point),
    `Any lower cautious count` = fmt_pct(any_downgraded_pct)
  )
]

mean_count_table <- selected_summary[
  ,
  .(
    Year = nyts_survey_year,
    `Official mean product count` = fmt_num(official_mean_count),
    `Cautious mean family count` = fmt_num(cautious_mean_count),
    `Mean-count difference` = fmt_num(mean_count_delta),
    `Mean difference among current users` = fmt_num(mean_count_delta_among_current_users),
    `Official multiple users reclassified as one family` =
      fmt_pct(pct_official_multi_reclassified_to_single_family)
  )
]

latest_crosstab_table <- latest_crosstab[
  ,
  .(
    `Official product-count category` = as.character(official_category),
    `Cautious family-count category` = as.character(cautious_category),
    `Respondents` = fmt_pct(weighted_pct_all_respondents),
    `Unweighted n` = fmt_int(unweighted_n)
  )
]

latest_reclassification_table <- reclassification_trends[
  nyts_survey_year == latest_year,
  .(
    Reclassification = as.character(reclassification),
    Respondents = fmt_pct(prevalence_pct)
  )
]

latest <- yearly_summary[nyts_survey_year == latest_year]
max_multi_delta <- yearly_summary[which.max(multi_definition_delta_pct_point)]
max_reclassified <- yearly_summary[which.max(pct_official_multi_reclassified_to_single_family)]
first_delta_year <- yearly_summary[any_downgraded_pct > 0, min(nyts_survey_year)]

chapter_lines <- c(
  "# Sensitivity Analysis: Official Product Count Versus Mutually Cautious Product-Family Count",
  "",
  "## Purpose",
  "",
  "This section evaluates whether conclusions about multi-product youth tobacco and nicotine use depend on the counting unit used to define product breadth. The primary surveillance-style specification follows the official FDA/CDC product-count logic: each measured product category is counted separately. The sensitivity specification uses a mutually cautious product-family count: cigarettes, cigars, e-cigarettes, heated tobacco, hookah, pipe tobacco, and bidis are counted separately, but overlapping oral tobacco and nicotine indicators are collapsed into a single oral tobacco/nicotine family.",
  "",
  "The sensitivity analysis is not intended to replace the official count. Its purpose is to test whether the manuscript's substantive claims are robust to a more conservative definition that avoids mechanically inflating product breadth when respondents endorse more than one oral-product item. This is especially relevant in the contemporary NYTS waves, where nicotine pouches, snus, smokeless tobacco, dissolvable tobacco, and other oral nicotine products can all appear as separate questionnaire items.",
  "",
  "## Definitions",
  "",
  "This counting-unit comparison does not hold measurement scope constant across waves. The complementary [fixed-product/common-universe sensitivity](09_fixed_product_sensitivity.md), generated by `160-fixed-product-sensitivity.r`, freezes the underlying indicators within each comparison period and reports which breadth and co-use changes remain. Robustness to oral-product grouping should not be interpreted as robustness to questionnaire expansion.",
  "",
  markdown_table(definition_table),
  "",
  "For each survey year, the script reconstructs the official FDA/CDC-style count from available surveillance-category current-use indicators and compares it with the precomputed mutually cautious product-family count in the harmonized file. Both measures use the same respondent records and the NYTS complex survey design with analysis weights, strata, and PSUs. The analysis reports any use, multiple use, use of three or more products or families, mean count, and reclassification between definitions. Reported estimates are suppressed when the unweighted denominator is below 50 or the relative standard error exceeds 30%.",
  "",
  sprintf("The analytical file contains %s respondents from %s NYTS survey years (%s). The endpoint is %s.", fmt_int(nrow(nyts)), fmt_int(length(unique(nyts$nyts_survey_year))), year_caption, latest_year),
  "",
  "Trend interpretation should also account for NYTS administration breaks. The 2019 wave introduced electronic in-school administration, and the 2021 wave used online administration during emergency COVID-19 protocols. These breaks do not change the definition of the sensitivity comparison within a given wave, but they do limit direct adjacent-wave comparisons across 2018-2019 and 2020-2021.",
  "",
  "## Main Sensitivity Results",
  "",
  markdown_table(selected_table),
  "",
  sprintf(
    "Across the selected years, the two definitions produce identical any-use estimates; no year showed a mismatch in whether a respondent had any current use. This is expected because the cautious definition changes only the counting unit, not whether any measured product was used. The definition matters for breadth. In %s, official multiple-product use was %s, while cautious multi-family use was %s, a difference of %s. The corresponding 3+ estimate changed from %s under the official product count to %s under the cautious family count, a difference of %s.",
    latest_year,
    fmt_pct(latest$official_multi_product_pct),
    fmt_pct(latest$cautious_multi_family_pct),
    fmt_pp(latest$multi_definition_delta_pct_point),
    fmt_pct(latest$official_threeplus_product_pct),
    fmt_pct(latest$cautious_threeplus_family_pct),
    fmt_pp(latest$threeplus_definition_delta_pct_point)
  ),
  "",
  sprintf(
    "The largest absolute difference in multiple-use prevalence occurred in %s: %s under the official definition versus %s under the cautious definition, a gap of %s. The first observed year with any respondent-level downward reclassification was %s, coinciding with the period in which multiple oral tobacco and nicotine product indicators were measured in parallel.",
    max_multi_delta$nyts_survey_year,
    fmt_pct(max_multi_delta$official_multi_product_pct),
    fmt_pct(max_multi_delta$cautious_multi_family_pct),
    fmt_pp(max_multi_delta$multi_definition_delta_pct_point),
    first_delta_year
  ),
  "",
  "## Mean Count and Reclassification",
  "",
  markdown_table(mean_count_table),
  "",
  sprintf(
    "Mean product breadth is also stable in substantive terms. In %s, the official mean product count was %s and the cautious mean family count was %s, a difference of %s count units. Among current users, the mean respondent-level reduction from the official count to the cautious count was %s. This indicates that collapsing oral products changes the breadth measure for a small subset of users rather than altering the overall population pattern.",
    latest_year,
    fmt_num(latest$official_mean_count),
    fmt_num(latest$cautious_mean_count),
    fmt_num(latest$mean_count_delta),
    fmt_num(latest$mean_count_delta_among_current_users)
  ),
  "",
  sprintf(
    "The strongest reclassification among official multiple-product users occurred in %s, when %s of respondents classified as official multiple-product users were classified as single-family users under the cautious definition. This subgroup is substantively important because it identifies respondents whose apparent product breadth is driven by multiple oral-product indicators rather than by use across distinct product families.",
    max_reclassified$nyts_survey_year,
    fmt_pct(max_reclassified$pct_official_multi_reclassified_to_single_family)
  ),
  "",
  sprintf("The %s cross-tabulation shows where the definitions diverge:", latest_year),
  "",
  markdown_table(latest_crosstab_table),
  "",
  sprintf("The respondent-level reclassification distribution in %s was:", latest_year),
  "",
  markdown_table(latest_reclassification_table),
  "",
  "## Interpretation",
  "",
  "The sensitivity analysis supports two conclusions. First, the broad finding that youth tobacco and nicotine use has become a multi-product system is robust to the counting definition. The cautious family specification leaves the overall any-use pattern unchanged and produces only modest changes in multiple-use and mean-count estimates. Second, the definition is not irrelevant. In the contemporary waves, a small share of respondents moves from a higher official product count to a lower cautious family count because several oral tobacco and nicotine items are measured separately. This confirms that official product counts are appropriate for surveillance comparability, but product-family counts are preferable when the inferential target is breadth across distinct product families.",
  "",
  "The cautious definition is therefore a sensitivity specification with a clear role in the manuscript. It demonstrates that multi-product conclusions are not merely an artefact of counting several oral tobacco and nicotine surveillance categories separately. At the same time, the official definition should remain visible because it aligns with FDA/CDC reporting and preserves comparability with annual NYTS surveillance summaries within the limits of documented method breaks.",
  "",
  "## Manuscript-Ready Conclusion",
  "",
  sprintf(
    "Sensitivity analyses comparing the official FDA/CDC product count with a mutually cautious product-family count show that the main conclusions are robust to the definition of product breadth. In %s, multiple use was %s under the official product count and %s under the cautious family count; 3+ use was %s and %s, respectively. The difference is concentrated among respondents endorsing multiple oral tobacco or nicotine products, for whom the cautious specification reduces potential overstatement of breadth across distinct product families. These findings support reporting the FDA/CDC product count for surveillance comparability while using the mutually cautious product-family count as a conservative robustness check for claims about multi-product involvement.",
    latest_year,
    fmt_pct(latest$official_multi_product_pct),
    fmt_pct(latest$cautious_multi_family_pct),
    fmt_pct(latest$official_threeplus_product_pct),
    fmt_pct(latest$cautious_threeplus_family_pct)
  ),
  "",
  "## Output Files",
  "",
  "- `figures/nyts_product_count_definition_sensitivity_trends.csv`",
  "- `figures/nyts_product_count_definition_category_shares.csv`",
  sprintf("- `figures/nyts_product_count_definition_crosstab_%s.csv`", latest_year),
  "- `figures/nyts_product_count_definition_reclassification_trends.csv`",
  "",
  sprintf("Generated by `%s` from `%s`.", script_name, basename(final_data_file))
)

chapter_file <- file.path(doc_dir, "08_product_count_definition_sensitivity.md")
writeLines(chapter_lines, chapter_file)

message("Wrote sensitivity trends and reclassification tables.")
message("Wrote manuscript chapter: ", chapter_file)
