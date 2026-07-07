# ------------------------------------------------------------------------------
# title NYTS product-use frequency and intensity trends
# Created by: Tomasz Jerzyński
# Date: 2026-07-02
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

pretty_product <- function(x) {
  x <- gsub("_", " ", x)
  x <- tools::toTitleCase(x)
  x <- gsub("^[eE] Cigarette$", "E-Cigarette", x)
  x <- gsub("^Nicotine Pouch$", "Nicotine Pouch", x)
  x
}

weighted_mean_numeric <- function(x, weight) {
  ok <- !is.na(x)
  if (!any(ok)) {
    return(list(estimate = NA_real_, method = NA_character_))
  }

  w <- suppressWarnings(as.numeric(weight))
  weighted_ok <- ok & !is.na(w) & w > 0

  if (sum(weighted_ok) / sum(ok) >= 0.90) {
    return(list(
      estimate = sum(w[weighted_ok] * x[weighted_ok]) / sum(w[weighted_ok]),
      method = "weighted"
    ))
  }

  list(
    estimate = mean(x[ok]),
    method = "unweighted_weight_unavailable"
  )
}

weighted_quantile <- function(x, weight, probs = 0.5) {
  ok <- !is.na(x)
  if (!any(ok)) {
    return(NA_real_)
  }

  w <- suppressWarnings(as.numeric(weight))
  weighted_ok <- ok & !is.na(w) & w > 0

  if (sum(weighted_ok) / sum(ok) < 0.90) {
    return(as.numeric(quantile(x[ok], probs = probs, names = FALSE, type = 1)))
  }

  x <- x[weighted_ok]
  w <- w[weighted_ok]
  ord <- order(x)
  x <- x[ord]
  w <- w[ord]
  cum_w <- cumsum(w) / sum(w)
  x[which(cum_w >= probs)[1L]]
}

nyts <- as.data.table(readRDS(final_data_file))
year_caption <- paste(range(nyts$nyts_survey_year), collapse = "-")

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
  product_id = gsub(
    "^synthetic__|_use_frequency_days__past_30_day$",
    "",
    frequency_cols
  )
)
frequency_lookup[, product := pretty_product(product_id)]

trend <- rbindlist(lapply(seq_len(nrow(frequency_lookup)), function(i) {
  col <- frequency_lookup$column_name[i]
  product_id_i <- frequency_lookup$product_id[i]
  product_i <- frequency_lookup$product[i]

  rbindlist(lapply(sort(unique(nyts$nyts_survey_year)), function(year_i) {
    dt <- nyts[nyts_survey_year == year_i]
    days <- suppressWarnings(as.numeric(dt[[col]]))
    available <- !is.na(days)

    if (!any(available)) {
      return(data.table(
        nyts_survey_year = year_i,
        product_id = product_id_i,
        product = product_i,
        n_available = 0L,
        n_current_users = 0L,
        prevalence_current = NA_real_,
        prevalence_current_pct = NA_real_,
        mean_days_all = NA_real_,
        mean_days_users = NA_real_,
        median_days_users = NA_real_,
        daily_share_users = NA_real_,
        daily_share_users_pct = NA_real_,
        high_frequency_share_users = NA_real_,
        high_frequency_share_users_pct = NA_real_,
        estimation_method_all = NA_character_,
        estimation_method_users = NA_character_
      ))
    }

    days_available <- days[available]
    weight_available <- dt$design__weight[available]
    current <- as.numeric(days_available > 0)
    current_users <- days_available > 0

    prevalence <- weighted_mean_numeric(current, weight_available)
    mean_all <- weighted_mean_numeric(days_available, weight_available)

    if (any(current_users)) {
      days_users <- days_available[current_users]
      weight_users <- weight_available[current_users]
      mean_users <- weighted_mean_numeric(days_users, weight_users)
      median_users <- weighted_quantile(days_users, weight_users, probs = 0.5)
      daily_users <- weighted_mean_numeric(as.numeric(days_users == 30), weight_users)
      high_frequency_users <- weighted_mean_numeric(as.numeric(days_users >= 20), weight_users)
    } else {
      mean_users <- list(estimate = NA_real_, method = NA_character_)
      median_users <- NA_real_
      daily_users <- list(estimate = NA_real_, method = NA_character_)
      high_frequency_users <- list(estimate = NA_real_, method = NA_character_)
    }

    data.table(
      nyts_survey_year = year_i,
      product_id = product_id_i,
      product = product_i,
      n_available = sum(available),
      n_current_users = sum(current_users),
      prevalence_current = prevalence$estimate,
      prevalence_current_pct = 100 * prevalence$estimate,
      mean_days_all = mean_all$estimate,
      mean_days_users = mean_users$estimate,
      median_days_users = median_users,
      daily_share_users = daily_users$estimate,
      daily_share_users_pct = 100 * daily_users$estimate,
      high_frequency_share_users = high_frequency_users$estimate,
      high_frequency_share_users_pct = 100 * high_frequency_users$estimate,
      estimation_method_all = mean_all$method,
      estimation_method_users = mean_users$method
    )
  }))
}))

setorder(trend, product, nyts_survey_year)
trend[, product := factor(product, levels = unique(product[order(product_id)]))]

plot_dt <- trend[n_available > 0]
latest_year <- max(plot_dt$nyts_survey_year, na.rm = TRUE)
latest_dt <- plot_dt[nyts_survey_year == latest_year]

trend_file <- file.path(output_dir, "nyts_frequency_intensity_trends.csv")
latest_file <- file.path(output_dir, sprintf("nyts_frequency_intensity_%s.csv", latest_year))
fwrite(trend, trend_file)
fwrite(latest_dt[order(-mean_days_all)], latest_file)

burden_plot <- ggplot(
  plot_dt,
  aes(x = nyts_survey_year, y = mean_days_all, group = product)
) +
  geom_line(linewidth = 0.7, color = "#2C6E7F") +
  geom_point(size = 1.5, color = "#2C6E7F") +
  facet_wrap(~ product, scales = "free_y", ncol = 3) +
  scale_x_continuous(breaks = sort(unique(plot_dt$nyts_survey_year))) +
  expand_limits(y = 0) +
  labs(
    title = "Population-Level Product Use Burden",
    subtitle = "Mean estimated days of use in the past 30 days among all respondents",
    x = "Survey year",
    y = "Mean days, all respondents",
    caption = paste0("Source: harmonized NYTS repeated cross-section, ", year_caption, ".")
  ) +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    axis.text.x = element_text(angle = 45, hjust = 1),
    strip.text = element_text(face = "bold"),
    plot.title = element_text(face = "bold")
  )

intensity_plot <- ggplot(
  plot_dt[n_current_users > 0],
  aes(x = nyts_survey_year)
) +
  geom_line(aes(y = mean_days_users, color = "Mean"), linewidth = 0.7) +
  geom_point(aes(y = mean_days_users, color = "Mean"), size = 1.4) +
  geom_line(aes(y = median_days_users, color = "Median"), linewidth = 0.7) +
  geom_point(aes(y = median_days_users, color = "Median"), size = 1.4) +
  facet_wrap(~ product, scales = "free_y", ncol = 3) +
  scale_x_continuous(breaks = sort(unique(plot_dt$nyts_survey_year))) +
  scale_color_manual(values = c("Mean" = "#2C6E7F", "Median" = "#9C5A2E")) +
  expand_limits(y = 0) +
  labs(
    title = "Product Use Intensity Among Current Users",
    subtitle = "Mean and median estimated days of use in the past 30 days among users of each product",
    x = "Survey year",
    y = "Days among current users",
    color = "Statistic",
    caption = paste0("Source: harmonized NYTS repeated cross-section, ", year_caption, ".")
  ) +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    axis.text.x = element_text(angle = 45, hjust = 1),
    strip.text = element_text(face = "bold"),
    plot.title = element_text(face = "bold")
  )

share_dt <- melt(
  plot_dt[n_current_users > 0],
  id.vars = c("nyts_survey_year", "product"),
  measure.vars = c("daily_share_users_pct", "high_frequency_share_users_pct"),
  variable.name = "measure",
  value.name = "share_pct"
)
share_dt[
  ,
  measure := fcase(
    measure == "daily_share_users_pct", "Daily use",
    measure == "high_frequency_share_users_pct", "20+ days",
    default = measure
  )
]

share_plot <- ggplot(
  share_dt,
  aes(x = nyts_survey_year, y = share_pct, color = measure, group = measure)
) +
  geom_line(linewidth = 0.7) +
  geom_point(size = 1.4) +
  facet_wrap(~ product, scales = "free_y", ncol = 3) +
  scale_x_continuous(breaks = sort(unique(share_dt$nyts_survey_year))) +
  scale_y_continuous(labels = label_percent(scale = 1, accuracy = 1)) +
  scale_color_manual(values = c("20+ days" = "#2C6E7F", "Daily use" = "#9C5A2E")) +
  expand_limits(y = 0) +
  labs(
    title = "High-Frequency Use Among Current Users",
    subtitle = "Weighted share of current users reporting use on 20+ days or all 30 days",
    x = "Survey year",
    y = "Current users (%)",
    color = "Frequency",
    caption = paste0("Source: harmonized NYTS repeated cross-section, ", year_caption, ".")
  ) +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    axis.text.x = element_text(angle = 45, hjust = 1),
    strip.text = element_text(face = "bold"),
    plot.title = element_text(face = "bold")
  )

scatter_plot <- ggplot(
  latest_dt[n_current_users > 0],
  aes(
    x = prevalence_current_pct,
    y = mean_days_users,
    label = product
  )
) +
  geom_point(size = 3, color = "#2C6E7F", alpha = 0.85) +
  geom_text(
    nudge_y = 0.75,
    size = 3,
    check_overlap = TRUE
  ) +
  scale_x_continuous(labels = label_percent(scale = 1, accuracy = 0.1)) +
  expand_limits(x = 0, y = 0) +
  labs(
    title = paste0("Current Use Prevalence and Intensity in ", latest_year),
    subtitle = "Products farther right are more prevalent; products higher up are used more frequently among users",
    x = "Current use prevalence (%)",
    y = "Mean days among current users",
    caption = "Source: harmonized NYTS repeated cross-section."
  ) +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold")
  )

ggsave(
  file.path(output_dir, "nyts_frequency_burden_mean_days_all_faceted.png"),
  burden_plot,
  width = 12,
  height = 10,
  dpi = 300
)
ggsave(
  file.path(output_dir, "nyts_frequency_intensity_users_mean_median_faceted.png"),
  intensity_plot,
  width = 12,
  height = 10,
  dpi = 300
)
ggsave(
  file.path(output_dir, "nyts_frequency_high_daily_share_users_faceted.png"),
  share_plot,
  width = 12,
  height = 10,
  dpi = 300
)
ggsave(
  file.path(output_dir, sprintf("nyts_frequency_prevalence_intensity_scatter_%s.png", latest_year)),
  scatter_plot,
  width = 9,
  height = 6.5,
  dpi = 300
)

message("Wrote frequency-intensity trend data: ", trend_file)
message("Wrote latest-year frequency-intensity data: ", latest_file)
message("Wrote frequency-intensity plots.")
