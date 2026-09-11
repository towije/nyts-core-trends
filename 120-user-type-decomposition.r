# ------------------------------------------------------------------------------
# title NYTS user-type decomposition chapter
# Created by: Tomasz Jerzynski
# Date: 2026-08-28
# ------------------------------------------------------------------------------
rm(list = ls())
library(data.table)
library(ggplot2)
library(scales)
# ------------------------------------------------------------------------------
# sessionInfo()
# ------------------------------------------------------------------------------
# eoh
# ------------------------------------------------------------------------------

root_dir <- getwd()
source(file.path(root_dir, "survey-design-utils.r"))
script_name <- "120-user-type-decomposition.r"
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

fmt_int <- function(x) {
  format(as.integer(round(x)), big.mark = ",", scientific = FALSE, trim = TRUE)
}

fmt_pct <- function(x, digits = 1L) {
  ifelse(
    is.na(x),
    "Suppressed",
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

current_flag <- function(dt, col) {
  if (!col %in% names(dt) || all(is.na(dt[[col]]))) {
    return(rep(NA_integer_, nrow(dt)))
  }

  as.integer(dt[[col]] == "yes")
}

any_current <- function(dt, cols) {
  available_cols <- cols[cols %in% names(dt)]
  available_cols <- available_cols[vapply(
    available_cols,
    function(col) any(!is.na(dt[[col]])),
    logical(1L)
  )]

  if (length(available_cols) == 0L) {
    return(rep(NA_integer_, nrow(dt)))
  }

  mat <- dt[
    ,
    lapply(.SD, function(x) as.integer(x == "yes")),
    .SDcols = available_cols
  ]
  as.integer(rowSums(mat, na.rm = TRUE) > 0L)
}

category_levels <- c(
  "no use",
  "cigarette-only",
  "other combustible-only",
  "heated-tobacco-only",
  "e-cigarette-only",
  "oral-family-only",
  "e-cig + combustible",
  "e-cig + oral",
  "other multi-use"
)

nyts <- as.data.table(readRDS(final_data_file))
year_caption <- paste(range(nyts$nyts_survey_year), collapse = "-")

cigarette_col <- "synthetic__cigarette_current_use__past_30_day"
e_cigarette_col <- "synthetic__e_cigarette_current_use__past_30_day"
oral_family_col <- "academic__oral_family_current_use__past_30_day"
other_combustible_cols <- c(
  "synthetic__cigar_current_use__past_30_day",
  "synthetic__hookah_current_use__past_30_day",
  "synthetic__pipe_current_use__past_30_day",
  "synthetic__bidis_current_use__past_30_day"
)
heated_tobacco_col <- "synthetic__heated_tobacco_current_use__past_30_day"

required_cols <- c(
  cigarette_col,
  e_cigarette_col,
  oral_family_col,
  other_combustible_cols,
  heated_tobacco_col
)
missing_cols <- setdiff(required_cols, names(nyts))
if (length(missing_cols) > 0L) {
  stop("Missing expected current-use columns: ", paste(missing_cols, collapse = ", "))
}

decomposition <- rbindlist(lapply(sort(unique(nyts$nyts_survey_year)), function(year_i) {
  dt <- nyts[nyts_survey_year == year_i]

  cigarette <- current_flag(dt, cigarette_col)
  e_cigarette <- current_flag(dt, e_cigarette_col)
  oral_family <- current_flag(dt, oral_family_col)
  other_combustible <- any_current(dt, other_combustible_cols)
  heated_tobacco <- current_flag(dt, heated_tobacco_col)

  cigarette[is.na(cigarette)] <- 0L
  e_cigarette[is.na(e_cigarette)] <- 0L
  oral_family[is.na(oral_family)] <- 0L
  other_combustible[is.na(other_combustible)] <- 0L
  heated_tobacco[is.na(heated_tobacco)] <- 0L

  combustible <- as.integer(cigarette == 1L | other_combustible == 1L)
  any_observed_use <- as.integer(
    cigarette == 1L |
      other_combustible == 1L |
      heated_tobacco == 1L |
      e_cigarette == 1L |
      oral_family == 1L
  )

  user_type <- fcase(
    any_observed_use == 0L,
    "no use",
    cigarette == 1L & other_combustible == 0L & heated_tobacco == 0L & e_cigarette == 0L & oral_family == 0L,
    "cigarette-only",
    cigarette == 0L & other_combustible == 1L & heated_tobacco == 0L & e_cigarette == 0L & oral_family == 0L,
    "other combustible-only",
    cigarette == 0L & other_combustible == 0L & heated_tobacco == 1L & e_cigarette == 0L & oral_family == 0L,
    "heated-tobacco-only",
    cigarette == 0L & other_combustible == 0L & heated_tobacco == 0L & e_cigarette == 1L & oral_family == 0L,
    "e-cigarette-only",
    cigarette == 0L & other_combustible == 0L & heated_tobacco == 0L & e_cigarette == 0L & oral_family == 1L,
    "oral-family-only",
    e_cigarette == 1L & combustible == 1L & heated_tobacco == 0L & oral_family == 0L,
    "e-cig + combustible",
    e_cigarette == 1L & combustible == 0L & heated_tobacco == 0L & oral_family == 1L,
    "e-cig + oral",
    default = "other multi-use"
  )

  total_current <- survey_mean_result(dt, any_observed_use, binary = TRUE)$estimate

  rbindlist(lapply(category_levels, function(category_i) {
    indicator <- as.numeric(user_type == category_i)
    all_result <- survey_mean_result(dt, indicator, binary = TRUE)
    users_result <- if (any(any_observed_use == 1L, na.rm = TRUE)) {
      survey_mean_result(
        dt[any_observed_use == 1L],
        indicator[any_observed_use == 1L],
        binary = TRUE
      )
    } else {
      empty_survey_result()
    }

    as.data.table(c(
      list(
        nyts_survey_year = year_i,
        user_type = category_i
      ),
      survey_result_columns(all_result, "prevalence", pct = TRUE),
      survey_result_columns(users_result, "share_among_current_users", pct = TRUE),
      list(
        any_observed_current_use_pct = 100 * total_current,
        n_unweighted = sum(user_type == category_i, na.rm = TRUE),
        n_current_users_unweighted = sum(any_observed_use == 1L, na.rm = TRUE),
        n_respondents = nrow(dt),
        e_cigarette_available = any(!is.na(dt[[e_cigarette_col]])),
        oral_family_available = any(!is.na(dt[[oral_family_col]])),
        heated_tobacco_available = any(!is.na(dt[[heated_tobacco_col]])),
        other_combustible_available = any(vapply(
          other_combustible_cols,
          function(col) any(!is.na(dt[[col]])),
          logical(1L)
        )),
        estimation_method = all_result$estimation_method
      )
    ))
  }))
}))

decomposition[, user_type_order := match(user_type, category_levels)]
setorder(decomposition, nyts_survey_year, user_type_order)
decomposition[, user_type_order := NULL]
decomposition[, user_type := factor(user_type, levels = category_levels)]

latest_year <- max(decomposition$nyts_survey_year, na.rm = TRUE)
latest_decomposition <- decomposition[nyts_survey_year == latest_year]

selected_years <- intersect(c(1999, 2014, 2019, 2023, 2024, 2025), unique(decomposition$nyts_survey_year))
selected_trend_wide <- dcast(
  decomposition[nyts_survey_year %in% selected_years],
  nyts_survey_year ~ user_type,
  value.var = "prevalence_pct"
)

current_user_mix_wide <- dcast(
  decomposition[nyts_survey_year %in% selected_years & user_type != "no use"],
  nyts_survey_year ~ user_type,
  value.var = "share_among_current_users_pct"
)

category_definitions <- data.table(
  `User type` = category_levels,
  `Operational definition` = c(
    "No current use of cigarette, e-cigarette, heated tobacco, oral-family, or other combusted tobacco products observed in that NYTS wave.",
    "Current cigarette use, with no current e-cigarette, heated tobacco, oral-family, or other combusted tobacco use.",
    "Current use of cigar, hookah, pipe tobacco, or bidis, with no current cigarette, heated tobacco, e-cigarette, or oral-family use.",
    "Current heated tobacco product use, with no current cigarette, other combusted tobacco, e-cigarette, or oral-family use.",
    "Current e-cigarette use, with no current cigarette, other combusted tobacco, heated tobacco, or oral-family use.",
    "Current use of the mutually cautious oral family, with no current cigarette, other combusted tobacco, heated tobacco, or e-cigarette use.",
    "Current e-cigarette use plus current cigarette or other combusted tobacco use, with no oral-family use.",
    "Current e-cigarette use plus current oral-family use, with no cigarette, other combusted tobacco, or heated tobacco use.",
    "All remaining current-use patterns, including tobacco plus oral without e-cigarettes, cigarette plus other combusted products without e-cigarettes, e-cigarette plus heated tobacco, and three-family combinations."
  )
)

decomposition[, methodological_era := nyts_methodological_era(nyts_survey_year)]
fwrite(
  decomposition,
  file.path(output_dir, "nyts_user_type_decomposition_trends.csv")
)
fwrite(
  latest_decomposition,
  file.path(output_dir, sprintf("nyts_user_type_decomposition_%s.csv", latest_year))
)
fwrite(
  selected_trend_wide,
  file.path(output_dir, "nyts_user_type_decomposition_selected_years.csv")
)
fwrite(
  current_user_mix_wide,
  file.path(output_dir, "nyts_current_user_type_mix_selected_years.csv")
)
assert_no_unweighted_estimation(decomposition)

plot_dt <- decomposition[nyts_survey_year >= 2014]
plot_dt[, user_type := factor(as.character(user_type), levels = rev(category_levels))]

decomposition_plot <- ggplot(
  plot_dt,
  aes(
    x = nyts_survey_year,
    y = prevalence_pct,
    fill = user_type,
    group = user_type
  )
) +
  geom_area(linewidth = 0.15, color = "white", alpha = 0.95) +
  nyts_method_break_layers(plot_dt$nyts_survey_year) +
  scale_x_continuous(breaks = sort(unique(plot_dt$nyts_survey_year))) +
  scale_y_continuous(labels = label_percent(scale = 1, accuracy = 1)) +
  scale_fill_manual(
    values = c(
      "other multi-use" = "#4E79A7",
      "e-cig + oral" = "#59A14F",
      "e-cig + combustible" = "#E15759",
      "oral-family-only" = "#B07AA1",
      "e-cigarette-only" = "#76B7B2",
      "heated-tobacco-only" = "#EDC948",
      "other combustible-only" = "#F28E2B",
      "cigarette-only" = "#9C755F",
      "no use" = "#BAB0AC"
    )
  ) +
  labs(
    title = "User-Type Decomposition of Current Tobacco and Nicotine Use",
    subtitle = "Weighted percentage of respondents by mutually exclusive current-use pattern, 2014-2025",
    x = "Survey year",
    y = "Respondents (%)",
    fill = "User type",
    caption = paste0(
      "Source: harmonized NYTS repeated cross-section, ",
      year_caption,
      ". Product availability varies by year.\n",
      nyts_method_break_caption()
    )
  ) +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "right",
    plot.title = element_text(face = "bold")
  )

ggsave(
  file.path(output_dir, "nyts_user_type_decomposition_trends.png"),
  decomposition_plot,
  width = 11,
  height = 6.5,
  dpi = 300
)

latest_table <- latest_decomposition[
  ,
  .(
    `User type` = as.character(user_type),
    `Respondents, %` = fmt_pct(prevalence_pct, 2),
    `Current users, %` = ifelse(
      user_type == "no use",
      "NA",
      fmt_pct(share_among_current_users_pct, 1)
    ),
    `Unweighted n` = fmt_int(n_unweighted)
  )
]

selected_population_table <- copy(selected_trend_wide)
setnames(selected_population_table, "nyts_survey_year", "Survey year")
for (col in setdiff(names(selected_population_table), "Survey year")) {
  selected_population_table[, (col) := fmt_pct(get(col), 2)]
}

selected_user_table <- copy(current_user_mix_wide)
setnames(selected_user_table, "nyts_survey_year", "Survey year")
for (col in setdiff(names(selected_user_table), "Survey year")) {
  selected_user_table[, (col) := fmt_pct(get(col), 1)]
}

latest_use_pct <- latest_decomposition[user_type == "no use", 100 - prevalence_pct]
latest_no_use_pct <- latest_decomposition[user_type == "no use", prevalence_pct]
latest_ecig_only_pct <- latest_decomposition[user_type == "e-cigarette-only", prevalence_pct]
latest_ecig_comb_pct <- latest_decomposition[user_type == "e-cig + combustible", prevalence_pct]
latest_ecig_oral_pct <- latest_decomposition[user_type == "e-cig + oral", prevalence_pct]
latest_other_multi_pct <- latest_decomposition[user_type == "other multi-use", prevalence_pct]
latest_cigarette_only_pct <- latest_decomposition[user_type == "cigarette-only", prevalence_pct]
latest_other_comb_only_pct <- latest_decomposition[user_type == "other combustible-only", prevalence_pct]
latest_heated_only_pct <- latest_decomposition[user_type == "heated-tobacco-only", prevalence_pct]
latest_oral_only_pct <- latest_decomposition[user_type == "oral-family-only", prevalence_pct]

latest_user_ecig_only <- latest_decomposition[
  user_type == "e-cigarette-only",
  share_among_current_users_pct
]
latest_user_multi_with_ecig <- latest_decomposition[
  user_type %in% c("e-cig + combustible", "e-cig + oral"),
  sum(share_among_current_users_pct, na.rm = TRUE)
]
latest_user_non_ecig_only <- latest_decomposition[
  user_type %in% c(
    "cigarette-only",
    "other combustible-only",
    "heated-tobacco-only",
    "oral-family-only"
  ),
  sum(share_among_current_users_pct, na.rm = TRUE)
]
latest_user_other_multi <- latest_decomposition[
  user_type == "other multi-use",
  share_among_current_users_pct
]

peak_ecig_year <- decomposition[
  user_type == "e-cigarette-only" & e_cigarette_available == TRUE,
  nyts_survey_year[which.max(prevalence_pct)]
]
peak_ecig_pct <- decomposition[
  user_type == "e-cigarette-only" & nyts_survey_year == peak_ecig_year,
  prevalence_pct
]
ecig_only_2014 <- decomposition[
  user_type == "e-cigarette-only" & nyts_survey_year == 2014,
  prevalence_pct
]
ecig_only_2025 <- decomposition[
  user_type == "e-cigarette-only" & nyts_survey_year == latest_year,
  prevalence_pct
]

chapter_lines <- c(
  "# User-Type Decomposition of Current Tobacco and Nicotine Use",
  "",
  "## Purpose",
  "",
  "This section decomposes respondents into mutually exclusive current-use patterns in order to move beyond product-specific prevalence and simple counts of products used. The aim is to identify whether contemporary youth nicotine use is concentrated in single-product use, e-cigarette-centered co-use, oral-product use, or residual multi-product combinations.",
  "",
  "## Measures",
  "",
  "Current use is defined as any use in the past 30 days. The decomposition is based on the harmonized synthetic current-use indicators in the final NYTS repeated cross-section. Oral products are counted through the mutually cautious oral-family indicator, so smokeless tobacco, snus, dissolvable tobacco, nicotine pouches, and broad oral-nicotine items contribute at most one oral-family signal. This avoids mechanically inflating multi-product use when overlapping oral constructs are measured in the same survey wave.",
  "",
  "The resulting user types are exhaustive within each observed survey wave. Product availability varies across years, so early waves should be interpreted as decompositions of the product system measured at that time rather than as evidence that unmeasured newer products were absent.",
  "",
  "Long-run changes are also interpreted by methodological era. NYTS was paper-and-pencil through 2018, moved to electronic in-school administration in 2019, and was administered online during emergency COVID-19 protocols in 2021. CDC noted that 2019 mode and questionnaire-display changes could affect estimates and explicitly cautioned that 2021 results cannot be directly compared with previous NYTS survey years.",
  "",
  markdown_table(category_definitions),
  "",
  "## Results",
  "",
  sprintf(
    "In %s, %s of respondents reported no current use of the observed tobacco or nicotine product families, while %s reported current use of at least one observed family.",
    latest_year,
    fmt_pct(latest_no_use_pct, 2),
    fmt_pct(latest_use_pct, 2)
  ),
  sprintf(
    "The largest current-use segment was e-cigarette-only use (%s of all respondents; %s of current users). Cigarette-only use was much smaller (%s), as were other combustible-only use (%s), heated-tobacco-only use (%s), and oral-family-only use (%s).",
    fmt_pct(latest_ecig_only_pct, 2),
    fmt_pct(latest_user_ecig_only, 1),
    fmt_pct(latest_cigarette_only_pct, 2),
    fmt_pct(latest_other_comb_only_pct, 2),
    fmt_pct(latest_heated_only_pct, 2),
    fmt_pct(latest_oral_only_pct, 2)
  ),
  sprintf(
    "E-cigarette-centered co-use was also visible. In %s, e-cigarette plus combustible use accounted for %s of all respondents, and e-cigarette plus oral-family use accounted for %s. Together, these two e-cigarette co-use categories represented %s of current users. Residual other multi-use represented %s of all respondents and %s of current users.",
    latest_year,
    fmt_pct(latest_ecig_comb_pct, 2),
    fmt_pct(latest_ecig_oral_pct, 2),
    fmt_pct(latest_user_multi_with_ecig, 1),
    fmt_pct(latest_other_multi_pct, 2),
    fmt_pct(latest_user_other_multi, 1)
  ),
  "",
  "### Latest-Year Decomposition",
  "",
  markdown_table(latest_table),
  "",
  "### Selected Population-Level Trends",
  "",
  markdown_table(selected_population_table),
  "",
  "### Selected Current-User Mix",
  "",
  markdown_table(selected_user_table),
  "",
  "![User-type decomposition trend][user-type-trend]",
  "",
  "## Interpretation",
  "",
  sprintf(
    "The decomposition shows a clear restructuring of current youth tobacco and nicotine use. Before the e-cigarette era, observed current use was organized mainly around cigarettes, other combusted products, and oral tobacco. After e-cigarettes entered the NYTS product system, e-cigarette-only use became the dominant single segment among current users. E-cigarette-only prevalence was %s in 2014, was highest at %s in the %s electronic-administration wave, and was %s in %s.",
    fmt_pct(ecig_only_2014, 2),
    fmt_pct(peak_ecig_pct, 2),
    peak_ecig_year,
    fmt_pct(ecig_only_2025, 2),
    latest_year
  ),
  "",
  "The 2025 pattern is not simply a replacement of cigarettes by a single new product. E-cigarettes account for the largest single-product segment, but e-cigarette co-use with combusted tobacco and oral-family products remains visible among current users. Heated tobacco is separated from combusted tobacco because it is tobacco-containing but noncombusted. This supports a product-system interpretation: youth nicotine exposure is now organized around a mixture of e-cigarette-only use, smaller single-family tobacco and oral use, and cross-family combinations.",
  "",
  sprintf(
    "The current-user mix also indicates why a simple any-product estimate can hide substantive heterogeneity. In %s, single-family non-e-cigarette use across cigarette-only, other combustible-only, heated-tobacco-only, and oral-family-only categories accounted for %s of current users, while e-cigarette-only use alone accounted for %s. The remaining current users were distributed across e-cigarette co-use and residual multi-use categories.",
    latest_year,
    fmt_pct(latest_user_non_ecig_only, 1),
    fmt_pct(latest_user_ecig_only, 1)
  ),
  "",
  "## Conclusion",
  "",
  "This decomposition strengthens the article's originality claim by adding an interpretable behavioral typology to the harmonized NYTS file. Rather than reporting only product-specific prevalence or the number of products used, the analysis identifies which broad product families organize current use. The main conclusion is that contemporary youth nicotine use is concentrated in no use at the population level, but among current users the product mix is heterogeneous and e-cigarette-centered. E-cigarette-only use is the largest current-user segment, while e-cigarette co-use with combusted tobacco and oral-family products remains an important residual pattern for surveillance and policy interpretation.",
  "",
  "## Methodological Notes",
  "",
  "The decomposition is intentionally conservative. Oral products are collapsed into one family to avoid double-counting overlapping oral constructs. The `other combustible-only` label is restricted to cigars, hookah, pipe tobacco, and bidis. Heated tobacco products are separated because they are tobacco-containing but noncombusted. The broad `other multi-use` category includes sparse cross-family combinations that are not captured by the named single-family and e-cigarette co-use categories.",
  "",
  "Because NYTS product modules and administration procedures changed over time, trend comparisons should emphasize periods in which the relevant product families were measured and should treat the 2019 and 2021 breaks as methodological transitions. E-cigarette-specific user types are most interpretable from 2014 onward, with particular caution when contrasting 2018 with 2019 or 2020 with 2021. Broad oral-family patterns become richer after nicotine pouches and oral nicotine items appear in recent waves.",
  "",
  "## Output Files",
  "",
  "- `figures/nyts_user_type_decomposition_trends.csv`",
  sprintf("- `figures/nyts_user_type_decomposition_%s.csv`", latest_year),
  "- `figures/nyts_user_type_decomposition_selected_years.csv`",
  "- `figures/nyts_current_user_type_mix_selected_years.csv`",
  "- `figures/nyts_user_type_decomposition_trends.png`",
  "",
  sprintf(
    "Generated by `%s` from `%s`.",
    script_name,
    basename(final_data_file)
  ),
  "",
  "[user-type-trend]: ../figures/nyts_user_type_decomposition_trends.png"
)

chapter_file <- file.path(doc_dir, "06_user_type_decomposition.md")
writeLines(chapter_lines, chapter_file, useBytes = TRUE)

message("Wrote trends: ", file.path(output_dir, "nyts_user_type_decomposition_trends.csv"))
message("Wrote latest-year decomposition: ", file.path(output_dir, sprintf("nyts_user_type_decomposition_%s.csv", latest_year)))
message("Wrote selected-year population table: ", file.path(output_dir, "nyts_user_type_decomposition_selected_years.csv"))
message("Wrote selected-year current-user table: ", file.path(output_dir, "nyts_current_user_type_mix_selected_years.csv"))
message("Wrote plot: ", file.path(output_dir, "nyts_user_type_decomposition_trends.png"))
message("Wrote chapter: ", chapter_file)
