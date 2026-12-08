# ------------------------------------------------------------------------------
# title NYTS daily use trends by product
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

daily_values <- c("30", "all_30_days")
valid_day_values <- c(
  as.character(0:30),
  "0_days",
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

nyts <- as.data.table(readRDS(final_data_file))
year_caption <- paste(range(nyts$nyts_survey_year), collapse = "-")
log_file <- file.path(metadata_dir, "nyts_harmonized_yearly_log.csv")
harmonized_log <- fread(log_file)

p30_cols <- grep(
  "__past_30_day_frequency__past_30_day$",
  names(nyts),
  value = TRUE
)
if (length(p30_cols) == 0L) {
  stop("No past-30-day frequency columns found in final dataset.")
}

source_quality <- harmonized_log[
  concept_id %in% p30_cols,
  .(
    nyts_survey_year = year,
    concept_id,
    source_raw_name = raw_name,
    source_label,
    source_valid_for_daily_trend = !grepl(
      source_exclusion_pattern,
      tolower(source_label)
    )
  )
]

trend <- rbindlist(lapply(p30_cols, function(col) {
  source_dt <- source_quality[concept_id == col]

  rbindlist(lapply(sort(unique(nyts$nyts_survey_year)), function(year_i) {
    dt <- nyts[nyts_survey_year == year_i]
    src <- source_dt[nyts_survey_year == year_i]

    if (nrow(src) == 0L || !isTRUE(src$source_valid_for_daily_trend[1L])) {
      result <- empty_survey_result("source_not_valid_for_daily_trend")
      row <- c(
        list(
          nyts_survey_year = year_i,
          concept_id = col,
          product = pretty_product(col)
        ),
        survey_result_columns(result, "prevalence_daily", pct = TRUE),
        list(
          n_valid = 0L,
          n_denominator = nrow(dt),
          n_daily = 0L,
          source_raw_name = if (nrow(src) == 0L) {
            NA_character_
          } else {
            src$source_raw_name[1L]
          },
          source_label = if (nrow(src) == 0L) {
            NA_character_
          } else {
            src$source_label[1L]
          }
        )
      )
      row$prevalence_daily_estimation_method <- "source_not_valid_for_daily_trend"
      return(as.data.table(row))
    }

    value <- dt[[col]]
    valid <- value %in% valid_day_values
    daily <- fifelse(valid, as.numeric(value %in% daily_values), NA_real_)
    estimate <- survey_mean_result(dt, daily, binary = TRUE)

    as.data.table(c(
      list(
        nyts_survey_year = year_i,
        concept_id = col,
        product = pretty_product(col)
      ),
      survey_result_columns(estimate, "prevalence_daily", pct = TRUE),
      list(
        n_valid = sum(valid),
        n_denominator = nrow(dt),
        n_daily = sum(daily == 1, na.rm = TRUE),
        source_raw_name = src$source_raw_name[1L],
        source_label = src$source_label[1L]
      )
    ))
  }))
}))

trend[, product := factor(product, levels = unique(product[order(concept_id)]))]
setorder(trend, product, nyts_survey_year)
trend[, methodological_era := nyts_methodological_era(nyts_survey_year)]

trend_file <- file.path(output_dir, "nyts_daily_use_trends_all_products.csv")
assert_no_unweighted_estimation(trend)
fwrite(trend, trend_file)

plot_dt <- trend[
  !is.na(prevalence_daily_pct) &
    n_valid > 0 &
    prevalence_daily_suppressed == FALSE
]

facet_plot <- ggplot(
  plot_dt,
  aes(x = nyts_survey_year, y = prevalence_daily_pct, group = product)
) +
  geom_line(linewidth = 0.7, color = "#2C6E7F") +
  geom_point(size = 1.6, color = "#2C6E7F") +
  nyts_method_break_layers(plot_dt$nyts_survey_year) +
  facet_wrap(~product, scales = "free_y", ncol = 3) +
  scale_x_continuous(breaks = sort(unique(plot_dt$nyts_survey_year))) +
  scale_y_continuous(labels = label_percent(scale = 1, accuracy = 0.1)) +
  expand_limits(y = 0) +
  labs(
    title = "Daily Use of Tobacco and Nicotine Products Among NYTS Respondents",
    subtitle = "Weighted percentage of all respondents reporting use on all 30 of the past 30 days; incompatible source items are omitted",
    x = "Survey year",
    y = "Daily use (%)",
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
    strip.text = element_text(face = "bold"),
    plot.title = element_text(face = "bold")
  )

line_plot <- ggplot(
  plot_dt,
  aes(
    x = nyts_survey_year,
    y = prevalence_daily_pct,
    color = product,
    group = product
  )
) +
  geom_line(linewidth = 0.8, alpha = 0.9) +
  geom_point(size = 1.4, alpha = 0.9) +
  nyts_method_break_layers(plot_dt$nyts_survey_year) +
  scale_x_continuous(breaks = sort(unique(plot_dt$nyts_survey_year))) +
  scale_y_continuous(labels = label_percent(scale = 1, accuracy = 0.1)) +
  expand_limits(y = 0) +
  labs(
    title = "Daily Use Trends by Product",
    subtitle = "Weighted percentage of all respondents reporting use on all 30 of the past 30 days",
    x = "Survey year",
    y = "Daily use (%)",
    color = "Product",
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

facet_file <- file.path(
  output_dir,
  "nyts_daily_use_trends_all_products_faceted.png"
)
line_file <- file.path(
  output_dir,
  "nyts_daily_use_trends_all_products_lines.png"
)

ggsave(facet_file, facet_plot, width = 12, height = 10, dpi = 300)
ggsave(line_file, line_plot, width = 12, height = 7, dpi = 300)

message("Wrote trend data: ", trend_file)
message("Wrote faceted plot: ", facet_file)
message("Wrote line plot: ", line_file)
