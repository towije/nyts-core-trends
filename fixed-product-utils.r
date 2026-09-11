# Utilities for the common-product sensitivity; no files are read or written.

fixed_product_intersection <- function(availability, years) {
  if (!length(years) || !all(years %in% availability$nyts_survey_year)) {
    stop("Every basket year must be present in the availability audit.")
  }
  availability[nyts_survey_year %in% years,
    .(common = all(available), n_years = uniqueN(nyts_survey_year)), by = product_id
  ][common & n_years == length(unique(years)), product_id]
}

fixed_product_matrix <- function(dt, products) {
  if (!length(products)) stop("An empty product basket cannot be estimated.")
  cols <- paste0("synthetic__", products, "_current_use__past_30_day")
  if (!all(cols %in% names(dt))) stop("Missing required product columns.")
  out <- vapply(cols, function(col) {
    x <- dt[[col]]
    if (all(is.na(x))) stop("Structurally unavailable product in basket: ", col)
    if (any(!is.na(x) & !x %in% c("yes", "no"))) {
      stop("Unexpected current-use value in ", col)
    }
    as.integer(x == "yes")
  }, integer(nrow(dt)))
  matrix(out, nrow = nrow(dt), ncol = length(products), dimnames = list(NULL, products))
}

fixed_product_count <- function(mat, definition) {
  if (definition == "detailed") return(rowSums(mat))
  if (definition != "fda_cdc") stop("Unknown counting definition.")
  # Freeze the component indicators BEFORE constructing surveillance categories.
  # A category label alone would conceal changing smokeless/oral components.
  categories <- colnames(mat)
  categories[categories %in% c("smokeless", "snus")] <- "smokeless_tobacco"
  categories[categories %in% c("dissolvable", "oral_nicotine")] <- "other_oral_nicotine"
  grouped <- lapply(unique(categories), function(category) {
    as.integer(rowSums(mat[, categories == category, drop = FALSE]) > 0)
  })
  rowSums(do.call(cbind, grouped))
}

fixed_category_number <- function(products, definition) {
  mat <- matrix(1L, nrow = 1L, ncol = length(products), dimnames = list(NULL, products))
  as.integer(fixed_product_count(mat, definition))
}

fixed_survey_result <- function(design, x, domain = rep(TRUE, length(x)), binary = FALSE) {
  # Subset an already constructed wave design, preserving the domain variance.
  stopifnot(length(x) == nrow(design$variables), length(domain) == length(x))
  keep <- !is.na(x) & !is.na(domain) & domain
  if (!any(keep)) return(empty_survey_result("empty_domain"))
  design$variables$fixed_value <- as.numeric(x)
  subdesign <- design[keep, ]
  est <- survey::svymean(~fixed_value, subdesign)
  raw <- as.numeric(coef(est)[1L])
  se <- as.numeric(survey::SE(est)[1L])
  ci <- as.numeric(confint(est)[1L, ])
  status <- reliability_status(sum(keep), raw, se)
  list(
    estimate = if (status == "reportable") raw else NA_real_,
    estimate_raw = raw, se = se, ci_low = ci[1L], ci_high = ci[2L],
    rse_pct = if (raw != 0) 100 * se / abs(raw) else if (se == 0) 0 else Inf,
    n_unweighted_denominator = sum(keep),
    n_unweighted_numerator = if (binary) sum(x[keep] == 1) else NA_integer_,
    weighted_denominator = sum(weights(subdesign)), degf = survey::degf(subdesign),
    suppressed = status != "reportable", reliability_status = status,
    estimation_method = "survey_design_weight_strata_psu"
  )
}
