# ------------------------------------------------------------------------------
# title NYTS multi-product use trends
# Created by: Tomasz Jerzyński
# Date: 2026-06-02
# ------------------------------------------------------------------------------
rm(list = ls())
library(data.table)
library(ggplot2)
library(scales)
source("~/Dropbox/RFn/tonames.R")
# ------------------------------------------------------------------------------
# sessionInfo()
# ------------------------------------------------------------------------------
# eoh
# ------------------------------------------------------------------------------

root_dir <- getwd()
final_data_file <- file.path(
  root_dir,
  "data",
  "final",
  "nyts_1999_2023_crosssection.rds"
)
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
  x <- sub("__past_30_day_frequency__past_30_day$", "", x)
  x <- gsub("_", " ", x)
  x <- tools::toTitleCase(x)
  x <- gsub("^any Tobacco$", "Any Tobacco", x)
  x <- gsub("^e Cigarette$", "E-Cigarette", x)
  x
}

weighted_mean_binary <- function(indicator, weight) {
  ok <- !is.na(indicator)
  if (!any(ok)) {
    return(NA_real_)
  }

  w <- suppressWarnings(as.numeric(weight))
  weighted_ok <- ok & !is.na(w) & w > 0

  if (sum(weighted_ok) / sum(ok) >= 0.90) {
    return(sum(w[weighted_ok] * indicator[weighted_ok]) / sum(w[weighted_ok]))
  }

  mean(indicator[ok])
}

nyts <- as.data.table(readRDS(final_data_file))
harmonized_log <- fread(file.path(
  metadata_dir,
  "nyts_harmonized_yearly_log.csv"
))

product_cols <- grep(
  "__past_30_day_frequency__past_30_day$",
  names(nyts),
  value = TRUE
)
product_cols <- setdiff(
  product_cols,
  "any_tobacco__past_30_day_frequency__past_30_day"
)

source_quality <- harmonized_log[
  concept_id %in% product_cols,
  .(
    nyts_survey_year = year,
    concept_id,
    source_raw_name = raw_name,
    source_label,
    source_valid_for_current_use = !grepl(
      source_exclusion_pattern,
      tolower(source_label)
    )
  )
]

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
    design__weight
  )
]

for (i in seq_along(product_cols)) {
  col <- product_cols[i]
  use_col <- use_cols[i]
  src <- source_quality[concept_id == col]
  out <- rep(NA_real_, nrow(nyts))

  for (year_i in sort(unique(nyts$nyts_survey_year))) {
    year_rows <- nyts$nyts_survey_year == year_i
    src_year <- src[nyts_survey_year == year_i]

    if (
      nrow(src_year) == 0L || !isTRUE(src_year$source_valid_for_current_use[1L])
    ) {
      next
    }

    value <- nyts[[col]][year_rows]
    out[year_rows] <- fifelse(value %in% current_values, 1, 0)
  }

  use_dt[, (use_col) := out]
}

count_trends <- rbindlist(lapply(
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

    rbindlist(lapply(
      c("0 products", "1 product", "2 products", "3+ products"),
      function(cat_i) {
        indicator <- as.numeric(category == cat_i)
        data.table(
          nyts_survey_year = year_i,
          multiuse_category = cat_i,
          prevalence = weighted_mean_binary(indicator, dt$design__weight),
          prevalence_pct = 100 *
            weighted_mean_binary(indicator, dt$design__weight),
          n_products_available = length(available_cols),
          n_respondents = nrow(dt)
        )
      }
    ))
  }
))

setorder(count_trends, nyts_survey_year, multiuse_category)
count_trends[,
  multiuse_category := factor(
    multiuse_category,
    levels = c("0 products", "1 product", "2 products", "3+ products")
  )
]

pair_index <- combn(seq_along(use_cols), 2, simplify = FALSE)
pair_trends <- rbindlist(lapply(pair_index, function(idx) {
  col_a <- use_cols[idx[1]]
  col_b <- use_cols[idx[2]]
  prod_a <- product_lookup[use_col == col_a, product]
  prod_b <- product_lookup[use_col == col_b, product]
  pair_name <- paste(prod_a, prod_b, sep = " + ")

  rbindlist(lapply(sort(unique(use_dt$nyts_survey_year)), function(year_i) {
    dt <- use_dt[nyts_survey_year == year_i]
    available <- any(!is.na(dt[[col_a]])) && any(!is.na(dt[[col_b]]))

    if (!available) {
      return(NULL)
    }

    both <- fifelse(dt[[col_a]] == 1 & dt[[col_b]] == 1, 1, 0)
    any_pair <- fifelse(dt[[col_a]] == 1 | dt[[col_b]] == 1, 1, 0)
    pair_users <- any_pair == 1

    data.table(
      nyts_survey_year = year_i,
      product_a = prod_a,
      product_b = prod_b,
      pair = pair_name,
      co_use_prevalence = weighted_mean_binary(both, dt$design__weight),
      co_use_prevalence_pct = 100 *
        weighted_mean_binary(both, dt$design__weight),
      pair_user_overlap = weighted_mean_binary(
        both[pair_users],
        dt$design__weight[pair_users]
      ),
      pair_user_overlap_pct = 100 *
        weighted_mean_binary(both[pair_users], dt$design__weight[pair_users]),
      n_both = sum(both == 1, na.rm = TRUE),
      n_any_pair = sum(any_pair == 1, na.rm = TRUE),
      n_respondents = nrow(dt)
    )
  }))
}))

setorder(pair_trends, pair, nyts_survey_year)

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

fwrite(count_trends, file.path(output_dir, "nyts_multiuse_count_trends.csv"))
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
  scale_x_continuous(breaks = sort(unique(count_trends$nyts_survey_year))) +
  scale_y_continuous(labels = label_percent(scale = 1, accuracy = 0.1)) +
  labs(
    title = "Number of Tobacco and Nicotine Products Used in the Past 30 Days",
    subtitle = "Weighted percentage of respondents by number of currently used products",
    x = "Survey year",
    y = "Respondents (%)",
    color = "Current use",
    caption = "Source: harmonized NYTS repeated cross-section, 1999-2023. Product availability varies by year."
  ) +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    axis.text.x = element_text(angle = 45, hjust = 1),
    plot.title = element_text(face = "bold")
  )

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
    caption = "Source: harmonized NYTS repeated cross-section, 1999-2023."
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


# ------------------------------------------------------------------------------
# table
# ------------------------------------------------------------------------------
source("markdown_table.R")

t1 <- fread("figures/nyts_multiuse_count_trends.csv")
nnames(t1)
t1 <- t1[, c(1, 2, 4:6)]
t1[, prevalence_pct := round(prevalence_pct, 2)]
md_table(t1)

t1 <- fread("figures/nyts_pairwise_co_use_2023.csv")
nnames(t1)
t1 <- t1[, c(3:7)]
t1[, co_use_prevalence_pct := round(co_use_prevalence_pct, 2)]
t1[, pair_user_overlap_pct := round(pair_user_overlap_pct, 2)]
md_table(t1)

t1 <- fread("figures/nyts_pairwise_co_use_trends.csv")
nnames(t1)
t1 <- t1[, c(1, 4, 6, 8:11)]
t1[, co_use_prevalence_pct := round(co_use_prevalence_pct, 2)]
t1[, pair_user_overlap_pct := round(pair_user_overlap_pct, 2)]
md_table(t1)
