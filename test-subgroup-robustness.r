# Run after 180-subgroup-robustness.r from the repository root.
source("survey-design-utils.r")
source("fixed-product-utils.r")
source("subgroup-robustness-utils.r")

stopifnot(identical(subgroup_from_label(c("6th", "8th", "9th", "12th", "ungraded_other", NA), "school_level"),
  c("middle_school", "middle_school", "high_school", "high_school", NA_character_, NA_character_)))
old_map <- data.table(raw_value = c("1", "2"), raw_value_label = c("Female", "Male"))
new_map <- data.table(raw_value = c("01", "02"), raw_value_label = c("Male", "Female"))
stopifnot(identical(decode_subgroup(haven::labelled(c(1, 2, NA), c(Female = 1, Male = 2)), old_map, "sex"),
  c("female", "male", NA_character_)))
stopifnot(identical(decode_subgroup(c("1", "2", NA), old_map, "sex"), c("female", "male", NA_character_)),
  identical(decode_subgroup(c("1", "02", NA), new_map, "sex"), c("male", "female", NA_character_)),
  inherits(try(decode_subgroup("3", new_map, "sex"), silent = TRUE), "try-error"))
bad_map <- rbind(old_map, data.table(raw_value = "1", raw_value_label = "Male"))
stopifnot(inherits(try(decode_subgroup("1", bad_map, "sex"), silent = TRUE), "try-error"))

trends <- fread("figures/nyts_subgroup_trends.csv")
audit <- fread("figures/nyts_subgroup_demographic_audit.csv")
mapping <- fread("figures/nyts_subgroup_recovered_value_mapping.csv")
checks <- fread("figures/nyts_subgroup_endpoint_checks.csv")
stopifnot(all(mapping[nyts_survey_year == 1999 & dimension == "sex" & raw_value == "1", subgroup] == "female"),
  all(mapping[nyts_survey_year == 2013 & dimension == "sex" & raw_value == "1", subgroup] == "male"))
balance <- audit[, .(n = sum(n_subgroup), expected = unique(n_respondents), weight_pct = sum(weighted_share_pct)),
  by = .(nyts_survey_year, dimension)]
stopifnot(all(balance$n == balance$expected), all(abs(balance$weight_pct - 100) < 1e-8))
stopifnot(all(nyts_methodological_era(checks$start_year) == nyts_methodological_era(checks$end_year)),
  all(trends[suppressed == TRUE, is.na(estimate)]),
  all(trends[n_unweighted_denominator < 50, suppressed]))

# Reproduce independent primary point estimates and population-mean SEs.
baseline <- fread("figures/nyts_frequency_intensity_trends.csv")
for (suffix in c("mean_days_all", "mean_days_users")) {
  b <- baseline[, .(metric = paste0(product_id, "_", suffix), nyts_survey_year,
    expected = get(paste0(suffix, "_estimate_raw")), expected_se = get(paste0(suffix, "_se")))]
  z <- merge(trends[dimension == "overall" & endsWith(metric, suffix)], b, by = c("metric", "nyts_survey_year"))
  stopifnot(nrow(z) == nrow(trends[dimension == "overall" & endsWith(metric, suffix)]),
    identical(is.na(z$estimate_raw), is.na(z$expected)),
    max(abs(z$estimate_raw - z$expected), na.rm = TRUE) < 1e-8)
  if (suffix == "mean_days_all") stopifnot(max(abs(z$se - z$expected_se), na.rm = TRUE) < 1e-8)
}
full <- fread("figures/nyts_product_count_definition_sensitivity_trends.csv")
z <- merge(trends[dimension == "overall" & metric == "full_multiple"], full, by = "nyts_survey_year")
stopifnot(nrow(z) == nrow(full), max(abs(z$estimate - z$official_multi_product_pct), na.rm = TRUE) < 1e-8)
fixed <- fread("figures/nyts_fixed_product_trends.csv")
z <- merge(trends[dimension == "overall" & metric == "fixed_multiple"],
  fixed[basket_id == "contemporary" & definition == "fda_cdc" & universe == "fixed" & metric == "multiple" & denominator == "all_respondents",
    .(nyts_survey_year, expected = estimate_raw, expected_se = se)], by = "nyts_survey_year")
stopifnot(nrow(z) == length(unique(trends[metric == "fixed_multiple", nyts_survey_year])),
  max(abs(z$estimate_raw - z$expected)) < 1e-8, max(abs(z$se - z$expected_se)) < 1e-8)

# Independent direct survey-domain validation using final-year reported grade.
data <- as.data.table(readRDS("data/final/nyts_1999_2025_crosssection.rds"))[nyts_survey_year == 2025]
data[, w := as.numeric(design__weight)]
data[, x := as.numeric(synthetic__e_cigarette_use_frequency_days__past_30_day)]
des <- survey::svydesign(ids = ~design__psu, strata = ~design__stratum, weights = ~w, nest = TRUE, data = data)
for (g in c("middle_school", "high_school")) {
  grades <- if (g == "middle_school") c("6th", "7th", "8th") else c("9th", "10th", "11th", "12th")
  expected <- survey::svymean(~x, des[data$respondent__grade_school_level %in% grades, ])
  actual <- trends[nyts_survey_year == 2025 & dimension == "school_level" & subgroup == g & metric == "e_cigarette_mean_days_all"]
  stopifnot(nrow(actual) == 1L, abs(actual$estimate_raw - coef(expected)[1L]) < 1e-10,
    abs(actual$se - survey::SE(expected)[1L]) < 1e-10)
}
# The two classifications keep their own missingness exclusions.
stopifnot(audit[nyts_survey_year == 2025 & dimension == "school_level" & subgroup == "unclassified", n_subgroup] ==
  sum(!data$respondent__grade_school_level %in% c("6th", "7th", "8th", "9th", "10th", "11th", "12th")),
  audit[nyts_survey_year == 2025 & dimension == "sex" & subgroup == "unclassified", n_subgroup] == sum(is.na(data$respondent__sex)))
message("Passed subgroup decoding, exclusions, design-domain, baseline, suppression and era checks.")
