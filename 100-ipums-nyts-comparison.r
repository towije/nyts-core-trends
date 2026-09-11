# ------------------------------------------------------------------------------
# title IPUMS NYTS comparison chapter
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
script_name <- "100-ipums-nyts-comparison.r"
metadata_dir <- file.path(root_dir, "metadata")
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

extract_start_year <- function(path) {
  as.integer(sub("^nyts_([0-9]{4})_[0-9]{4}_crosssection\\.rds$", "\\1", basename(path)))
}

extract_end_year <- function(path) {
  as.integer(sub("^nyts_[0-9]{4}_([0-9]{4})_crosssection\\.rds$", "\\1", basename(path)))
}

final_data_file <- final_data_files[which.max(extract_end_year(final_data_files))]

required_metadata <- c(
  file.path(metadata_dir, "nyts_final_year_summary.csv"),
  file.path(metadata_dir, "nyts_final_column_dictionary.csv"),
  file.path(metadata_dir, "nyts_harmonized_yearly_log.csv"),
  file.path(metadata_dir, "harmonization", "v0.1.0", "concepts.csv"),
  file.path(metadata_dir, "harmonization", "v0.1.0", "variable_crosswalk.csv"),
  file.path(metadata_dir, "harmonization", "v0.1.0", "value_crosswalk.csv")
)
missing_metadata <- required_metadata[!file.exists(required_metadata)]
if (length(missing_metadata) > 0L) {
  stop("Missing required metadata file(s): ", paste(missing_metadata, collapse = ", "))
}

fmt_int <- function(x) {
  format(as.integer(x), big.mark = ",", scientific = FALSE, trim = TRUE)
}

fmt_pct <- function(x, digits = 1L) {
  paste0(format(round(x, digits), nsmall = digits, trim = TRUE), "%")
}

fmt_years <- function(x) {
  paste(sort(unique(as.integer(x))), collapse = ", ")
}

parse_years <- function(x) {
  if (is.na(x) || !nzchar(x)) {
    return(integer())
  }
  as.integer(trimws(unlist(strsplit(x, "\\|"))))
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

pretty_product <- function(x) {
  labels <- c(
    e_cigarette = "E-cigarettes",
    nicotine_pouch = "Nicotine pouches",
    oral_nicotine = "Other oral nicotine",
    heated_tobacco = "Heated tobacco products",
    smokeless = "Smokeless tobacco",
    cigar = "Cigars",
    cigarette = "Cigarettes",
    hookah = "Hookah",
    pipe = "Pipe tobacco",
    bidis = "Bidis",
    snus = "Snus",
    dissolvable = "Dissolvable tobacco"
  )
  mapped <- unname(labels[x])

  out <- gsub("_", " ", x)
  out <- tools::toTitleCase(out)
  out[!is.na(mapped)] <- mapped[!is.na(mapped)]
  out
}

pretty_measure <- function(x) {
  out <- gsub("_", " ", x)
  out <- gsub("past 30 day frequency", "past-30-day frequency", out)
  out <- gsub("current use", "current use", out)
  out <- gsub("ever use", "ever use", out)
  out <- gsub("age first use", "age at first use", out)
  out <- gsub("lifetime frequency", "lifetime frequency", out)
  out <- gsub("quantity per use day", "quantity per use day", out)
  out <- gsub("use frequency days", "frequency-days index", out)
  tools::toTitleCase(out)
}

identify_product <- function(column_name, product_ids) {
  hits <- product_ids[vapply(
    product_ids,
    function(product_i) {
      startsWith(column_name, paste0(product_i, "__")) ||
        startsWith(column_name, paste0("synthetic__", product_i, "_"))
    },
    logical(1L)
  )]
  if (length(hits) == 0L) {
    return(NA_character_)
  }
  hits[which.max(nchar(hits))]
}

extract_measure <- function(column_name, product_id) {
  if (startsWith(column_name, "synthetic__")) {
    out <- sub(paste0("^synthetic__", product_id, "_"), "", column_name)
    out <- sub("__past_30_day$", "", out)
    return(out)
  }

  parts <- strsplit(column_name, "__", fixed = TRUE)[[1L]]
  if (length(parts) >= 2L) {
    return(parts[2L])
  }
  NA_character_
}

year_summary <- fread(file.path(metadata_dir, "nyts_final_year_summary.csv"))
column_dictionary <- fread(file.path(metadata_dir, "nyts_final_column_dictionary.csv"))
harmonized_log <- fread(file.path(metadata_dir, "nyts_harmonized_yearly_log.csv"))
concepts <- fread(file.path(metadata_dir, "harmonization", "v0.1.0", "concepts.csv"))
variable_crosswalk <- fread(file.path(metadata_dir, "harmonization", "v0.1.0", "variable_crosswalk.csv"))
value_crosswalk <- fread(file.path(metadata_dir, "harmonization", "v0.1.0", "value_crosswalk.csv"))

nyts <- as.data.table(readRDS(final_data_file))

ipums_years <- c(1999, 2000, 2002, 2004, 2006, 2009, 2011, 2012, 2013, 2014)
local_years <- sort(unique(year_summary$nyts_survey_year))
post_ipums_years <- local_years[local_years > max(ipums_years)]

total_records <- nrow(nyts)
overlap_records <- year_summary[nyts_survey_year %in% ipums_years, sum(n_rows)]
post_ipums_records <- year_summary[nyts_survey_year %in% post_ipums_years, sum(n_rows)]

source_variable_years <- unique(variable_crosswalk[, .(year, raw_name)])
audit_artifacts <- data.table(
  artifact = c(
    "source variable inventory",
    "value-label inventory",
    "candidate concept table",
    "versioned variable crosswalk",
    "versioned value crosswalk",
    "yearly harmonization log",
    "source-variable downgrade log",
    "final column dictionary"
  ),
  file = c(
    "metadata/nyts_variable_metadata.csv",
    "metadata/nyts_value_labels.csv",
    "metadata/nyts_candidate_variables.csv",
    "metadata/harmonization/v0.1.0/variable_crosswalk.csv",
    "metadata/harmonization/v0.1.0/value_crosswalk.csv",
    "metadata/nyts_harmonized_yearly_log.csv",
    "metadata/nyts_harmonized_downgrade_log.csv",
    "metadata/nyts_final_column_dictionary.csv"
  )
)
audit_artifacts[, present := file.exists(file.path(root_dir, file))]

scope_comparison <- data.table(
  Dimension = c(
    "Survey coverage",
    "Respondent records in the present file",
    "Temporal extension beyond IPUMS NYTS",
    "Analytical endpoint",
    "Harmonization target",
    "Contemporary nicotine products",
    "Audit trail"
  ),
  `IPUMS NYTS` = c(
    "Single harmonized file spanning 1999-2014.",
    "Not recalculated here; the present comparison uses IPUMS documentation as the external scope reference.",
    "None beyond 2014 in Version 1.0.",
    "Available public-use microdata as of September 2016.",
    "General all-variable harmonization with consistent names and codes across the 1999-2014 public-use files.",
    "Captures only products present in questionnaires through 2014, including early e-cigarette measures.",
    "Codebook-level comparability documentation."
  ),
  `Present harmonized NYTS file` = c(
    sprintf(
      "%s survey waves: %s.",
      fmt_int(length(local_years)),
      fmt_years(local_years)
    ),
    sprintf(
      "%s records and %s columns.",
      fmt_int(total_records),
      fmt_int(ncol(nyts))
    ),
    sprintf(
      "%s additional public-use survey waves after 2014: %s; %s records (%s of the present file).",
      fmt_int(length(post_ipums_years)),
      fmt_years(post_ipums_years),
      fmt_int(post_ipums_records),
      fmt_pct(100 * post_ipums_records / total_records)
    ),
    sprintf(
      "Extends the repeated cross-section through %s.",
      max(local_years)
    ),
    sprintf(
      "%s harmonized analytical columns, including product-use constructs, survey design variables, respondent variables, and synthetic indicators.",
      fmt_int(nrow(column_dictionary))
    ),
    "Retains e-cigarette measures through 2025 and adds post-2014 constructs for heated tobacco products, nicotine pouches, and other oral nicotine products.",
    sprintf(
      "%s machine-readable audit artifacts are present, including source inventories, value labels, crosswalks, yearly logs, downgrade logs, and a final column dictionary.",
      fmt_int(sum(audit_artifacts$present))
    )
  ),
  `Original contribution` = c(
    "The project covers the IPUMS period and adds the contemporary NYTS period, with documented method breaks flagged separately.",
    "The post-IPUMS period is large enough to support contemporary trend analyses, interpreted within methodological eras rather than as an uninterrupted adjacent-wave series.",
    "The extension covers the main period in which e-cigarettes, heated tobacco, nicotine pouches, and other oral nicotine became central surveillance categories.",
    "The endpoint aligns the harmonized file with the latest local public-use data available in this project.",
    "The file is optimized for article-ready surveillance analyses rather than only data dissemination.",
    "The product system is not frozen at the cigarette-centered 1999-2014 instrument.",
    "Harmonization decisions can be inspected, versioned, and rerun from metadata."
  )
)

current_product_cols <- column_dictionary[
  grepl("^synthetic__.*_current_use__past_30_day$", column_name) &
    !grepl("^synthetic__any_", column_name) &
    !grepl("^synthetic__fda_cdc_", column_name)
]
current_product_cols[, product_id := sub("^synthetic__", "", column_name)]
current_product_cols[, product_id := sub("_current_use__past_30_day$", "", product_id)]
current_product_cols[, available_year_list := lapply(available_years, parse_years)]

products_at_year <- function(year_i) {
  current_product_cols[
    vapply(available_year_list, function(x) year_i %in% x, logical(1L)),
    pretty_product(product_id)
  ]
}

product_endpoint_comparison <- data.table(
  Endpoint = c("2014 endpoint", "2025 endpoint"),
  `Available product-level current-use indicators` = c(
    paste(products_at_year(2014), collapse = ", "),
    paste(products_at_year(2025), collapse = ", ")
  )
)
product_endpoint_comparison[
  ,
  `Number of product indicators` :=
    lengths(strsplit(`Available product-level current-use indicators`, ", "))
]
setcolorder(
  product_endpoint_comparison,
  c("Endpoint", "Number of product indicators", "Available product-level current-use indicators")
)

contemporary_product_ids <- c("e_cigarette", "heated_tobacco", "nicotine_pouch", "oral_nicotine")
contemporary_columns <- column_dictionary[
  column_category %in% c("harmonized_concept", "synthetic_index")
]
contemporary_columns[
  ,
  product_id := vapply(
    column_name,
    identify_product,
    character(1L),
    product_ids = contemporary_product_ids
  )
]
contemporary_columns <- contemporary_columns[!is.na(product_id)]
contemporary_columns[, available_year_list := lapply(available_years, parse_years)]
contemporary_columns[
  ,
  measure_label := mapply(extract_measure, column_name, product_id, USE.NAMES = FALSE)
]

contemporary_summary <- contemporary_columns[
  ,
  .(
    `First available year` = min(unlist(available_year_list)),
    `Last available year` = max(unlist(available_year_list)),
    `Number of final columns` = .N,
    `Measures represented` = paste(sort(unique(pretty_measure(measure_label))), collapse = "; ")
  ),
  by = .(`Product construct` = pretty_product(product_id))
][order(`First available year`, `Product construct`)]

coverage_summary <- data.table(
  Metric = c(
    "IPUMS reference waves",
    "Present-file waves",
    "Additional post-2014 waves",
    "Records in IPUMS-period years within present file",
    "Records in post-IPUMS years within present file",
    "Final columns",
    "Selected source-variable-year mappings",
    "Value-level crosswalk rows",
    "Candidate core product concepts"
  ),
  Value = c(
    fmt_int(length(ipums_years)),
    fmt_int(length(local_years)),
    fmt_int(length(post_ipums_years)),
    fmt_int(overlap_records),
    fmt_int(post_ipums_records),
    fmt_int(ncol(nyts)),
    fmt_int(nrow(source_variable_years)),
    fmt_int(nrow(value_crosswalk)),
    fmt_int(uniqueN(concepts[concept_status == "candidate_core_product", concept_id]))
  )
)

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

fwrite(scope_comparison, file.path(output_dir, "nyts_ipums_scope_comparison.csv"))
fwrite(contemporary_summary, file.path(output_dir, "nyts_post_ipums_contemporary_constructs.csv"))
fwrite(product_endpoint_comparison, file.path(output_dir, "nyts_2014_2025_product_indicator_comparison.csv"))
fwrite(coverage_summary, file.path(output_dir, "nyts_ipums_comparison_metrics.csv"))

chapter_lines <- c(
  "# Comparison with IPUMS NYTS: Scope, Extension, and Original Contribution",
  "",
  "## Rationale",
  "",
  "IPUMS NYTS is the most direct prior harmonization benchmark for this project. The IPUMS release combined the available public-use National Youth Tobacco Survey microdata into a single harmonized file spanning 1999-2014, with variables renamed and coded consistently across survey years and with codebook documentation of comparability issues. That contribution established the feasibility and value of harmonizing NYTS as a repeated cross-section. The present project is therefore not original simply because it harmonizes NYTS data; its original contribution is that it extends the harmonized design beyond the IPUMS endpoint and adapts the analytical file to the contemporary nicotine product system.",
  "",
  "The comparison below treats IPUMS NYTS as a documented external reference rather than as a reprocessed input dataset. This is appropriate because the aim is to define the incremental contribution of the present harmonization pipeline: temporal coverage, product coverage, analytical constructs, and auditability.",
  "",
  "Comparability is a separate interpretive constraint. Extending the file through 2025 does not mean that every adjacent survey wave should be interpreted as perfectly comparable. In particular, CDC documented a 2019 shift to electronic administration and cautioned that 2021 COVID-era online administration prevents direct comparison with previous NYTS years.",
  "",
  "## Direct Scope Comparison",
  "",
  markdown_table(scope_comparison),
  "",
  paste0(
    "The key difference is temporal. IPUMS NYTS stops at 2014, whereas the present repeated cross-section runs from ",
    sprintf(
    "%s through %s and includes %s additional public-use NYTS waves after the IPUMS endpoint. These post-2014 waves contribute %s records, or %s of the present analytical file. The extension is not a marginal update: it adds the period in which youth nicotine surveillance shifted from a cigarette-centered product landscape toward e-cigarettes, heated tobacco products, nicotine pouches, and other oral nicotine products. The added years should be interpreted with explicit attention to documented administration breaks.",
    min(local_years),
    max(local_years),
    fmt_int(length(post_ipums_years)),
    fmt_int(post_ipums_records),
    fmt_pct(100 * post_ipums_records / total_records)
    )
  ),
  "",
  "## Methodological Era Breaks",
  "",
  "The long-run series is therefore best used as a harmonized repeated cross-section with marked eras, not as a single uninterrupted trend line. The two most important administration breaks for manuscript interpretation are:",
  "",
  markdown_table(method_break_table),
  "",
  "## Product-System Extension",
  "",
  "A 2014 endpoint necessarily limits the observable product system. In the present file, the number and composition of product-level current-use indicators differ sharply between the IPUMS endpoint year and the 2025 endpoint:",
  "",
  markdown_table(product_endpoint_comparison),
  "",
  "This change is substantively important. In 2014, the harmonized current-use system available in the present file is still dominated by legacy tobacco products plus early e-cigarette measurement. By 2025, the analytical file contains current-use indicators for a broader product system that includes newer noncombustible and oral nicotine categories. This allows article-level analyses to examine whether declines in cigarette smoking coincided with substitution, diversification, or concentration across other nicotine products.",
  "",
  "The main contemporary constructs added or extended beyond the IPUMS endpoint are:",
  "",
  markdown_table(contemporary_summary),
  "",
  "E-cigarettes illustrate the value of the extension most clearly. IPUMS includes only the earliest NYTS e-cigarette years available by 2014, before later high-prevalence electronic-administration-era waves could be observed. The present file carries e-cigarette constructs through 2025 and adds frequency-days and current-use indicators that support prevalence, daily-use, intensity, and multi-product analyses. Heated tobacco products, nicotine pouches, and other oral nicotine products are necessarily absent from a 1999-2014 harmonized endpoint because their NYTS measurement occurs later; in the present file they become explicit harmonized constructs rather than residual or unclassified categories.",
  "",
  "## Auditability and Reproducibility",
  "",
  "The present contribution is also procedural. IPUMS provides a harmonized file and codebook-level comparability documentation. The present workflow instead exposes harmonization decisions as machine-readable intermediate artifacts. The reproducibility layer includes source-variable inventories, recovered value labels, candidate concept assignments, versioned variable and value crosswalks, yearly harmonization logs, source-variable downgrade logs, and a final column dictionary. These artifacts make the construction of each analytical column inspectable and rerunnable.",
  "",
  markdown_table(audit_artifacts[, .(
    `Audit artifact` = artifact,
    `Repository file` = file,
    Present = ifelse(present, "yes", "no")
  )]),
  "",
  "This audit layer matters because later NYTS instruments often contain multiple variables that can appear related to the same construct. For example, product-use items coexist with warning-label, access, advertising, flavor, brand, school-property, and secondhand-exposure modules. The pipeline therefore includes a downgrade log that records which candidate source variables were not selected for a concept-year and why. This design reduces the risk that context-module variables are inadvertently treated as direct product-use measures, while preserving a record that allows future revisions.",
  "",
  "## Quantitative Summary of the Incremental Contribution",
  "",
  markdown_table(coverage_summary),
  "",
  paste0(
    "The empirical contribution is therefore twofold. First, the project preserves the IPUMS-era repeated cross-section and extends it with ",
    sprintf(
    "%s respondent records from %s post-2014 survey waves. Second, it creates an article-oriented analytical structure with %s final columns and explicit synthetic indicators for current use, frequency-days, product families, any tobacco product use, non-tobacco nicotine use, and FDA/CDC-style aggregate measures.",
    fmt_int(post_ipums_records),
    fmt_int(length(post_ipums_years)),
    fmt_int(ncol(nyts))
    )
  ),
  "",
  "## Interpretation for the Present Study",
  "",
  "The comparison with IPUMS clarifies the originality claim. IPUMS NYTS should be cited as the foundational harmonized NYTS resource for 1999-2014. The present project builds on that methodological precedent but contributes a different analytical object: a reproducible harmonized repeated cross-section through 2025, designed to study contemporary youth tobacco and nicotine product use across marked methodological eras. The added years are precisely the years in which the substantive research question changed. A file ending in 2014 can describe long-run cigarette, cigar, smokeless, hookah, and early e-cigarette patterns; it cannot evaluate the later e-cigarette peak, the 2020s decline, or the entry of nicotine pouches and other oral nicotine products into youth surveillance.",
  "",
  "The appropriate originality statement is therefore: IPUMS NYTS harmonized the available 1999-2014 public-use microdata; the present project extends harmonization through 2025, adds contemporary nicotine product constructs, and documents the harmonization process with machine-readable audit trails. This makes the present file suitable for analyses of the post-2014 nicotine product system while remaining anchored to the earlier NYTS repeated cross-section.",
  "",
  "## Source Notes",
  "",
  "- IPUMS NYTS project page, accessed 2026-08-28: https://www.ipums.org/projects/ipums-nyts",
  "- CDC historical NYTS data and documentation page, accessed 2026-08-28: https://www.cdc.gov/tobacco/about-data/surveys/historical-nyts-data-and-documentation.html",
  "- FDA annual NYTS results page, accessed 2026-08-28: https://www.fda.gov/tobacco-products/youth-and-tobacco/results-annual-national-youth-tobacco-survey-nyts",
  "- CDC 2019 NYTS MMWR Surveillance Summary: https://doi.org/10.15585/mmwr.ss6812a1",
  "- CDC 2021 NYTS MMWR Surveillance Summary: https://doi.org/10.15585/mmwr.ss7105a1",
  "",
  sprintf(
    "Generated by `%s` from `%s` and local metadata.",
    script_name,
    basename(final_data_file)
  )
)

chapter_file <- file.path(doc_dir, "12_ipums_nyts_comparison.md")
writeLines(chapter_lines, chapter_file, useBytes = TRUE)
message("Wrote comparison chapter: ", chapter_file)
message("Wrote comparison tables to: ", output_dir)
