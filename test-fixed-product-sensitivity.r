# Regression checks for structural gaps, category-component changes, and baselines.
# Run after 160-fixed-product-sensitivity.r from the repository root.
source("survey-design-utils.r")
source("fixed-product-utils.r")

audit <- CJ(nyts_survey_year = 2021:2023, product_id = c("cigarette", "smokeless", "snus", "pipe"))
audit[, available := TRUE]
audit[product_id == "snus" & nyts_survey_year == 2021, available := FALSE]
audit[product_id == "pipe" & nyts_survey_year == 2022, available := FALSE]
stopifnot(setequal(fixed_product_intersection(audit, 2021:2023), c("cigarette", "smokeless")))
stopifnot(inherits(try(fixed_product_intersection(audit, 2020:2023), silent = TRUE), "try-error"))

# Adding snus must not change a frozen smokeless component even though the FDA
# category label is identical. Missing responses must never become zero counts.
mat <- cbind(cigarette = c(1L, 0L, 0L), smokeless = c(0L, 1L, NA_integer_), snus = c(1L, 1L, 0L))
stopifnot(identical(fixed_product_count(mat, "fda_cdc"), c(2, 1, NA_real_)),
  identical(fixed_product_count(mat[, c("cigarette", "smokeless")], "fda_cdc"), c(1, 1, NA_real_)))
mock <- data.table(synthetic__cigarette_current_use__past_30_day = c("no", "no"))
stopifnot(all(fixed_product_matrix(mock, "cigarette") == 0))
stopifnot(identical(dim(fixed_product_matrix(mock[1L], "cigarette")), c(1L, 1L)))
mock[, synthetic__cigarette_current_use__past_30_day := NA_character_]
stopifnot(inherits(try(fixed_product_matrix(mock, "cigarette"), silent = TRUE), "try-error"))

trends <- fread("figures/nyts_fixed_product_trends.csv")
changes <- fread("figures/nyts_fixed_product_endpoint_changes.csv")
baskets <- fread("figures/nyts_fixed_product_baskets.csv")
availability <- fread("figures/nyts_fixed_product_availability.csv")
samples <- fread("figures/nyts_fixed_product_sample_audit.csv")
stopifnot(all(samples$n_analysis > 0), all(samples$n_analysis <= samples$n_respondents),
  all(samples$n_analysis >= samples$n_respondents - samples$n_invalid_design - samples$n_missing_available_product))
for (id in unique(baskets$basket_id)) {
  b <- baskets[basket_id == id]
  ys <- as.integer(strsplit(b$years[1L], ";", fixed = TRUE)[[1L]])
  stopifnot(setequal(b[included == TRUE, product_id], fixed_product_intersection(availability, ys)))
}
stopifnot(all(trends[universe == "full_minus_fixed" & metric %in% c("any_use", "multiple", "three_plus", "mean_count", "mean_pair_count"), estimate_raw] >= -1e-10))
stopifnot(all(trends[universe == "full_minus_fixed" & n_full_indicators == n_fixed_indicators, abs(estimate_raw)] < 1e-10))
stopifnot(!any(changes$start_year < 2019 & changes$end_year >= 2019),
  !any(changes$start_year <= 2021 & changes$end_year > 2021))

# Reproduce existing independently generated outputs, not just internal identities.
baseline <- fread("figures/nyts_multiuse_count_trends.csv")
# Script 080 treats residual missing flags as zero. The sensitivity uses matched
# complete cases; baseline equivalence applies where no such flags are missing.
baseline <- baseline[nyts_survey_year %in% samples[n_missing_available_product == 0, nyts_survey_year]]
baseline[, metric := c("0 products" = "zero", "1 product" = "single", "2 products" = "dual", "3+ products" = "three_plus")[multiuse_category]]
check <- merge(trends[basket_id == "long_run" & definition == "detailed" & universe == "full" &
  denominator == "all_respondents" & metric %in% c("zero", "single", "dual", "three_plus")],
  baseline[, .(nyts_survey_year, metric, prevalence_raw_pct, prevalence_se_pct)], by = c("nyts_survey_year", "metric"))
stopifnot(nrow(check) == nrow(baseline), max(abs(check$estimate_raw - check$prevalence_raw_pct)) < 1e-8,
  max(abs(check$se - check$prevalence_se_pct)) < 1e-8)
official <- fread("figures/nyts_product_count_definition_sensitivity_trends.csv")
check <- merge(trends[basket_id == "long_run" & definition == "fda_cdc" & universe == "full" &
  denominator == "all_respondents" & metric == "multiple"], official, by = "nyts_survey_year")
stopifnot(nrow(check) == nrow(official), max(abs(check$estimate - check$official_multi_product_pct), na.rm = TRUE) < 1e-8)

# A domain must preserve the original wave design for its variance estimate.
mock <- data.frame(psu = 1:120, stratum = rep(1:12, each = 10), weight = rep(c(1, 2), 60))
des <- survey::svydesign(ids = ~psu, strata = ~stratum, weights = ~weight, data = mock)
x <- rep(0:3, 30)
domain <- seq_along(x) %% 3 != 0
des$variables$x <- x
expected <- survey::svymean(~x, des[domain, ])
actual <- fixed_survey_result(des, x, domain)
stopifnot(abs(actual$estimate_raw - coef(expected)[1L]) < 1e-12,
  abs(actual$se - survey::SE(expected)[1L]) < 1e-12)
message("Passed fixed-product basket, missingness, component, domain, baseline and contrast regression checks.")
