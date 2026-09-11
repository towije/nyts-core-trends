# Run after 090 and 170 from the repository root.
source("survey-design-utils.r")
source("common-frequency-utils.r")

# All exact days, including every band boundary, have independently specified targets.
expected <- c(0, rep(1.5, 2), rep(4, 3), rep(7.5, 4), rep(14.5, 10), rep(24.5, 10), 30)
stopifnot(identical(common_frequency_days(as.character(0:30)), expected))
expected_broad <- c(0, rep(1.5, 2), rep(6, 7), rep(14.5, 10), rep(24.5, 10), 30)
stopifnot(identical(common_frequency_days(as.character(0:30), broad_3_9 = TRUE), expected_broad))
stopifnot(identical(common_frequency_days(c("3_to_5_days", "6_9_days", "3_to_9_days"), broad_3_9 = TRUE), c(6, 6, 6)))
stopifnot(inherits(try(common_frequency_days("3_to_9_days"), silent = TRUE), "try-error"))
for (invalid in c("-1", "31", "2.5", "unknown")) {
  stopifnot(inherits(try(common_frequency_days(invalid), silent = TRUE), "try-error"))
}
stopifnot(identical(common_frequency_days(c(NA_character_, "0_days", "all_30_days")), c(0, 0, 30)),
  all(is.na(common_frequency_days(c("30", NA_character_), available = FALSE))))

audit <- fread("figures/nyts_common_scale_frequency_audit.csv")
trends <- fread("figures/nyts_common_scale_frequency_trends.csv")
changes <- fread("figures/nyts_common_scale_frequency_endpoint_changes.csv")
stopifnot(all(audit$current_mismatches == 0), all(audit$high_frequency_mismatches == 0), all(audit$daily_mismatches == 0))
stopifnot(all(audit$n_available == audit$n_source_missing + audit$n_exact + audit$n_categorical))
stopifnot(all(audit[available & n_exact == 0 & scale_id == "seven_historical_bands", n_values_changed] == 0))
stopifnot(!any(changes$start_year < 2019 & changes$end_year >= 2019),
  !any(changes$start_year <= 2021 & changes$end_year > 2021))

baseline <- fread("figures/nyts_frequency_intensity_trends.csv")
for (denom in c("all_respondents", "current_product_users")) {
  prefix <- if (denom == "all_respondents") "mean_days_all" else "mean_days_users"
  b <- baseline[, .(product_id, nyts_survey_year, expected_raw = get(paste0(prefix, "_estimate_raw")),
    expected_se = get(paste0(prefix, "_se")), expected_n = get(paste0(prefix, "_n_unweighted_denominator")))]
  z <- merge(trends[specification == "primary" & denominator == denom], b, by = c("product_id", "nyts_survey_year"))
  stopifnot(nrow(z) == nrow(b), identical(is.na(z$estimate_raw), is.na(z$expected_raw)),
    max(abs(z$estimate_raw - z$expected_raw), na.rm = TRUE) < 1e-10,
    max(abs(z$se - z$expected_se), na.rm = TRUE) < 1e-10,
    all(z$n_unweighted_denominator == z$expected_n))
}
wide <- dcast(trends, product_id + nyts_survey_year + denominator ~ specification, value.var = "estimate_raw")
stopifnot(max(abs(wide$common_scale - wide$primary - wide$common_minus_primary), na.rm = TRUE) < 1e-10)
den <- trends[, .(n_distinct = uniqueN(n_unweighted_denominator)), by = .(product_id, nyts_survey_year, denominator)]
stopifnot(all(den$n_distinct == 1L))
unavailable <- merge(trends, audit[available == FALSE, .(product_id, nyts_survey_year)], by = c("product_id", "nyts_survey_year"))
stopifnot(all(is.na(unavailable$estimate_raw)), all(unavailable$n_unweighted_denominator == 0))

# Paired uncertainty on a small survey: constant +0.5-day recoding must have zero
# difference variance even though both component means have nonzero variances.
dt <- data.table(design__psu = 1:120, design__stratum = rep(1:12, each = 10), design__weight = rep(c(1, 2), 60))
x <- rep(c(1, 7), 60)
y <- common_frequency_days(as.character(x))
delta <- survey_mean_result(dt, y - x)
stopifnot(delta$se < 1e-12, abs(delta$estimate_raw - .5) < 1e-12)
message("Passed common-scale boundary, missingness, baseline, paired-difference and threshold-invariance checks.")
