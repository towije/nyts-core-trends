# ------------------------------------------------------------------------------
# Shared NYTS survey-design estimators and reliability criteria
# ------------------------------------------------------------------------------

library(data.table)
library(survey)

options(survey.lonely.psu = "adjust")

survey_design_columns <- c("design__weight", "design__psu", "design__stratum")

nyts_methodological_breaks <- function(years = NULL) {
  breaks <- data.table(
    nyts_survey_year = c(2019L, 2021L),
    method_break = c(
      "2019 electronic administration",
      "2021 COVID-era administration"
    ),
    plot_label = c("2019 mode", "2021 COVID"),
    comparability_note = c(
      paste(
        "NYTS changed from paper-and-pencil administration to electronic",
        "in-school data collection; CDC noted that changes to mode, preambles,",
        "and product images could affect estimates."
      ),
      paste(
        "NYTS was administered online during emergency COVID-19 protocols,",
        "with students participating at school, at home, or elsewhere; CDC",
        "cautioned that 2021 results cannot be compared with previous NYTS",
        "survey results."
      )
    ),
    source = c(
      "CDC MMWR Surveillance Summaries 2019;68(12)",
      "CDC MMWR Surveillance Summaries 2022;71(5)"
    ),
    doi = c(
      "https://doi.org/10.15585/mmwr.ss6812a1",
      "https://doi.org/10.15585/mmwr.ss7105a1"
    )
  )

  if (!is.null(years)) {
    breaks <- breaks[nyts_survey_year %in% years]
  }

  breaks[]
}

nyts_methodological_era <- function(years) {
  fcase(
    years <= 2018L,
    "1999-2018 paper-and-pencil era",
    years %in% c(2019L, 2020L),
    "2019-2020 electronic in-school era",
    years == 2021L,
    "2021 COVID-era online administration",
    years >= 2022L,
    "2022-2025 post-COVID-era electronic era",
    default = NA_character_
  )
}

nyts_method_break_caption <- function() {
  paste0(
    "Dotted lines mark NYTS method breaks: 2019 electronic administration; ",
    "2021 COVID-era online administration.\n",
    "Interpret adjacent-wave changes across these breaks cautiously."
  )
}

nyts_method_break_layers <- function(years) {
  breaks <- nyts_methodological_breaks(years)
  if (nrow(breaks) == 0L) {
    return(list())
  }

  list(
    ggplot2::geom_vline(
      data = breaks,
      ggplot2::aes(xintercept = nyts_survey_year),
      inherit.aes = FALSE,
      linetype = "dotted",
      linewidth = 0.45,
      color = "#585858"
    )
  )
}

check_survey_design_columns <- function(dt) {
  missing_cols <- setdiff(survey_design_columns, names(dt))
  if (length(missing_cols) > 0L) {
    stop(
      "Missing required survey design columns: ",
      paste(missing_cols, collapse = ", ")
    )
  }
  invisible(TRUE)
}

empty_survey_result <- function(status = "not_available") {
  list(
    estimate = NA_real_,
    estimate_raw = NA_real_,
    se = NA_real_,
    ci_low = NA_real_,
    ci_high = NA_real_,
    rse_pct = NA_real_,
    n_unweighted_denominator = 0L,
    n_unweighted_numerator = NA_integer_,
    weighted_denominator = NA_real_,
    degf = NA_real_,
    suppressed = TRUE,
    reliability_status = status,
    estimation_method = "survey_design_weight_strata_psu"
  )
}

reliability_status <- function(n_unweighted_denominator, estimate, se) {
  if (n_unweighted_denominator < 50L) {
    return("suppressed_unweighted_denominator_lt_50")
  }

  if (is.na(estimate) || is.na(se)) {
    return("suppressed_uncertainty_unavailable")
  }

  rse <- if (abs(estimate) > 0) {
    100 * se / abs(estimate)
  } else if (se == 0) {
    0
  } else {
    Inf
  }

  if (is.finite(rse) && rse > 30) {
    return("suppressed_rse_gt_30")
  }
  if (!is.finite(rse)) {
    return("suppressed_rse_gt_30")
  }

  "reportable"
}

survey_mean_result <- function(dt, x, binary = FALSE) {
  check_survey_design_columns(dt)

  x <- suppressWarnings(as.numeric(x))
  ok <- !is.na(x) &
    !is.na(dt$design__weight) &
    suppressWarnings(as.numeric(dt$design__weight)) > 0 &
    !is.na(dt$design__psu) &
    !is.na(dt$design__stratum)

  if (!any(ok)) {
    return(empty_survey_result())
  }

  analysis_dt <- data.table(
    estimate_value = x[ok],
    weight = suppressWarnings(as.numeric(dt$design__weight[ok])),
    psu = dt$design__psu[ok],
    stratum = dt$design__stratum[ok]
  )

  n_unweighted_denominator <- nrow(analysis_dt)
  n_unweighted_numerator <- if (binary) {
    as.integer(sum(analysis_dt$estimate_value == 1, na.rm = TRUE))
  } else {
    NA_integer_
  }
  weighted_denominator <- sum(analysis_dt$weight, na.rm = TRUE)

  des <- svydesign(
    ids = ~psu,
    strata = ~stratum,
    weights = ~weight,
    data = analysis_dt,
    nest = TRUE
  )

  est <- tryCatch(
    svymean(~estimate_value, design = des, na.rm = TRUE),
    error = function(e) e
  )
  if (inherits(est, "error")) {
    out <- empty_survey_result("suppressed_uncertainty_unavailable")
    out$n_unweighted_denominator <- n_unweighted_denominator
    out$n_unweighted_numerator <- n_unweighted_numerator
    out$weighted_denominator <- weighted_denominator
    out$degf <- survey::degf(des)
    return(out)
  }

  estimate_raw <- as.numeric(coef(est)[1L])
  se <- as.numeric(SE(est)[1L])
  ci <- suppressWarnings(as.numeric(confint(est)[1L, ]))
  rse_pct <- if (abs(estimate_raw) > 0) {
    100 * se / abs(estimate_raw)
  } else if (!is.na(se) && se == 0) {
    0
  } else {
    Inf
  }
  status <- reliability_status(n_unweighted_denominator, estimate_raw, se)
  suppressed <- status != "reportable"

  list(
    estimate = if (suppressed) NA_real_ else estimate_raw,
    estimate_raw = estimate_raw,
    se = se,
    ci_low = ci[1L],
    ci_high = ci[2L],
    rse_pct = rse_pct,
    n_unweighted_denominator = as.integer(n_unweighted_denominator),
    n_unweighted_numerator = n_unweighted_numerator,
    weighted_denominator = weighted_denominator,
    degf = survey::degf(des),
    suppressed = suppressed,
    reliability_status = status,
    estimation_method = "survey_design_weight_strata_psu"
  )
}

survey_quantile_result <- function(dt, x, probs = 0.5) {
  check_survey_design_columns(dt)

  x <- suppressWarnings(as.numeric(x))
  ok <- !is.na(x) &
    !is.na(dt$design__weight) &
    suppressWarnings(as.numeric(dt$design__weight)) > 0 &
    !is.na(dt$design__psu) &
    !is.na(dt$design__stratum)

  if (!any(ok)) {
    return(empty_survey_result())
  }

  analysis_dt <- data.table(
    estimate_value = x[ok],
    weight = suppressWarnings(as.numeric(dt$design__weight[ok]))
  )
  setorder(analysis_dt, estimate_value)
  cumulative_weight <- cumsum(analysis_dt$weight) / sum(analysis_dt$weight)
  estimate_raw <- analysis_dt$estimate_value[which(cumulative_weight >= probs)[1L]]

  status <- if (nrow(analysis_dt) < 50L) {
    "suppressed_unweighted_denominator_lt_50"
  } else {
    "reportable"
  }
  suppressed <- status != "reportable"

  list(
    estimate = if (suppressed) NA_real_ else estimate_raw,
    estimate_raw = estimate_raw,
    se = NA_real_,
    ci_low = NA_real_,
    ci_high = NA_real_,
    rse_pct = NA_real_,
    n_unweighted_denominator = as.integer(nrow(analysis_dt)),
    n_unweighted_numerator = NA_integer_,
    weighted_denominator = sum(analysis_dt$weight, na.rm = TRUE),
    degf = NA_real_,
    suppressed = suppressed,
    reliability_status = status,
    estimation_method = "survey_weighted_quantile_no_se"
  )
}

survey_result_columns <- function(result, prefix, pct = FALSE) {
  out <- list(
    estimate = result$estimate,
    estimate_raw = result$estimate_raw,
    se = result$se,
    ci_low = result$ci_low,
    ci_high = result$ci_high,
    rse_pct = result$rse_pct,
    n_unweighted_denominator = result$n_unweighted_denominator,
    n_unweighted_numerator = result$n_unweighted_numerator,
    weighted_denominator = result$weighted_denominator,
    degf = result$degf,
    suppressed = result$suppressed,
    reliability_status = result$reliability_status,
    estimation_method = result$estimation_method
  )

  names(out) <- paste0(prefix, "_", names(out))
  out[[prefix]] <- result$estimate

  if (pct) {
    out[[paste0(prefix, "_pct")]] <- 100 * result$estimate
    out[[paste0(prefix, "_raw_pct")]] <- 100 * result$estimate_raw
    out[[paste0(prefix, "_se_pct")]] <- 100 * result$se
    out[[paste0(prefix, "_ci_low_pct")]] <- 100 * result$ci_low
    out[[paste0(prefix, "_ci_high_pct")]] <- 100 * result$ci_high
  }

  out
}

assert_no_unweighted_estimation <- function(dt) {
  method_cols <- grep("estimation_method", names(dt), value = TRUE)
  unweighted_methods <- unlist(
    lapply(method_cols, function(col) grep("unweighted", dt[[col]], value = TRUE)),
    use.names = FALSE
  )
  if (length(unweighted_methods) > 0L) {
    stop(
      "Unweighted estimation method found in final analysis output: ",
      paste(unique(unweighted_methods), collapse = ", ")
    )
  }
  invisible(TRUE)
}
