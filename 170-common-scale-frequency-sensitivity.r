# Common historical-category sensitivity for product-specific mean use-days.
# Run after 060 and 090: Rscript 170-common-scale-frequency-sensitivity.r
library(data.table)
library(ggplot2)
source("survey-design-utils.r")
source("common-frequency-utils.r")

files <- list.files("data/final", "^nyts_[0-9]{4}_[0-9]{4}_crosssection\\.rds$", full.names = TRUE)
if (!length(files)) stop("No final harmonized cross-section found.")
input_file <- files[which.max(as.integer(sub(".*_([0-9]{4})_crosssection\\.rds$", "\\1", files)))]
nyts <- as.data.table(readRDS(input_file))
years <- sort(unique(nyts$nyts_survey_year))
cols <- grep("^synthetic__.*_use_frequency_days__past_30_day$", names(nyts), value = TRUE)
products <- sub("_use_frequency_days__past_30_day$", "", sub("^synthetic__", "", cols))
if (!length(cols)) stop("No frequency-day columns found.")
dir.create("figures", showWarnings = FALSE)
dir.create("doc", showWarnings = FALSE)

mapping <- list()
audit_rows <- list()
estimate_rows <- list()
for (i in seq_along(products)) {
  product <- products[i]
  message("Estimating common-scale use-days: ", product)
  source_col <- paste0(product, "__past_30_day_frequency__past_30_day")
  if (!source_col %in% names(nyts)) stop("Missing source frequency column: ", source_col)
  active <- !is.na(nyts[[cols[i]]])
  # Use original category labels, never re-bin already assigned midpoint numbers.
  broad <- any(nyts[[source_col]][active] == "3_to_9_days", na.rm = TRUE)
  scale_id <- if (broad) "six_bands_3_to_9" else "seven_historical_bands"
  tokens <- c(as.character(0:30), names(frequency_category_midpoints))
  if (!broad) tokens <- setdiff(tokens, "3_to_9_days")
  mapping[[i]] <- data.table(product_id = product, scale_id = scale_id, source_value = tokens,
    primary_days = original_frequency_days(tokens), common_days = common_frequency_days(tokens, broad_3_9 = broad))
  for (year in years) {
    dt <- nyts[nyts_survey_year == year]
    primary <- as.numeric(dt[[cols[i]]])
    available <- !is.na(primary)
    source_value <- dt[[source_col]]
    common <- common_frequency_days(source_value, available = any(available), broad_3_9 = broad)
    common[!available] <- NA_real_
    reconstructed <- original_frequency_days(source_value, available = any(available))
    if (any(abs(primary[available] - reconstructed[available]) > 1e-12)) {
      stop("Source reconstruction disagrees with primary days for ", product, " in ", year)
    }
    audit_rows[[length(audit_rows) + 1L]] <- data.table(
      product_id = product, nyts_survey_year = year, source_column = source_col, scale_id = scale_id,
      available = any(available), n_respondents = nrow(dt), n_available = sum(available),
      n_source_missing = sum(available & is.na(source_value)),
      n_exact = sum(available & source_value %in% as.character(0:30)),
      n_categorical = sum(available & source_value %in% names(frequency_category_midpoints)),
      source_categories = paste(sort(unique(source_value[available & source_value %in% names(frequency_category_midpoints)])), collapse = ";"),
      n_values_changed = sum(primary != common, na.rm = TRUE),
      current_mismatches = sum((primary > 0) != (common > 0), na.rm = TRUE),
      high_frequency_mismatches = sum((primary >= 20) != (common >= 20), na.rm = TRUE),
      daily_mismatches = sum((primary == 30) != (common == 30), na.rm = TRUE))
    for (denominator in c("all_respondents", "current_product_users")) {
      keep <- available & if (denominator == "all_respondents") TRUE else !is.na(primary) & primary > 0
      values <- list(primary = primary[keep], common_scale = common[keep], common_minus_primary = common[keep] - primary[keep])
      results <- lapply(values, function(value) survey_mean_result(dt[keep], value))
      # RSE is unsuitable for a signed coding difference whose expectation can be
      # near zero. Retain the paired SE and require reportable component means.
      delta <- results$common_minus_primary
      delta$suppressed <- results$primary$suppressed || results$common_scale$suppressed || !is.finite(delta$se)
      delta$estimate <- if (delta$suppressed) NA_real_ else delta$estimate_raw
      delta$reliability_status <- if (delta$suppressed) "suppressed_component_or_uncertainty" else "reportable_paired_difference"
      results$common_minus_primary <- delta
      for (spec in names(results)) {
        estimate_rows[[length(estimate_rows) + 1L]] <- as.data.table(c(list(
          product_id = product, nyts_survey_year = year, scale_id = scale_id,
          denominator = denominator, specification = spec, unit = "use_days"), results[[spec]]))
      }
    }
  }
}
mapping <- rbindlist(mapping)
audit <- rbindlist(audit_rows)
trends <- rbindlist(estimate_rows)
trends[, methodological_era := nyts_methodological_era(nyts_survey_year)]
stopifnot(all(audit$current_mismatches == 0), all(audit$high_frequency_mismatches == 0), all(audit$daily_mismatches == 0))
assert_no_unweighted_estimation(trends)

# Descriptive endpoint changes stay inside administration eras. No pooled
# 1999-2025 slope or direct 2018-2019 / 2020-2021 contrast is reported.
changes <- trends[specification != "common_minus_primary" & n_unweighted_denominator > 0, {
  z <- .SD[order(nyts_survey_year)]
  if (nrow(z) < 2L) NULL else {
    first <- z[1L]; last <- z[.N]
    ok <- !first$suppressed & !last$suppressed
    change <- last$estimate_raw - first$estimate_raw
    se_change <- sqrt(first$se^2 + last$se^2)
    .(start_year = first$nyts_survey_year, end_year = last$nyts_survey_year,
      start_estimate = first$estimate, end_estimate = last$estimate,
      change = if (ok) change else NA_real_, change_raw = change, se = se_change,
      ci_low = if (ok) change - qnorm(.975) * se_change else NA_real_,
      ci_high = if (ok) change + qnorm(.975) * se_change else NA_real_,
      suppressed = !ok, estimation_method = "survey_design_independent_wave_contrast")
  }
}, by = .(product_id, scale_id, denominator, specification, methodological_era)]
outputs <- list(mapping = mapping, audit = audit, trends = trends, endpoint_changes = changes)
for (name in names(outputs)) fwrite(outputs[[name]], paste0("figures/nyts_common_scale_frequency_", name, ".csv"))

pretty_product <- function(x) {
  out <- tools::toTitleCase(gsub("_", " ", x))
  sub("^[eE] Cigarette$", "E-cigarette", out)
}
plot_dt <- copy(trends[specification != "common_minus_primary"])
plot_dt[, product := pretty_product(product_id)]
plot_dt[, specification := factor(specification, c("primary", "common_scale"), c("Primary: exact / historical midpoints", "Common historical scale"))]
for (denom in c("all_respondents", "current_product_users")) {
  p <- ggplot(plot_dt[denominator == denom], aes(nyts_survey_year, estimate, color = specification,
    group = interaction(specification, methodological_era))) +
    geom_line(linewidth = .65, na.rm = TRUE) + geom_point(size = 1.2, na.rm = TRUE) +
    nyts_method_break_layers(years) + facet_wrap(~product, scales = "free_y", ncol = 3) +
    scale_color_manual(values = c("#637887", "#B24728")) +
    scale_x_continuous(breaks = c(2000, 2010, 2019, 2025)) + expand_limits(y = 0) +
    labs(x = "Survey year", y = "Mean use-days in the past 30 days", color = NULL,
      title = if (denom == "all_respondents") "Mean use-days per respondent: common-scale sensitivity" else "Mean use-days among product users: common-scale sensitivity",
      subtitle = "Exact day counts mapped to fixed historical categories before midpoint assignment",
      caption = "Product-specific scales: seven bands, except six for bidis (3-9 days merged throughout).\nLines stop at administration-era boundaries; 2021 is isolated. Survey-design 95% CIs are in the tables.") +
    theme_minimal(base_size = 10) + theme(legend.position = "top", panel.grid.minor = element_blank())
  ggsave(paste0("figures/nyts_common_scale_frequency_", denom, ".png"), p, width = 12, height = 10, dpi = 180)
}

fmt <- function(x) ifelse(is.na(x), "Suppressed", sprintf("%.3f", x))
md_table <- function(dt) {
  dt <- as.data.frame(dt)
  paste(c(paste0("| ", paste(names(dt), collapse = " | "), " |"),
    paste0("| ", paste(rep("---", ncol(dt)), collapse = " | "), " |"),
    apply(dt, 1L, function(row) paste0("| ", paste(row, collapse = " | "), " |"))), collapse = "\n")
}
latest <- max(years)
latest_table <- dcast(trends[nyts_survey_year == latest & denominator == "all_respondents"], product_id ~ specification, value.var = "estimate")
latest_table <- latest_table[!is.na(primary), .(Product = pretty_product(product_id), `Primary mean days` = fmt(primary),
  `Common-scale mean days` = fmt(common_scale), `Difference, days` = fmt(common_minus_primary))]
anchors <- dcast(trends[product_id %in% c("cigarette", "e_cigarette") & nyts_survey_year %in% c(1999, 2018, 2019, 2021, latest) & denominator == "all_respondents"],
  product_id + nyts_survey_year ~ specification, value.var = "estimate")
anchors <- anchors[!is.na(primary), .(Product = pretty_product(product_id), Year = nyts_survey_year,
  `Primary mean days` = fmt(primary), `Common-scale mean days` = fmt(common_scale), `Difference, days` = fmt(common_minus_primary))]
change_table <- changes[product_id %in% c("cigarette", "e_cigarette") & denominator == "all_respondents",
  .(Product = pretty_product(product_id), Period = paste0(start_year, "-", end_year), Scale = specification,
    `Change in mean days` = fmt(change), `95% CI` = ifelse(is.na(change), "Suppressed", paste(fmt(ci_low), "to", fmt(ci_high))))]
largest <- trends[specification == "common_minus_primary" & denominator == "all_respondents" & !suppressed][which.max(abs(estimate))]
direction_check <- dcast(changes[product_id %in% c("cigarette", "e_cigarette") & denominator == "all_respondents"],
  product_id + start_year + end_year ~ specification, value.var = "change")
direction_check <- direction_check[!is.na(primary) & !is.na(common_scale)]
writeLines(c(
  "# Common-Scale Sensitivity for Mean Product Use-Days", "",
  "## Purpose and reference", "",
  "The primary frequency series retains exact 0-30-day responses and assigns midpoints to historical categorical responses. This sensitivity uses a fixed response scale over time for each product: exact responses are first placed into historical frequency bands, then assigned the same midpoint values as categorical responses. This follows the recategorization principle in [Sun, Mendez and Warner (2021), Trends in Nicotine Product Use Among US Adolescents, 1999-2020](https://jamanetwork.com/journals/jamanetworkopen/fullarticle/2783483), doi:10.1001/jamanetworkopen.2021.18788. Only the response-scale approach is adopted here; results remain product-specific use-days, with no risk weighting or cross-product total.", "",
  "## Fixed response scales", "",
  "The standard historical scale is 0, 1-2, 3-5, 6-9, 10-19, 20-29 and 30 days, assigned 0, 1.5, 4, 7.5, 14.5, 24.5 and 30 use-days. All products except bidis use these seven bands. Products measured only with exact responses use the same reference scale, without implying that those products were observed in earlier surveys.", "",
  "The retained bidi series includes a 3-9-day category. To avoid inventing a division within this category, bidis use 0, 1-2, 3-9, 10-19, 20-29 and 30 days throughout, with midpoints 0, 1.5, 6, 14.5, 24.5 and 30. Earlier narrower bidi categories are also coarsened. Thus scale membership is fixed within each product over time. The exact source categories and affected waves are exported in the audit; the mapping table covers every valid exact day and categorical token.", "",
  "The conversion reads original harmonized frequency responses, not synthetic midpoint numbers: an exact response of 4 days and a 3-5-day category can then be handled explicitly. Synthetic frequency availability gates every product-wave, so binary current-use-only items cannot acquire invented use-days. Source missingness in available items retains script 060's zero/no-reported-use convention, and structurally unavailable product-waves remain missing. This isolates response-scale sensitivity rather than changing sample composition or missing-data treatment.", "",
  "## Estimation and interpretation", "",
  "Both scales use identical respondents, weights, strata and PSUs within each product-wave. Means are reported for all respondents and conditional on current product use. The latter denominator is identical across scales because zero/nonzero status is preserved. The same survey estimator and user-subgroup convention as script 090 are used. CSVs include raw and reportable estimates, standard errors, normal 95% confidence intervals, denominators and reliability flags. Mean estimates are suppressed for denominators below 50 or RSE above 30%. Signed common-minus-primary differences use respondent-level differences, retaining paired covariance, and are reported only when both component means and uncertainty are available; RSE suppression is not applied to a signed near-zero difference.", "",
  "Within-era endpoint changes assume independent survey waves and use the sum of endpoint variances. Their intervals are descriptive and unadjusted for multiple comparisons. No endpoint contrasts cross the 2019 or 2021 administration breaks; 2021 is displayed separately. Common midpoints address response granularity, not changes in wording, recall, product recognition, administration mode, or the product universe. Midpoints remain approximations to unknown within-band frequency distributions.", "",
  "Use-days measure frequency of product use. Mean use-days per respondent combines prevalence and frequency among users; it does not measure nicotine dose, toxicant exposure, dependence, or health burden. Values are product-specific and should not be interpreted as risk-equivalent across products.", "",
  "## Long-run anchors and within-era changes", "", md_table(anchors), "", md_table(change_table), "",
  sprintf("Across reportable product-waves, the largest absolute population-mean recoding difference was %s days for %s in %s (common minus primary).", fmt(largest$estimate), pretty_product(largest$product_id), largest$nyts_survey_year), "",
  sprintf("The direction of the cigarette and e-cigarette endpoint changes agrees between scales in %s of %s reportable within-era comparisons. The primary and common-scale confidence intervals should still be consulted: agreement in direction is not evidence that every change differs from zero. The cigarette and e-cigarette series are unchanged before the introduction of exact responses; recoding newer observations alters their levels modestly while preserving the principal within-era patterns shown above.", sum(sign(direction_check$primary) == sign(direction_check$common_scale)), nrow(direction_check)), "",
  sprintf("## Product-specific comparison in %s", latest), "", md_table(latest_table), "",
  "![Mean use-days per respondent](../figures/nyts_common_scale_frequency_all_respondents.png)", "",
  "![Mean use-days among product users](../figures/nyts_common_scale_frequency_current_product_users.png)", "",
  "## Robust comparative anchors", "",
  sprintf("Respondent-level checks found %s current-use, %s 20+ day and %s daily-use classification mismatches across all available product-waves. Accordingly, current-use denominators and the existing 20+ day and daily indicators are preserved exactly by this recoding. Those threshold measures remain complementary anchors for interpreting mean-days trends.", sum(audit$current_mismatches), sum(audit$high_frequency_mismatches), sum(audit$daily_mismatches)), "",
  "## Reproduction and outputs", "",
  "Run `Rscript 170-common-scale-frequency-sensitivity.r` after scripts 060 and 090, then `Rscript test-common-scale-frequency.r` to verify band boundaries, structural missingness, baseline replication, paired differences and threshold invariance.", "",
  paste0("- `figures/nyts_common_scale_frequency_", names(outputs), ".csv`"),
  "- `figures/nyts_common_scale_frequency_all_respondents.png`",
  "- `figures/nyts_common_scale_frequency_current_product_users.png`", "",
  paste0("Generated from `", input_file, "`.")), "doc/10_common_scale_frequency_sensitivity.md")
message("Wrote common-scale mean-use-days sensitivity tables, figures and chapter.")
