# ------------------------------------------------------------------------------
# title NYTS multi-product use trends
# Created by: Tomasz Jerzyński
# Date: 2026-06-02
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
final_data_files <- list.files(
  file.path(root_dir, "data", "final"),
  pattern = "^nyts_[0-9]{4}_[0-9]{4}_crosssection\\.rds$",
  full.names = TRUE
)
if (length(final_data_files) == 0L) {
  stop("No final cross-section RDS file found in data/final.")
}
extract_end_year <- function(path) {
  as.integer(sub(
    "^nyts_[0-9]{4}_([0-9]{4})_crosssection\\.rds$",
    "\\1",
    basename(path)
  ))
}
final_data_file <- final_data_files[which.max(extract_end_year(
  final_data_files
))]
metadata_dir <- file.path(root_dir, "metadata")
output_dir <- file.path(root_dir, "figures")
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

zero_values <- c("0", "0_days")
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

valid_use_values <- c(zero_values, current_values)

source_exclusion_pattern <- paste(
  c(
    "breathe",
    "secondhand",
    "from someone",
    "warning",
    "package",
    "packaging",
    "advert",
    "school property",
    "where",
    "proof of age",
    "refuse",
    "coupon",
    "price",
    "same room",
    "car w/",
    "live w/",
    "closest friends"
  ),
  collapse = "|"
)

pretty_product <- function(x) {
  x <- sub("^synthetic__", "", x)
  x <- sub("_current_use__past_30_day$", "", x)
  x <- sub("__past_30_day_frequency__past_30_day$", "", x)
  x <- gsub("_", " ", x)
  x <- tools::toTitleCase(x)
  x <- gsub("^any Tobacco$", "Any Tobacco", x)
  x <- gsub("^e Cigarette$", "E-Cigarette", x)
  x
}

nyts <- as.data.table(readRDS(final_data_file))
year_caption <- paste(range(nyts$nyts_survey_year), collapse = "-")
harmonized_log <- fread(file.path(
  metadata_dir,
  "nyts_harmonized_yearly_log.csv"
))

product_cols <- grep(
  "^synthetic__.*_current_use__past_30_day$",
  names(nyts),
  value = TRUE
)
product_cols <- setdiff(
  product_cols,
  grep("^synthetic__any_", product_cols, value = TRUE)
)
product_cols <- setdiff(
  product_cols,
  grep("^synthetic__fda_cdc_", product_cols, value = TRUE)
)

use_cols <- paste0("use__", seq_along(product_cols))
product_lookup <- data.table(
  concept_id = product_cols,
  use_col = use_cols,
  product = pretty_product(product_cols)
)

use_dt <- nyts[,
  .(
    nyts_case_id,
    nyts_survey_year,
    design__weight,
    design__psu,
    design__stratum
  )
]

for (i in seq_along(product_cols)) {
  col <- product_cols[i]
  use_col <- use_cols[i]
  out <- rep(NA_real_, nrow(nyts))

  for (year_i in sort(unique(nyts$nyts_survey_year))) {
    year_rows <- nyts$nyts_survey_year == year_i

    value <- nyts[[col]][year_rows]
    if (all(is.na(value))) {
      next
    }

    out[year_rows] <- fifelse(value == "yes", 1, 0)
  }

  use_dt[, (use_col) := out]
}

count_trends <- rbindlist(
  lapply(
    sort(unique(use_dt$nyts_survey_year)),
    function(year_i) {
      dt <- use_dt[nyts_survey_year == year_i]
      available_cols <- use_cols[vapply(
        dt[, ..use_cols],
        function(x) any(!is.na(x)),
        logical(1L)
      )]

      if (length(available_cols) == 0L) {
        return(NULL)
      }

      use_count <- rowSums(dt[, ..available_cols], na.rm = TRUE)
      category <- fcase(
        use_count == 0 , "0 products"  ,
        use_count == 1 , "1 product"   ,
        use_count == 2 , "2 products"  ,
        use_count >= 3 , "3+ products"
      )

      rbindlist(
        lapply(
          c("0 products", "1 product", "2 products", "3+ products"),
          function(cat_i) {
            indicator <- as.numeric(category == cat_i)
            result <- survey_mean_result(dt, indicator, binary = TRUE)
            as.data.table(c(
              list(
                nyts_survey_year = year_i,
                multiuse_category = cat_i
              ),
              survey_result_columns(result, "prevalence", pct = TRUE),
              list(
                n_products_available = length(available_cols),
                n_respondents = nrow(dt)
              )
            ))
          }
        ),
        fill = TRUE
      )
    }
  ),
  fill = TRUE
)

setorder(count_trends, nyts_survey_year, multiuse_category)
count_trends[,
  multiuse_category := factor(
    multiuse_category,
    levels = c("0 products", "1 product", "2 products", "3+ products")
  )
]
count_trends[, methodological_era := nyts_methodological_era(nyts_survey_year)]

academic_count_col <- "academic__mutually_cautious_product_count__past_30_day"
academic_available_col <- "academic__mutually_cautious_product_families_available__past_30_day"
if (all(c(academic_count_col, academic_available_col) %in% names(nyts))) {
  academic_count_trends <- rbindlist(
    lapply(
      sort(unique(nyts$nyts_survey_year)),
      function(year_i) {
        dt <- nyts[nyts_survey_year == year_i]
        use_count <- suppressWarnings(as.integer(dt[[academic_count_col]]))

        if (all(is.na(use_count))) {
          return(NULL)
        }

        category <- fcase(
          use_count == 0L , "0 product families"  ,
          use_count == 1L , "1 product family"    ,
          use_count == 2L , "2 product families"  ,
          use_count >= 3L , "3+ product families"
        )

        rbindlist(
          lapply(
            c(
              "0 product families",
              "1 product family",
              "2 product families",
              "3+ product families"
            ),
            function(cat_i) {
              indicator <- as.numeric(category == cat_i)
              result <- survey_mean_result(dt, indicator, binary = TRUE)
              as.data.table(c(
                list(
                  nyts_survey_year = year_i,
                  academic_count_category = cat_i
                ),
                survey_result_columns(result, "prevalence", pct = TRUE),
                list(
                  n_product_families_available = unique(dt[[
                    academic_available_col
                  ]])[1L],
                  n_respondents = nrow(dt)
                )
              ))
            }
          ),
          fill = TRUE
        )
      }
    ),
    fill = TRUE
  )

  setorder(academic_count_trends, nyts_survey_year, academic_count_category)
  academic_count_trends[,
    academic_count_category := factor(
      academic_count_category,
      levels = c(
        "0 product families",
        "1 product family",
        "2 product families",
        "3+ product families"
      )
    )
  ]
  academic_count_trends[,
    methodological_era := nyts_methodological_era(nyts_survey_year)
  ]
} else {
  academic_count_trends <- data.table()
}

derived_indicator_lookup <- data.table(
  column_name = c(
    "academic__oral_family_current_use__past_30_day",
    "academic__other_oral_nicotine_current_use__past_30_day",
    "academic__any_tobacco_containing_product_current_use__past_30_day",
    "academic__any_combusted_tobacco_product_current_use__past_30_day",
    "academic__any_noncombusted_tobacco_product_current_use__past_30_day",
    "academic__any_non_tobacco_confirmed_nicotine_product_current_use__past_30_day",
    "academic__any_non_tobacco_product_current_use__past_30_day",
    "academic__any_content_indeterminate_oral_nicotine_product_current_use__past_30_day",
    "academic__any_oral_product_current_use__past_30_day",
    "academic__any_inhaled_noncombusted_aerosol_product_current_use__past_30_day",
    "synthetic__any_tobacco_product_current_use__past_30_day",
    "synthetic__any_non_tobacco_nicotine_product_current_use__past_30_day",
    "synthetic__any_fda_cdc_tobacco_product_current_use__past_30_day",
    "synthetic__fda_cdc_multiple_product_current_use__past_30_day"
  ),
  indicator = c(
    "Oral product family",
    "Other oral nicotine residual",
    "Any tobacco-containing product",
    "Any combusted tobacco product",
    "Any noncombusted tobacco product",
    "Any confirmed non-tobacco nicotine product",
    "Any non-tobacco product",
    "Any content-indeterminate oral nicotine product",
    "Any oral product",
    "Any inhaled noncombusted aerosol product",
    "Any tobacco-containing product (legacy alias)",
    "Any non-tobacco nicotine or indeterminate oral nicotine product",
    "Any FDA/CDC tobacco product",
    "Multiple FDA/CDC tobacco products"
  )
)
derived_indicator_lookup <- derived_indicator_lookup[
  column_name %in% names(nyts)
]

derived_current_trends <- rbindlist(
  lapply(
    seq_len(nrow(derived_indicator_lookup)),
    function(i) {
      col <- derived_indicator_lookup$column_name[i]
      label <- derived_indicator_lookup$indicator[i]

      rbindlist(
        lapply(sort(unique(nyts$nyts_survey_year)), function(year_i) {
          dt <- nyts[nyts_survey_year == year_i]
          value <- dt[[col]]

          if (all(is.na(value))) {
            return(NULL)
          }

          indicator <- as.numeric(value == "yes")
          result <- survey_mean_result(dt, indicator, binary = TRUE)
          as.data.table(c(
            list(
              nyts_survey_year = year_i,
              column_name = col,
              indicator = label
            ),
            survey_result_columns(result, "prevalence", pct = TRUE),
            list(n_respondents = nrow(dt))
          ))
        }),
        fill = TRUE
      )
    }
  ),
  fill = TRUE
)
if (nrow(derived_current_trends) > 0L) {
  derived_current_trends[,
    methodological_era := nyts_methodological_era(nyts_survey_year)
  ]
}

pair_index <- combn(seq_along(use_cols), 2, simplify = FALSE)
pair_trends <- rbindlist(
  lapply(pair_index, function(idx) {
    col_a <- use_cols[idx[1]]
    col_b <- use_cols[idx[2]]
    prod_a <- product_lookup[use_col == col_a, product]
    prod_b <- product_lookup[use_col == col_b, product]
    pair_name <- paste(prod_a, prod_b, sep = " + ")

    rbindlist(
      lapply(sort(unique(use_dt$nyts_survey_year)), function(year_i) {
        dt <- use_dt[nyts_survey_year == year_i]
        available <- any(!is.na(dt[[col_a]])) && any(!is.na(dt[[col_b]]))

        if (!available) {
          return(NULL)
        }

        both <- fifelse(dt[[col_a]] == 1 & dt[[col_b]] == 1, 1, 0)
        any_pair <- fifelse(dt[[col_a]] == 1 | dt[[col_b]] == 1, 1, 0)
        pair_users <- any_pair == 1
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
            product_a = prod_a,
            product_b = prod_b,
            pair = pair_name
          ),
          survey_result_columns(both_result, "co_use_prevalence", pct = TRUE),
          survey_result_columns(
            overlap_result,
            "pair_user_overlap",
            pct = TRUE
          ),
          list(
            n_both = sum(both == 1, na.rm = TRUE),
            n_any_pair = sum(any_pair == 1, na.rm = TRUE),
            n_respondents = nrow(dt)
          )
        ))
      }),
      fill = TRUE
    )
  }),
  fill = TRUE
)

setorder(pair_trends, pair, nyts_survey_year)
pair_trends[, methodological_era := nyts_methodological_era(nyts_survey_year)]

latest_year <- max(pair_trends$nyts_survey_year, na.rm = TRUE)
latest_pairs <- pair_trends[
  nyts_survey_year == latest_year,
  .(
    product_a,
    product_b,
    pair,
    co_use_prevalence_pct,
    pair_user_overlap_pct,
    n_both,
    n_any_pair
  )
][order(-co_use_prevalence_pct)]

top_pairs <- latest_pairs[co_use_prevalence_pct > 0][1:min(.N, 12), pair]
top_pair_trends <- pair_trends[pair %in% top_pairs]

assert_no_unweighted_estimation(count_trends)
assert_no_unweighted_estimation(academic_count_trends)
assert_no_unweighted_estimation(derived_current_trends)
assert_no_unweighted_estimation(pair_trends)

fwrite(count_trends, file.path(output_dir, "nyts_multiuse_count_trends.csv"))
if (nrow(academic_count_trends) > 0L) {
  fwrite(
    academic_count_trends,
    file.path(output_dir, "nyts_academic_product_family_count_trends.csv")
  )
}
if (nrow(derived_current_trends) > 0L) {
  fwrite(
    derived_current_trends,
    file.path(output_dir, "nyts_academic_current_use_indicator_trends.csv")
  )
}
fwrite(pair_trends, file.path(output_dir, "nyts_pairwise_co_use_trends.csv"))
fwrite(
  latest_pairs,
  file.path(output_dir, sprintf("nyts_pairwise_co_use_%s.csv", latest_year))
)

count_plot <- ggplot(
  count_trends,
  aes(
    x = nyts_survey_year,
    y = prevalence_pct,
    color = multiuse_category,
    group = multiuse_category
  )
) +
  geom_line(linewidth = 0.9) +
  geom_point(size = 1.5) +
  nyts_method_break_layers(count_trends$nyts_survey_year) +
  scale_x_continuous(breaks = sort(unique(count_trends$nyts_survey_year))) +
  scale_y_continuous(labels = label_percent(scale = 1, accuracy = 0.1)) +
  labs(
    title = "Number of Tobacco and Nicotine Products Used in the Past 30 Days",
    subtitle = "Weighted percentage of respondents by number of currently used products",
    x = "Survey year",
    y = "Respondents (%)",
    color = "Current use",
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
    plot.title = element_text(face = "bold")
  )

academic_count_plot <- NULL
if (nrow(academic_count_trends) > 0L) {
  academic_count_plot <- ggplot(
    academic_count_trends,
    aes(
      x = nyts_survey_year,
      y = prevalence_pct,
      color = academic_count_category,
      group = academic_count_category
    )
  ) +
    geom_line(linewidth = 0.9) +
    geom_point(size = 1.5) +
    nyts_method_break_layers(academic_count_trends$nyts_survey_year) +
    scale_x_continuous(
      breaks = sort(unique(academic_count_trends$nyts_survey_year))
    ) +
    scale_y_continuous(labels = label_percent(scale = 1, accuracy = 0.1)) +
    labs(
      title = "Academic Product-Family Count in the Past 30 Days",
      subtitle = "Weighted percentage of respondents using 0, 1, 2, or 3+ mutually cautious product families",
      x = "Survey year",
      y = "Respondents (%)",
      color = "Current use",
      caption = paste0(
        "Source: harmonized NYTS repeated cross-section, ",
        year_caption,
        ". Oral products contribute at most one product-family count.\n",
        nyts_method_break_caption()
      )
    ) +
    theme_minimal(base_size = 11) +
    theme(
      panel.grid.minor = element_blank(),
      axis.text.x = element_text(angle = 45, hjust = 1),
      plot.title = element_text(face = "bold")
    )
}

derived_current_plot <- NULL
if (nrow(derived_current_trends) > 0L) {
  derived_current_plot <- ggplot(
    derived_current_trends,
    aes(
      x = nyts_survey_year,
      y = prevalence_pct,
      color = indicator,
      group = indicator
    )
  ) +
    geom_line(linewidth = 0.9) +
    geom_point(size = 1.5) +
    nyts_method_break_layers(derived_current_trends$nyts_survey_year) +
    scale_x_continuous(
      breaks = sort(unique(derived_current_trends$nyts_survey_year))
    ) +
    scale_y_continuous(labels = label_percent(scale = 1, accuracy = 0.1)) +
    labs(
      title = "Academic and Synthetic Current-Use Indicators",
      subtitle = "Weighted percentage of respondents with current use in derived product classes",
      x = "Survey year",
      y = "Respondents (%)",
      color = "Indicator",
      caption = paste0(
        "Source: harmonized NYTS repeated cross-section, ",
        year_caption,
        ". Indicator availability varies by survey year.\n",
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
}

pair_trend_plot <- ggplot(
  top_pair_trends,
  aes(
    x = nyts_survey_year,
    y = co_use_prevalence_pct,
    color = pair,
    group = pair
  )
) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 1.4) +
  nyts_method_break_layers(top_pair_trends$nyts_survey_year) +
  scale_x_continuous(breaks = sort(unique(top_pair_trends$nyts_survey_year))) +
  scale_y_continuous(labels = label_percent(scale = 1, accuracy = 0.1)) +
  labs(
    title = "Most Common Product Co-Use Pairs",
    subtitle = paste0(
      "Top pairs in ",
      latest_year,
      "; weighted percentage using both products in the past 30 days"
    ),
    x = "Survey year",
    y = "Co-use prevalence (%)",
    color = "Product pair",
    caption = paste0(
      "Source: harmonized NYTS repeated cross-section, ",
      year_caption,
      ".\n",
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

heat_dt <- rbind(
  latest_pairs[,
    .(
      product_x = product_a,
      product_y = product_b,
      co_use_prevalence_pct,
      pair_user_overlap_pct
    )
  ],
  latest_pairs[,
    .(
      product_x = product_b,
      product_y = product_a,
      co_use_prevalence_pct,
      pair_user_overlap_pct
    )
  ]
)

product_order <- sort(unique(c(heat_dt$product_x, heat_dt$product_y)))
heat_dt[, product_x := factor(product_x, levels = product_order)]
heat_dt[, product_y := factor(product_y, levels = rev(product_order))]

heat_plot <- ggplot(
  heat_dt,
  aes(x = product_x, y = product_y, fill = co_use_prevalence_pct)
) +
  geom_tile(color = "white", linewidth = 0.4) +
  geom_text(
    aes(
      label = ifelse(
        co_use_prevalence_pct > 0,
        sprintf("%.2f", co_use_prevalence_pct),
        ""
      )
    ),
    size = 2.8
  ) +
  scale_fill_gradient(
    low = "#F3F7F7",
    high = "#1F5D6D",
    labels = label_percent(scale = 1, accuracy = 0.1)
  ) +
  coord_equal() +
  labs(
    title = paste0("Pairwise Product Co-Use in ", latest_year),
    subtitle = "Weighted percentage of all respondents using both products in the past 30 days",
    x = NULL,
    y = NULL,
    fill = "Co-use (%)",
    caption = "Source: harmonized NYTS repeated cross-section."
  ) +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid = element_blank(),
    axis.text.x = element_text(angle = 45, hjust = 1),
    plot.title = element_text(face = "bold")
  )

ggsave(
  file.path(output_dir, "nyts_multiuse_count_trends.png"),
  count_plot,
  width = 11,
  height = 6.5,
  dpi = 300
)
if (!is.null(academic_count_plot)) {
  ggsave(
    file.path(output_dir, "nyts_academic_product_family_count_trends.png"),
    academic_count_plot,
    width = 11,
    height = 6.5,
    dpi = 300
  )
}
if (!is.null(derived_current_plot)) {
  ggsave(
    file.path(output_dir, "nyts_academic_current_use_indicator_trends.png"),
    derived_current_plot,
    width = 11,
    height = 6.5,
    dpi = 300
  )
}
ggsave(
  file.path(output_dir, "nyts_pairwise_co_use_top_pairs_trends.png"),
  pair_trend_plot,
  width = 12,
  height = 7,
  dpi = 300
)
ggsave(
  file.path(
    output_dir,
    sprintf("nyts_pairwise_co_use_heatmap_%s.png", latest_year)
  ),
  heat_plot,
  width = 9,
  height = 8,
  dpi = 300
)

message("Wrote multiuse count trends.")
message("Wrote pairwise co-use trends and plots.")
