# ------------------------------------------------------------------------------
# title Originality claim matrix chapter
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
script_name <- "110-originality-claim-matrix.r"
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

extract_end_year <- function(path) {
  as.integer(sub("^nyts_[0-9]{4}_([0-9]{4})_crosssection\\.rds$", "\\1", basename(path)))
}

final_data_file <- final_data_files[which.max(extract_end_year(final_data_files))]

required_metadata <- c(
  file.path(metadata_dir, "nyts_final_year_summary.csv"),
  file.path(metadata_dir, "nyts_final_column_dictionary.csv"),
  file.path(metadata_dir, "nyts_harmonized_downgrade_log.csv"),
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

product_label <- function(product_id) {
  labels <- c(
    bidis = "bidis",
    cigar = "cigars",
    cigarette = "cigarettes",
    dissolvable = "dissolvable tobacco",
    e_cigarette = "e-cigarettes",
    heated_tobacco = "heated tobacco products",
    hookah = "hookah",
    nicotine_pouch = "nicotine pouches",
    oral_nicotine = "other oral nicotine products",
    pipe = "pipe tobacco",
    smokeless = "smokeless tobacco",
    snus = "snus"
  )
  unname(labels[product_id])
}

parse_years <- function(x) {
  if (is.na(x) || !nzchar(x)) {
    return(integer())
  }
  as.integer(trimws(unlist(strsplit(x, "\\|"))))
}

year_summary <- fread(file.path(metadata_dir, "nyts_final_year_summary.csv"))
column_dictionary <- fread(file.path(metadata_dir, "nyts_final_column_dictionary.csv"))
downgrade_log <- fread(file.path(metadata_dir, "nyts_harmonized_downgrade_log.csv"))
concepts <- fread(file.path(metadata_dir, "harmonization", "v0.1.0", "concepts.csv"))
variable_crosswalk <- fread(file.path(metadata_dir, "harmonization", "v0.1.0", "variable_crosswalk.csv"))
value_crosswalk <- fread(file.path(metadata_dir, "harmonization", "v0.1.0", "value_crosswalk.csv"))

nyts <- as.data.table(readRDS(final_data_file))

ipums_years <- c(1999, 2000, 2002, 2004, 2006, 2009, 2011, 2012, 2013, 2014)
local_years <- sort(unique(year_summary$nyts_survey_year))
post_ipums_years <- local_years[local_years > max(ipums_years)]
total_records <- nrow(nyts)
post_ipums_records <- year_summary[nyts_survey_year %in% post_ipums_years, sum(n_rows)]

current_product_cols <- column_dictionary[
  grepl("^synthetic__.*_current_use__past_30_day$", column_name) &
    !grepl("^synthetic__any_", column_name) &
    !grepl("^synthetic__fda_cdc_", column_name)
]
current_product_cols[, product_id := sub("^synthetic__", "", column_name)]
current_product_cols[, product_id := sub("_current_use__past_30_day$", "", product_id)]
current_product_cols[, available_year_list := lapply(available_years, parse_years)]
product_ids_2025 <- current_product_cols[
  vapply(available_year_list, function(x) 2025 %in% x, logical(1L)),
  product_id
]
products_2025 <- paste(product_label(product_ids_2025), collapse = ", ")

source_variable_years <- unique(variable_crosswalk[, .(year, raw_name)])
audit_artifact_files <- c(
  "metadata/nyts_variable_metadata.csv",
  "metadata/nyts_value_labels.csv",
  "metadata/nyts_candidate_variables.csv",
  "metadata/harmonization/v0.1.0/variable_crosswalk.csv",
  "metadata/harmonization/v0.1.0/value_crosswalk.csv",
  "metadata/nyts_harmonized_yearly_log.csv",
  "metadata/nyts_harmonized_downgrade_log.csv",
  "metadata/nyts_final_column_dictionary.csv"
)
audit_artifacts_present <- sum(file.exists(file.path(root_dir, audit_artifact_files)))

local_summary <- data.table(
  Metric = c(
    "Survey waves",
    "Survey years",
    "Respondent records",
    "Post-IPUMS waves",
    "Post-IPUMS records",
    "Final analytical columns",
    "Product-level current-use indicators in 2025",
    "Selected source-variable-year mappings",
    "Value-level crosswalk rows",
    "Downgraded candidate source records",
    "Machine-readable audit artifacts"
  ),
  Value = c(
    fmt_int(length(local_years)),
    fmt_years(local_years),
    fmt_int(total_records),
    fmt_int(length(post_ipums_years)),
    paste0(fmt_int(post_ipums_records), " (", fmt_pct(100 * post_ipums_records / total_records), " of records)"),
    fmt_int(ncol(nyts)),
    paste0(fmt_int(length(product_ids_2025)), ": ", products_2025),
    fmt_int(nrow(source_variable_years)),
    fmt_int(nrow(value_crosswalk)),
    fmt_int(nrow(downgrade_log)),
    fmt_int(audit_artifacts_present)
  )
)

claim_matrix <- data.table(
  Comparator = c(
    "FDA/CDC MMWR and FDA annual NYTS releases",
    "Altria Underage Tobacco Use Survey (UTUS) portal",
    "BMC Public Health UTUS article",
    "Nicotine & Tobacco Research NYTS literature",
    "THR dashboard / GSTHR country profile",
    "IPUMS NYTS",
    "Present harmonized NYTS project"
  ),
  `Main claim or contribution` = c(
    "Official surveillance estimates describe current youth tobacco product use, recent short-term changes, and selected product characteristics.",
    "A quarterly, household-based underage survey tracks awareness, use, frequency, access, brands, and flavors among ages 13-20.",
    "Peer-reviewed UTUS publication reports 2020-2022 awareness and use among youth and underage young adults, emphasizing novel oral nicotine products and heated tobacco products.",
    "Peer-reviewed NYTS analyses estimate product-specific prevalence, product-use patterns, and recent changes, including e-cigarettes and nicotine pouches.",
    "Country dashboard situates smoking, vaping, heated tobacco, snus, pouches, and NRT within a tobacco harm reduction frame.",
    "Foundational harmonized NYTS dataset combines public-use NYTS microdata available as of September 2016 into a consistent 1999-2014 file.",
    sprintf(
      "This project creates a reproducible, article-oriented harmonized NYTS repeated cross-section covering %s-%s, with documented administration breaks flagged for interpretation.",
      min(local_years),
      max(local_years)
    )
  ),
  `Empirical scope` = c(
    "NYTS middle and high school students; annual official releases and MMWR reports, with the 2025 FDA release reporting 7.2% any tobacco product use and 5.2% e-cigarette use.",
    "United States household-dwelling individuals aged 13-20; full execution began in 2020; target annual sample size is 5,000.",
    "May 2020 to August 2022; 14,708 respondents aged 13-20; quarterly repeated cross-sections.",
    "Examples include 1999-2014 pattern analyses and 2022-2025 analyses of the latest NYTS waves.",
    "Primarily adult country-level indicators and regulatory status for safer nicotine products, with periodic dashboard updates.",
    "1999, 2000, 2002, 2004, 2006, 2009, 2011, 2012, 2013, and 2014 public-use waves.",
    sprintf(
      "%s public-use NYTS waves and %s respondents, including %s post-2014 respondents.",
      fmt_int(length(local_years)),
      fmt_int(total_records),
      fmt_int(post_ipums_records)
    )
  ),
  `What this establishes` = c(
    "Provides benchmark estimates and public-health surveillance context against which local recodes can be checked.",
    "Shows that industry and regulatory stakeholders require timely monitoring of newer underage product categories.",
    "Demonstrates the policy relevance of monitoring underage 18-20-year-olds and newer product awareness, not only school-based youth use.",
    "Shows that NYTS supports peer-reviewed analyses of prevalence, intensity, product combinations, and short-run change.",
    "Connects US nicotine-product indicators to the broader harm-reduction policy environment and product availability.",
    "Establishes that harmonizing NYTS across waves is feasible and valuable for trend analysis.",
    "Turns separate public-use files into a rerunnable analytical dataset designed for contemporary product-system analyses."
  ),
  `Residual gap before this project` = c(
    "Official releases are authoritative benchmarks and document year-specific methods, but do not provide a single harmonized 1999-2025 analytical file with transparent concept-level construction decisions.",
    "UTUS is not NYTS, begins in 2020, uses a different sampling frame, and annual data access is restricted through a request process.",
    "The article is important but based on UTUS rather than a full historical NYTS harmonization; it does not solve 1999-2025 comparability.",
    "Published articles answer specific research questions; they generally do not release a complete reusable harmonization pipeline with source-variable downgrade logs.",
    "The dashboard is designed for country-level THR surveillance rather than youth microdata harmonization or NYTS questionnaire comparability.",
    "The harmonized endpoint stops at 2014, before the full e-cigarette peak and before NYTS measurement of nicotine pouches, other oral nicotine, and several newer product modules.",
    "The remaining limitation is substantive interpretation: product availability and survey administration differ by wave, so trend analyses must distinguish absence of measurement from absence of use and avoid treating all adjacent waves as perfectly comparable."
  ),
  `Incremental originality of the present project` = c(
    "Reproduces the 2025 any-product, combusted-product, multiple-product, and daily-use benchmarks to published precision, with local product-specific current-use estimates falling inside the official 95% confidence intervals, while flagging documented method breaks in the historical NYTS series.",
    "Uses the nationally representative school-based NYTS public-use series rather than a restricted industry survey and extends far earlier than 2020.",
    "Complements the UTUS evidence by placing newer products within a 1999-2025 school-based youth trend file.",
    "Provides the reusable data infrastructure needed to connect long-run trends, daily-use intensity, multi-product use, and newer oral/noncombustible categories in one file.",
    "Supplies youth-specific microdata evidence that can inform THR discussions without relying only on adult country dashboards.",
    "Extends the harmonized design through 2025 and adds contemporary product constructs, synthetic indicators, and machine-readable audit artifacts.",
    sprintf(
      "The core claim is a reproducible %s-wave, %s-record harmonized NYTS file with %s columns, %s selected source-variable-year mappings, and %s audit artifacts.",
      fmt_int(length(local_years)),
      fmt_int(total_records),
      fmt_int(ncol(nyts)),
      fmt_int(nrow(source_variable_years)),
      fmt_int(audit_artifacts_present)
    )
  )
)

originality_claims <- data.table(
  Claim = c(
    "Temporal extension",
    "Product-system extension",
    "Analytical extension",
    "Reproducibility extension",
    "Interpretive extension",
    "Methodological-era interpretation"
  ),
  `Supported statement` = c(
    sprintf(
      "The file extends the harmonized NYTS repeated cross-section from the IPUMS endpoint of 2014 to %s, adding %s survey waves and %s respondents.",
      max(local_years),
      fmt_int(length(post_ipums_years)),
      fmt_int(post_ipums_records)
    ),
    sprintf(
      "The 2025 endpoint contains %s product-level current-use indicators: %s.",
      fmt_int(length(product_ids_2025)),
      products_2025
    ),
    "The file supports combined analyses of prevalence, daily use, frequency-days, multi-product use, pairwise co-use, and aggregate FDA/CDC-style measures.",
    sprintf(
      "The construction process is inspectable through %s audit artifacts, %s selected source-variable-year mappings, and %s value-level crosswalk rows.",
      fmt_int(audit_artifacts_present),
      fmt_int(nrow(source_variable_years)),
      fmt_int(nrow(value_crosswalk))
    ),
    "The analysis frames youth nicotine use as a changing product system rather than as a sequence of isolated product-specific prevalence estimates.",
    "Trend figures and text mark the 2019 electronic-administration break and the 2021 COVID-era online-administration break."
  ),
  `Why it is defensible` = c(
    "It is based on public-use NYTS years present in the local final file and directly contrasts with the documented IPUMS 1999-2014 endpoint.",
    "The product list is generated from the local final column dictionary rather than hand-counted from the manuscript text.",
    "These outputs are already generated by the existing trend, frequency-intensity, multi-use, and FDA benchmark scripts.",
    "The counts come from local metadata files generated by the pipeline.",
    "This is the substantive synthesis enabled by the preceding four claims.",
    "CDC documented that 2019 survey changes could affect estimates and that 2021 results cannot be compared directly with previous NYTS survey years."
  )
)

references <- data.table(
  ID = c(
    "FDA-NYTS",
    "FDA-2025",
    "MMWR-2024",
    "ALTRIA-UTUS",
    "BMC-UTUS",
    "NTR-2025",
    "NTR-1999-2014",
    "CDC-2019-METHOD",
    "CDC-2021-METHOD",
    "GSTHR-USA",
    "IPUMS-NYTS"
  ),
  Source = c(
    "U.S. Food and Drug Administration. National Youth Tobacco Survey (NYTS).",
    "U.S. Food and Drug Administration. Results from the Annual National Youth Tobacco Survey (NYTS), 2025 findings.",
    "Park-Lee E, Jamal A, Cowan H, et al. Notes from the Field: E-Cigarette and Nicotine Pouch Use Among Middle and High School Students - United States, 2024. MMWR Morb Mortal Wkly Rep. 2024;73:774-778.",
    "Altria Client Services. Underage Tobacco Use Survey.",
    "Cheng HG, Vansickel AR, Largo EG. Awareness and use of tobacco products among underage individuals: findings from the Altria Client Services Underage Tobacco Use Survey 2020-2022. BMC Public Health. 2023;23:662.",
    "Park-Lee E, Dutra LM, Cowan H, et al. Tobacco product use among middle and high school students in the United States: National Youth Tobacco Survey, 2025. Nicotine & Tobacco Research. 2026.",
    "Choi K. Trends in tobacco product use patterns among U.S. youth, 1999-2014. Nicotine & Tobacco Research. 2018;20(6):690-697.",
    "Centers for Disease Control and Prevention. Tobacco product use and associated factors among middle and high school students - United States, 2019. MMWR Surveillance Summaries. 2019;68(12).",
    "Gentzke AS, Wang TW, Cornelius M, et al. Tobacco product use and associated factors among middle and high school students - National Youth Tobacco Survey, United States, 2021. MMWR Surveillance Summaries. 2022;71(5):1-29.",
    "Global State of Tobacco Harm Reduction. Smoking, vaping, HTP, NRT and snus in United States.",
    "Sobek M, Williams KCW. IPUMS National Youth Tobacco Survey: Version 1.0. Minneapolis, MN: IPUMS; 2017."
  ),
  URL = c(
    "https://www.fda.gov/tobacco-products/youth-and-tobacco/national-youth-tobacco-survey-nyts",
    "https://www.fda.gov/tobacco-products/youth-and-tobacco/results-annual-national-youth-tobacco-survey-nyts",
    "https://doi.org/10.15585/mmwr.mm7335a3",
    "https://sciences.altria.com/science-and-data/survey-data/underage-tobacco-use-survey",
    "https://doi.org/10.1186/s12889-023-15610-1",
    "https://doi.org/10.1093/ntr/ntag116",
    "https://doi.org/10.1093/ntr/ntx128",
    "https://doi.org/10.15585/mmwr.ss6812a1",
    "https://doi.org/10.15585/mmwr.ss7105a1",
    "https://gsthr.org/countries/profile/usa/",
    "https://doi.org/10.18128/D110.V1.0"
  )
)

fwrite(claim_matrix, file.path(output_dir, "nyts_originality_claim_matrix.csv"))
fwrite(originality_claims, file.path(output_dir, "nyts_originality_claims.csv"))
fwrite(local_summary, file.path(output_dir, "nyts_originality_local_summary.csv"))

chapter_lines <- c(
  "# Originality Claim Matrix",
  "",
  "## Purpose",
  "",
  "This section defines the original contribution of the present harmonized NYTS project in relation to the main existing evidence and data resources. The aim is not to claim that the project is the first analysis of NYTS, youth tobacco use, e-cigarettes, nicotine pouches, or tobacco harm reduction. Instead, the claim is narrower and more defensible: the project creates a reproducible, article-oriented harmonized repeated cross-section that extends public-use NYTS microdata through the contemporary nicotine-product period and documents the construction of analytical variables.",
  "",
  "The long-run series should be interpreted across marked methodological eras rather than as a set of perfectly comparable adjacent waves. CDC documented a 2019 shift to electronic administration and cautioned that the 2021 COVID-era administration prevents direct comparison with previous NYTS years.",
  "",
  "The comparison is organized as a claim matrix. Each row identifies what an existing resource already contributes, what gap remains for the present research question, and what incremental contribution is made by the present project.",
  "",
  "## Claim Matrix",
  "",
  markdown_table(claim_matrix),
  "",
  "## Local Evidence Supporting the Originality Claim",
  "",
  "The originality claim rests on measurable properties of the local analytical file and its metadata, not only on narrative positioning. The current build has the following characteristics:",
  "",
  markdown_table(local_summary),
  "",
  "These values show why the contribution should be framed as an extension and synthesis rather than as a claim of first use. The project covers the IPUMS period but adds the post-2014 years in which the youth nicotine-product landscape changed most substantially. It also adds a reproducibility layer that is usually absent from article-specific analyses: source-variable inventories, value-label tables, crosswalks, yearly harmonization logs, downgrade logs, and a final column dictionary.",
  "",
  "## Originality Claims for the Article",
  "",
  markdown_table(originality_claims),
  "",
  "## Interpretation",
  "",
  "The strongest originality claim is comparative and cumulative. FDA/CDC and FDA reports provide authoritative annual benchmarks; Altria's UTUS and the BMC Public Health article demonstrate the need for timely monitoring of underage use and newer product categories; the Nicotine & Tobacco Research literature shows that NYTS can support peer-reviewed analyses of product patterns and recent trends; the THR dashboard supplies broader country-level harm-reduction context; and IPUMS NYTS establishes the precedent for harmonizing NYTS microdata. None of these resources, however, provides a public, rerunnable, concept-audited NYTS harmonization that spans 1999-2025 and is organized around contemporary nicotine-product constructs.",
  "",
  "The present project therefore contributes a distinct analytical object. It links the historical NYTS period, where cigarettes and other traditional tobacco products dominate the questionnaire, to the contemporary period, where e-cigarettes, nicotine pouches, heated tobacco products, and other oral nicotine products require explicit measurement. This design allows the article to ask whether youth nicotine use has declined uniformly or shifted across product categories, use intensity, and multi-product combinations. That question cannot be answered as directly by annual surveillance summaries, industry survey reports, country-level dashboards, article-specific NYTS analyses, or the 1999-2014 IPUMS release alone.",
  "",
  "A concise manuscript-ready statement is:",
  "",
  "> Building on the IPUMS NYTS harmonization of public-use data through 2014, this study constructs a reproducible harmonized NYTS repeated cross-section through 2025. The resulting file adds eleven post-2014 survey waves, incorporates contemporary nicotine-product constructs, documents variable construction through machine-readable audit artifacts, and marks documented administration breaks in 2019 and 2021. This enables long-run analyses of youth tobacco and nicotine use as a changing product system, interpreted across methodological eras rather than as one uninterrupted adjacent-wave series.",
  "",
  "## Source Notes",
  "",
  markdown_table(references),
  "",
  sprintf(
    "Generated by `%s` from `%s` and local metadata.",
    script_name,
    basename(final_data_file)
  )
)

chapter_file <- file.path(doc_dir, "13_originality_claim_matrix.md")
writeLines(chapter_lines, chapter_file, useBytes = TRUE)
message("Wrote claim matrix: ", file.path(output_dir, "nyts_originality_claim_matrix.csv"))
message("Wrote originality claims: ", file.path(output_dir, "nyts_originality_claims.csv"))
message("Wrote local summary: ", file.path(output_dir, "nyts_originality_local_summary.csv"))
message("Wrote chapter: ", chapter_file)
