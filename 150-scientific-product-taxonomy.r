# ------------------------------------------------------------------------------
# title NYTS scientific product taxonomy chapter
# Created by: Tomasz Jerzynski
# Date: 2026-09-10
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
script_name <- "150-scientific-product-taxonomy.r"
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
taxonomy_file <- file.path(output_dir, "nyts_scientific_product_taxonomy.csv")
if (!file.exists(taxonomy_file)) {
  stop("Missing scientific taxonomy file. Run 060-build-final-crosssection.r first.")
}

fmt_int <- function(x) {
  format(as.integer(round(x)), big.mark = ",", scientific = FALSE, trim = TRUE)
}

fmt_pct <- function(x, digits = 2L) {
  ifelse(
    is.na(x),
    NA_character_,
    paste0(format(round(x, digits), nsmall = digits, trim = TRUE), "%")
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

nyts <- as.data.table(readRDS(final_data_file))
taxonomy <- fread(taxonomy_file)
year_caption <- paste(range(nyts$nyts_survey_year), collapse = "-")
latest_year <- max(nyts$nyts_survey_year, na.rm = TRUE)

indicator_lookup <- data.table(
  column_name = c(
    "academic__any_tobacco_containing_product_current_use__past_30_day",
    "academic__any_combusted_tobacco_product_current_use__past_30_day",
    "academic__any_noncombusted_tobacco_product_current_use__past_30_day",
    "academic__any_non_tobacco_confirmed_nicotine_product_current_use__past_30_day",
    "academic__any_non_tobacco_product_current_use__past_30_day",
    "academic__any_content_indeterminate_oral_nicotine_product_current_use__past_30_day",
    "academic__any_oral_product_current_use__past_30_day",
    "academic__any_inhaled_noncombusted_aerosol_product_current_use__past_30_day",
    "synthetic__any_non_tobacco_nicotine_product_current_use__past_30_day",
    "synthetic__any_fda_cdc_tobacco_product_current_use__past_30_day"
  ),
  indicator = c(
    "Any tobacco-containing product",
    "Any combusted tobacco product",
    "Any noncombusted tobacco product",
    "Any confirmed non-tobacco nicotine product",
    "Any non-tobacco product",
    "Any content-indeterminate oral nicotine product",
    "Any oral product",
    "Any inhaled noncombusted aerosol product",
    "Any non-tobacco nicotine or indeterminate oral nicotine product",
    "Any FDA/CDC statutory-surveillance tobacco product"
  ),
  axis = c(
    "Tobacco content",
    "Combustion/delivery",
    "Combustion/delivery",
    "Tobacco content and nicotine confirmation",
    "Tobacco content",
    "Tobacco content and nicotine confirmation",
    "Delivery route",
    "Delivery route",
    "Legacy/current composite",
    "Parallel validation/surveillance"
  ),
  interpretation = c(
    "Strict scientific tobacco-content composite; excludes e-cigarettes, nicotine pouches, and indeterminate oral nicotine products.",
    "Combusted tobacco products only.",
    "Tobacco-containing products not classified as combusted, including heated tobacco products and oral tobacco products.",
    "Non-tobacco products with nicotine confirmed by the questionnaire product wording; currently nicotine pouches.",
    "Non-tobacco products regardless of whether the current-use item confirms nicotine content; currently e-cigarettes and nicotine pouches.",
    "Broad oral nicotine construct with heterogeneous content/examples, retained as indeterminate rather than forced into tobacco or non-tobacco status.",
    "All oral products, regardless of tobacco content certainty.",
    "E-cigarettes and heated tobacco products as noncombusted aerosol-delivery products.",
    "Backward-compatible composite for explicit non-tobacco nicotine plus indeterminate oral nicotine; excludes e-cigarettes unless a nicotine-specific e-cigarette construct is added.",
    "FDA/CDC surveillance benchmark composite; intentionally parallel to, not determinative of, scientific terminology."
  )
)
indicator_lookup <- indicator_lookup[column_name %in% names(nyts)]

indicator_trends <- rbindlist(lapply(seq_len(nrow(indicator_lookup)), function(i) {
  col <- indicator_lookup$column_name[i]
  label <- indicator_lookup$indicator[i]
  axis_i <- indicator_lookup$axis[i]

  rbindlist(lapply(sort(unique(nyts$nyts_survey_year)), function(year_i) {
    dt <- nyts[nyts_survey_year == year_i]
    value <- dt[[col]]

    if (all(is.na(value))) {
      return(NULL)
    }

    result <- survey_mean_result(dt, as.numeric(value == "yes"), binary = TRUE)
    as.data.table(c(
      list(
        nyts_survey_year = year_i,
        column_name = col,
        indicator = label,
        axis = axis_i
      ),
      survey_result_columns(result, "prevalence", pct = TRUE),
      list(
        n_respondents = nrow(dt),
        estimation_method = result$estimation_method
      )
    ))
  }))
}))

setorder(indicator_trends, indicator, nyts_survey_year)
latest_indicators <- indicator_trends[nyts_survey_year == latest_year]
latest_indicators <- latest_indicators[match(indicator_lookup$indicator, indicator)]

fwrite(
  indicator_trends,
  file.path(output_dir, "nyts_scientific_taxonomy_indicator_trends.csv")
)
fwrite(
  latest_indicators,
  file.path(output_dir, sprintf("nyts_scientific_taxonomy_indicators_%s.csv", latest_year))
)
assert_no_unweighted_estimation(indicator_trends)

taxonomy_table <- taxonomy[
  ,
  .(
    Product = product_label,
    `Tobacco content` = tobacco_content,
    `Nicotine status` = nicotine_content,
    `Delivery route` = delivery_route,
    `Combustion status` = combustion_status,
    `Scientific family` = scientific_product_family,
    `FDA/CDC category` = fda_cdc_surveillance_category
  )
]

indicator_table <- indicator_lookup[
  ,
  .(
    Indicator = indicator,
    Axis = axis,
    `Final-file column` = column_name,
    Interpretation = interpretation
  )
]

latest_indicator_table <- latest_indicators[
  ,
  .(
    Indicator = indicator,
    Axis = axis,
    `Respondents in 2025` = fmt_pct(prevalence_pct),
    `Unweighted denominator` = fmt_int(n_respondents)
  )
]

notes_table <- taxonomy[
  ,
  .(
    Product = product_label,
    `Scientific note` = scientific_note
  )
]

strict_tobacco_2025 <- latest_indicators[
  indicator == "Any tobacco-containing product",
  prevalence_pct
]
combusted_2025 <- latest_indicators[
  indicator == "Any combusted tobacco product",
  prevalence_pct
]
noncombusted_tobacco_2025 <- latest_indicators[
  indicator == "Any noncombusted tobacco product",
  prevalence_pct
]
confirmed_non_tobacco_nicotine_2025 <- latest_indicators[
  indicator == "Any confirmed non-tobacco nicotine product",
  prevalence_pct
]
non_tobacco_product_2025 <- latest_indicators[
  indicator == "Any non-tobacco product",
  prevalence_pct
]
indeterminate_oral_2025 <- latest_indicators[
  indicator == "Any content-indeterminate oral nicotine product",
  prevalence_pct
]
fda_cdc_2025 <- latest_indicators[
  indicator == "Any FDA/CDC statutory-surveillance tobacco product",
  prevalence_pct
]

chapter_lines <- c(
  "# Scientific Product Taxonomy for the Harmonized NYTS Repeated Cross-Section",
  "",
  "## Purpose",
  "",
  "This section defines the scientific product taxonomy used in the harmonized NYTS repeated cross-section. The taxonomy is separated from the FDA/CDC statutory-surveillance composite. FDA/CDC categories remain essential for benchmark validation and comparability with official surveillance releases, but they do not determine the scientific terminology used in manuscript interpretation.",
  "",
  "The taxonomy is organized along two primary dimensions: tobacco content and combustion/delivery. This separation prevents common category errors. Heated tobacco products are tobacco-containing but noncombusted. Nicotine pouches are non-tobacco oral nicotine products. E-cigarettes are non-tobacco electronic aerosol products, but the product-level current-use item does not by itself confirm that the respondent used nicotine-containing e-liquid. The broad other-oral-nicotine construct is kept partly indeterminate because questionnaire wording and examples can be heterogeneous.",
  "",
  "## Product-Level Taxonomy",
  "",
  markdown_table(taxonomy_table),
  "",
  "## Derived Scientific Indicators",
  "",
  markdown_table(indicator_table),
  "",
  sprintf("## Scientific Indicator Estimates in %s", latest_year),
  "",
  markdown_table(latest_indicator_table),
  "",
  sprintf(
    "In %s, the strict tobacco-content composite estimated %s current use of tobacco-containing products. Within that composite, %s used combusted tobacco products and %s used noncombusted tobacco products. The FDA/CDC statutory-surveillance composite was higher at %s because it intentionally includes products that the scientific taxonomy does not classify as tobacco-containing, including e-cigarettes and nicotine pouches.",
    latest_year,
    fmt_pct(strict_tobacco_2025),
    fmt_pct(combusted_2025),
    fmt_pct(noncombusted_tobacco_2025),
    fmt_pct(fda_cdc_2025)
  ),
  "",
  sprintf(
    "The confirmed non-tobacco nicotine indicator estimated %s in %s and is currently driven by nicotine pouches. The broader non-tobacco product indicator estimated %s because it also includes e-cigarettes as non-tobacco electronic aerosol products. This broader indicator should not be described as confirmed nicotine-containing e-cigarette use unless a nicotine-specific e-cigarette construct is added from questionnaire items that directly identify nicotine-containing vaping.",
    fmt_pct(confirmed_non_tobacco_nicotine_2025),
    latest_year,
    fmt_pct(non_tobacco_product_2025)
  ),
  "",
  sprintf(
    "The content-indeterminate oral nicotine indicator estimated %s in %s. It is retained separately because forcing this construct into either a tobacco-containing or non-tobacco category would overstate what the harmonized questionnaire construct can prove.",
    fmt_pct(indeterminate_oral_2025),
    latest_year
  ),
  "",
  "## Product-Specific Notes",
  "",
  markdown_table(notes_table),
  "",
  "## Manuscript-Ready Wording",
  "",
  "The manuscript should distinguish three parallel layers. First, product-specific NYTS measures should be described using the questionnaire-defined product name. Second, scientific composites should be based on tobacco content and combustion/delivery: tobacco-containing products, combusted tobacco products, noncombusted tobacco products, non-tobacco products, confirmed non-tobacco nicotine products, oral products, and noncombusted aerosol products. Third, FDA/CDC composites should be reported as statutory-surveillance or benchmark composites, not as the source of scientific classification.",
  "",
  "A concise phrasing for the methods section is:",
  "",
  "> We classified harmonized NYTS product constructs using a scientific taxonomy defined by tobacco content and combustion/delivery. Combusted tobacco products included cigarettes, cigars, hookah or waterpipe tobacco, pipe tobacco, and bidis. Noncombusted tobacco products included smokeless tobacco, snus, dissolvable tobacco products, and heated tobacco products. Nicotine pouches were classified as non-tobacco oral nicotine products. E-cigarettes were classified as non-tobacco electronic aerosol products; they were not described as confirmed nicotine-containing products unless the underlying questionnaire item specifically established nicotine content. The broad other-oral-nicotine construct was retained as content-indeterminate. FDA/CDC tobacco-product composites were used separately for surveillance comparability and benchmark validation.",
  "",
  "## Output Files",
  "",
  "- `figures/nyts_scientific_product_taxonomy.csv`",
  "- `figures/nyts_scientific_taxonomy_indicator_trends.csv`",
  sprintf("- `figures/nyts_scientific_taxonomy_indicators_%s.csv`", latest_year),
  "",
  sprintf(
    "Generated by `%s` from `%s` and `figures/nyts_scientific_product_taxonomy.csv`.",
    script_name,
    basename(final_data_file)
  )
)

chapter_file <- file.path(doc_dir, "03_scientific_product_taxonomy.md")
writeLines(chapter_lines, chapter_file, useBytes = TRUE)

message("Wrote taxonomy indicator trends.")
message("Wrote chapter: ", chapter_file)
