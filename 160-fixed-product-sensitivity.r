# NYTS fixed-product/common-universe sensitivity analysis.
# Run from the repository root: Rscript 160-fixed-product-sensitivity.r
library(data.table)
library(ggplot2)
source("survey-design-utils.r")
source("fixed-product-utils.r")

final_files <- list.files("data/final", "^nyts_[0-9]{4}_[0-9]{4}_crosssection\\.rds$", full.names = TRUE)
if (!length(final_files)) stop("No final NYTS cross-section found.")
end_years <- as.integer(sub(".*_([0-9]{4})_crosssection\\.rds$", "\\1", final_files))
input_file <- final_files[which.max(end_years)]
nyts <- as.data.table(readRDS(input_file))
check_survey_design_columns(nyts)
years <- sort(unique(nyts$nyts_survey_year))
dir.create("figures", showWarnings = FALSE)
dir.create("doc", showWarnings = FALSE)

product_cols <- grep("^synthetic__.*_current_use__past_30_day$", names(nyts), value = TRUE)
product_cols <- product_cols[!grepl("^synthetic__(any_|fda_cdc_)", product_cols)]
products <- sub("_current_use__past_30_day$", "", sub("^synthetic__", "", product_cols))
product_labels <- c(
  cigarette = "Cigarettes", cigar = "Cigars", e_cigarette = "E-cigarettes",
  smokeless = "Smokeless tobacco", snus = "Snus", dissolvable = "Dissolvable tobacco",
  nicotine_pouch = "Nicotine pouches", oral_nicotine = "Broad oral nicotine",
  heated_tobacco = "Heated tobacco", hookah = "Hookah", pipe = "Pipe tobacco", bidis = "Bidis"
)
if (!all(products %in% names(product_labels))) stop("Add labels for new product indicators.")
availability <- rbindlist(lapply(years, function(year) {
  dt <- nyts[nyts_survey_year == year]
  data.table(nyts_survey_year = year, product_id = products, column_name = product_cols,
    n_respondents = nrow(dt),
    n_nonmissing = vapply(product_cols, function(col) sum(!is.na(dt[[col]])), integer(1L)))
}))
availability[, available := n_nonmissing > 0L]

# Periods are specified from measurement/mode history, never selected by outcomes.
# Contemporary starts in 2021 to retain pouch coverage; endpoint contrasts below
# isolate 2021 and only compare 2022 onward within the post-COVID method era.
periods <- list(
  long_run = years,
  pre_ecigarette = years[years <= 2013L],
  early_ecigarette = years[years >= 2014L & years <= 2018L],
  electronic = years[years >= 2019L & years <= 2020L],
  contemporary = years[years >= 2021L]
)
periods <- periods[lengths(periods) >= 2L]
baskets <- lapply(periods, function(ys) fixed_product_intersection(availability, ys))
if (any(lengths(baskets) < 2L)) stop("A common basket has fewer than two products.")
basket_manifest <- rbindlist(lapply(names(periods), function(id) {
  ys <- periods[[id]]
  data.table(basket_id = id, start_year = min(ys), end_year = max(ys),
    years = paste(ys, collapse = ";"), n_waves = length(ys),
    product_id = products, included = products %in% baskets[[id]],
    unavailable_years = vapply(products, function(p) paste(
      availability[product_id == p & nyts_survey_year %in% ys & !available, nyts_survey_year],
      collapse = ";"), character(1L)))
}))

# Define each estimand and denominator explicitly. Common full-universe-user
# denominators allow paired conditional gaps; own-user domains answer a different question.
metrics <- data.table(
  metric = c("any_use", "zero", "single", "dual", "three_plus", "multiple", "mean_count", "mean_pair_count",
    "multiple", "mean_count", "multiple", "mean_count"),
  denominator = c(rep("all_respondents", 8L), rep("universe_current_users", 2L), rep("full_universe_current_users", 2L)),
  unit = c(rep("percent", 6L), "products", "pairs", "percent", "products", "percent", "products")
)
metric_value <- function(count, metric) switch(metric,
  any_use = as.numeric(count > 0), zero = as.numeric(count == 0),
  single = as.numeric(count == 1), dual = as.numeric(count == 2),
  three_plus = as.numeric(count >= 3), multiple = as.numeric(count >= 2),
  mean_count = count, mean_pair_count = count * (count - 1) / 2)

rows <- list()
pair_rows <- list()
sample_rows <- list()
for (year in years) {
  message("Estimating common-product sensitivity: ", year)
  dt <- nyts[nyts_survey_year == year]
  full_products <- availability[nyts_survey_year == year & available, product_id]
  full_mat <- fixed_product_matrix(dt, full_products)
  weight <- suppressWarnings(as.numeric(dt$design__weight))
  valid_design <- is.finite(weight) & weight > 0 & !is.na(dt$design__psu) & !is.na(dt$design__stratum)
  # Identical respondent base for fixed/full estimates. Never turn residual NA into zero.
  valid <- valid_design & complete.cases(full_mat)
  if (!any(valid)) stop("No eligible respondents in ", year)
  sample_rows[[length(sample_rows) + 1L]] <- data.table(nyts_survey_year = year,
    n_respondents = nrow(dt), n_invalid_design = sum(!valid_design),
    n_missing_available_product = sum(!complete.cases(full_mat)), n_analysis = sum(valid))
  design <- survey::svydesign(ids = ~design__psu, strata = ~design__stratum,
    weights = ~analysis_weight, nest = TRUE,
    data = dt[valid, .(design__psu, design__stratum, analysis_weight = weight[valid])])
  full_mat <- full_mat[valid, , drop = FALSE]
  for (id in names(periods)[vapply(periods, function(ys) year %in% ys, logical(1L))]) {
    fixed_products <- baskets[[id]]
    stopifnot(all(fixed_products %in% full_products))
    fixed_mat <- full_mat[, fixed_products, drop = FALSE]
    for (definition in c("detailed", "fda_cdc")) {
      counts <- list(full = fixed_product_count(full_mat, definition), fixed = fixed_product_count(fixed_mat, definition))
      stopifnot(all(counts$fixed <= counts$full))
      for (m in seq_len(nrow(metrics))) {
        metric <- metrics$metric[m]
        denominator <- metrics$denominator[m]
        unit <- metrics$unit[m]
        values <- lapply(counts, metric_value, metric = metric)
        domains <- lapply(counts, function(count) switch(denominator,
          all_respondents = rep(TRUE, length(count)), universe_current_users = count > 0,
          full_universe_current_users = counts$full > 0))
        universes <- c("full", "fixed")
        if (denominator != "universe_current_users") {
          # Estimate the respondent-level difference so covariance is retained.
          values$full_minus_fixed <- values$full - values$fixed
          domains$full_minus_fixed <- domains$full
          universes <- c(universes, "full_minus_fixed")
        }
        for (universe in universes) {
          result <- fixed_survey_result(design, values[[universe]], domains[[universe]],
            binary = unit == "percent" && universe != "full_minus_fixed")
          rows[[length(rows) + 1L]] <- as.data.table(c(list(
            basket_id = id, nyts_survey_year = year, definition = definition, universe = universe,
            metric = metric, denominator = denominator, unit = unit,
            n_fixed_indicators = length(fixed_products), n_full_indicators = length(full_products),
            n_fixed_categories = fixed_category_number(fixed_products, definition),
            n_full_categories = fixed_category_number(full_products, definition)), result))
        }
      }
    }
    # All primitive pairs in the fixed basket are followed, not a changing top-pair selection.
    for (pair in combn(fixed_products, 2L, simplify = FALSE)) {
      both <- as.numeric(fixed_mat[, pair[1L]] == 1 & fixed_mat[, pair[2L]] == 1)
      either <- rowSums(fixed_mat[, pair, drop = FALSE]) > 0
      for (denominator in c("all_respondents", "pair_current_users")) {
        domain <- if (denominator == "all_respondents") rep(TRUE, length(both)) else either
        result <- fixed_survey_result(design, both, domain, binary = TRUE)
        pair_rows[[length(pair_rows) + 1L]] <- as.data.table(c(list(
          basket_id = id, nyts_survey_year = year, product_a = pair[1L], product_b = pair[2L],
          denominator = denominator, unit = "percent"), result))
      }
    }
  }
}
trends <- rbindlist(rows)
pairs <- rbindlist(pair_rows)
sample_audit <- rbindlist(sample_rows)
for (out in list(trends, pairs)) {
  # Estimates, SEs and CIs share a unit; raw values remain available for auditing.
  out[unit == "percent", c("estimate", "estimate_raw", "se", "ci_low", "ci_high") :=
    lapply(.SD, function(x) 100 * x), .SDcols = c("estimate", "estimate_raw", "se", "ci_low", "ci_high")]
  out[, methodological_era := nyts_methodological_era(nyts_survey_year)]
  assert_no_unweighted_estimation(out)
}
trends[universe == "full_minus_fixed" & unit == "percent", unit := "percentage_points"]

endpoint_contrast <- function(dt, groups) {
  dt[, {
    z <- .SD[order(nyts_survey_year)]
    if (nrow(z) < 2L) NULL else {
      a <- z[1L]; b <- z[.N]
      ok <- !a$suppressed & !b$suppressed
      delta <- b$estimate_raw - a$estimate_raw
      se_delta <- sqrt(a$se^2 + b$se^2)
      data.table(start_year = a$nyts_survey_year, end_year = b$nyts_survey_year,
        start_estimate = a$estimate, end_estimate = b$estimate,
        change = if (ok) delta else NA_real_, change_raw = delta, se = se_delta,
        ci_low = if (ok) delta - qnorm(.975) * se_delta else NA_real_,
        ci_high = if (ok) delta + qnorm(.975) * se_delta else NA_real_,
        suppressed = !ok, reliability_status = if (ok) "reportable_endpoints" else "suppressed_endpoint",
        estimation_method = "survey_design_independent_wave_contrast")
    }
  }, by = groups]
}
contrasts <- endpoint_contrast(trends,
  c("basket_id", "definition", "universe", "metric", "denominator", "unit", "methodological_era"))
pair_contrasts <- endpoint_contrast(pairs,
  c("basket_id", "product_a", "product_b", "denominator", "unit", "methodological_era"))

# Internal identities protect against basket leakage and changed denominators.
category_check <- trends[metric %in% c("zero", "single", "dual", "three_plus") & universe != "full_minus_fixed",
  .(total = sum(estimate_raw)), by = .(basket_id, nyts_survey_year, definition, universe)]
stopifnot(all(abs(category_check$total - 100) < 1e-8))
same_scope <- trends[n_fixed_indicators == n_full_indicators & universe == "full_minus_fixed"]
stopifnot(all(abs(same_scope$estimate_raw) < 1e-12))
stopifnot(!any(contrasts$start_year < 2019 & contrasts$end_year >= 2019),
  !any(contrasts$start_year < 2021 & contrasts$end_year >= 2021))

outputs <- list(availability = availability, baskets = basket_manifest, sample_audit = sample_audit,
  trends = trends, endpoint_changes = contrasts, pairwise = pairs, pairwise_changes = pair_contrasts)
for (name in names(outputs)) fwrite(outputs[[name]], paste0("figures/nyts_fixed_product_", name, ".csv"))

plot_data <- trends[definition == "fda_cdc" & universe %in% c("full", "fixed") &
  ((metric == "multiple" & denominator == "all_respondents") |
    (metric == "mean_count" & denominator == "universe_current_users"))]
plot_data[, panel := ifelse(metric == "multiple", "Multiple use (% of all respondents)", "Mean count among users of each universe")]
plot_data[, basket_label := paste0(basket_id, " (", n_fixed_indicators, " fixed indicators)")]
plot_data[, basket_label := factor(basket_label, paste0(names(baskets), " (", lengths(baskets), " fixed indicators)"))]
plot_data[, panel := factor(panel, c("Multiple use (% of all respondents)", "Mean count among users of each universe"))]
plot_data[, universe := factor(universe, c("full", "fixed"), c("Full wave universe", "Fixed basket"))]
plot_breaks <- plot_data[, {
  breaks <- nyts_methodological_breaks()
  breaks[nyts_survey_year >= min(.SD$nyts_survey_year) & nyts_survey_year <= max(.SD$nyts_survey_year)]
}, by = .(basket_label, panel)]
trend_plot <- ggplot(plot_data, aes(nyts_survey_year, estimate, color = universe,
  group = interaction(universe, methodological_era))) +
  geom_errorbar(aes(ymin = ifelse(suppressed, NA, ci_low), ymax = ifelse(suppressed, NA, ci_high)), width = .12, alpha = .45, na.rm = TRUE) +
  geom_line(linewidth = .65, na.rm = TRUE) + geom_point(size = 1.5, na.rm = TRUE) +
  facet_wrap(vars(basket_label, panel), scales = "free", ncol = 2) +
  geom_vline(data = plot_breaks, aes(xintercept = nyts_survey_year), inherit.aes = FALSE,
    linetype = "dotted", color = "#585858", linewidth = .4) +
  scale_x_continuous(breaks = function(limits) {
    ticks <- pretty(limits)
    unique(round(ticks[abs(ticks - round(ticks)) < 1e-7]))
  }) +
  scale_color_manual(values = c("#637887", "#B24728")) +
  labs(x = "Survey year", y = NULL, color = NULL,
    title = "Product breadth with measurement scope held constant",
    subtitle = "FDA/CDC category grouping; fixed underlying indicators within each basket; 95% CIs",
    caption = paste("Lines stop at administration-era boundaries. 2021 is shown separately.\n",
      "Conditional means use each universe's own users; paired comparisons on a common user denominator are in the CSV tables.")) +
  theme_minimal(base_size = 10) + theme(legend.position = "top", panel.grid.minor = element_blank())
ggsave("figures/nyts_fixed_product_sensitivity.png", trend_plot, width = 12, height = 16, dpi = 160)

md_table <- function(dt) {
  dt <- copy(dt)
  dt[, names(dt) := lapply(.SD, function(x) gsub("|", "\\|", as.character(x), fixed = TRUE))]
  paste(c(paste0("| ", paste(names(dt), collapse = " | "), " |"),
    paste0("| ", paste(rep("---", ncol(dt)), collapse = " | "), " |"),
    apply(dt, 1L, function(row) paste0("| ", paste(row, collapse = " | "), " |"))), collapse = "\n")
}
fmt <- function(x) ifelse(is.na(x), "Suppressed", sprintf("%.2f", x))
fmt_ci <- function(est, lo, hi) ifelse(is.na(est), "Suppressed", paste0(fmt(est), " [", fmt(lo), ", ", fmt(hi), "]"))
basket_table <- rbindlist(lapply(names(periods), function(id) data.table(
  Basket = id, Period = paste(range(periods[[id]]), collapse = "-"),
  `Common indicators` = length(baskets[[id]]),
  Products = paste(product_labels[baskets[[id]]], collapse = "; "))))
selected <- contrasts[definition == "fda_cdc" & universe %in% c("full", "fixed") &
  metric == "multiple" & denominator == "all_respondents",
  .(Basket = basket_id, Period = paste0(start_year, "-", end_year), Universe = universe,
    `Start (%)` = fmt(start_estimate), `End (%)` = fmt(end_estimate),
    `Change, pp [95% CI]` = fmt_ci(change, ci_low, ci_high))]
conditional <- contrasts[definition == "fda_cdc" & universe %in% c("full", "fixed") &
  metric == "mean_count" & denominator == "universe_current_users",
  .(Basket = basket_id, Period = paste0(start_year, "-", end_year), Universe = universe,
    `Start mean` = fmt(start_estimate), `End mean` = fmt(end_estimate),
    `Change [95% CI]` = fmt_ci(change, ci_low, ci_high))]
latest <- max(years)
endpoint <- trends[nyts_survey_year == latest & definition == "fda_cdc" &
  metric == "multiple" & denominator == "all_respondents",
  .(Basket = basket_id, Universe = universe, `Indicators, fixed/full` = paste0(n_fixed_indicators, "/", n_full_indicators),
    `Multiple use, % or gap in pp [95% CI]` = fmt_ci(estimate, ci_low, ci_high))]
# Illustrative pairs are named before inspecting outcomes; all common pairs are exported.
illustrative <- pair_contrasts[basket_id %in% c("pre_ecigarette", "early_ecigarette", "electronic", "contemporary") &
  denominator == "all_respondents" &
  ((product_a == "cigarette" & product_b %in% c("cigar", "e_cigarette")) |
    (product_a == "e_cigarette" & product_b == "nicotine_pouch")),
  .(Basket = basket_id, Period = paste0(start_year, "-", end_year),
    Pair = paste(product_labels[product_a], product_labels[product_b], sep = " + "),
    `Start (%)` = fmt(start_estimate), `End (%)` = fmt(end_estimate),
    `Change, pp [95% CI]` = fmt_ci(change, ci_low, ci_high))]
era_result <- function(id, universe_i, metric_i, denominator_i) {
  contrasts[basket_id == id & definition == "fda_cdc" & universe == universe_i &
    metric == metric_i & denominator == denominator_i]
}
early_full <- era_result("early_ecigarette", "full", "multiple", "all_respondents")
early_fixed <- era_result("early_ecigarette", "fixed", "multiple", "all_respondents")
recent_full <- era_result("contemporary", "full", "multiple", "all_respondents")
recent_fixed <- era_result("contemporary", "fixed", "multiple", "all_respondents")
recent_breadth <- era_result("contemporary", "fixed", "mean_count", "universe_current_users")
findings <- c(
  if (nrow(early_full) == 1L && nrow(early_fixed) == 1L) sprintf(
    "In %s-%s, full-universe multiple-use prevalence changed from %s%% to %s%%, whereas the four-indicator fixed basket changed from %s%% to %s%% (fixed change %s pp; 95%% CI %s to %s). The apparent full-universe endpoint increase is absent in the fixed-basket point estimates, and both change intervals include zero. This period does not support a clear increase in population multiple use under constant measurement scope.",
    early_fixed$start_year, early_fixed$end_year, fmt(early_full$start_estimate), fmt(early_full$end_estimate),
    fmt(early_fixed$start_estimate), fmt(early_fixed$end_estimate), fmt(early_fixed$change), fmt(early_fixed$ci_low), fmt(early_fixed$ci_high)),
  if (nrow(recent_fixed) == 1L && nrow(recent_breadth) == 1L) sprintf(
    "In %s-%s, multiple use declined from %s%% to %s%% with the full universe and from %s%% to %s%% with the contemporary fixed basket (fixed change %s pp; 95%% CI %s to %s). At the same time, mean FDA/CDC-grouped count among users of that fixed basket rose from %s to %s (change %s; 95%% CI %s to %s). Thus the recent decline in population multiple-use prevalence and the increase in breadth among remaining basket users both persist when the measured indicators are held constant. The latter is a conditional population-composition result, not evidence that individual respondents increased their product use.",
    recent_fixed$start_year, recent_fixed$end_year, fmt(recent_full$start_estimate), fmt(recent_full$end_estimate),
    fmt(recent_fixed$start_estimate), fmt(recent_fixed$end_estimate), fmt(recent_fixed$change), fmt(recent_fixed$ci_low), fmt(recent_fixed$ci_high),
    fmt(recent_breadth$start_estimate), fmt(recent_breadth$end_estimate), fmt(recent_breadth$change), fmt(recent_breadth$ci_low), fmt(recent_breadth$ci_high))
)
writeLines(c(
  "# Fixed-Product / Common-Universe Sensitivity Analysis", "",
  "## Purpose", "",
  "The primary analysis retains every harmonized current-use product available in each wave. This sensitivity asks which changes in product breadth and co-use remain when the opportunity to observe products is held constant. It complements the oral-product grouping sensitivity in `08_product_count_definition_sensitivity.md`: fixing the counting unit alone does not fix measurement scope.", "",
  "## Basket construction", "",
  "Each basket is the intersection of underlying past-30-day product indicators with at least one nonmissing value in every included wave. Availability is determined from the final harmonized file, not from whether any respondent reports use, first/last availability dates, or lifetime ever-use coverage. The audit records every included and excluded indicator and the exact unavailable waves. The baskets refer to harmonized measurement availability, not necessarily all items ever asked in the original questionnaires.", "",
  md_table(basket_table), "",
  "The long-run basket deliberately excludes newer products. It tests continuity in traditional-product breadth and cannot describe the entire modern product system. The early e-cigarette basket excludes pipe tobacco because it is unavailable in 2014 and hookah because its harmonized current-use series begins in 2016. The contemporary basket excludes both dissolvable tobacco (unavailable after 2022) and broad oral nicotine (unavailable before 2023); they are not spliced into a supposedly constant item.", "",
  "Two counting definitions are exported: detailed harmonized product indicators (matching script 080) and FDA/CDC category grouping (matching script 140). For the latter, smokeless tobacco and snus are combined, and dissolvable tobacco and broad oral nicotine are combined, only after restricting the component indicators to the basket. Thus a fixed category cannot acquire a new component in later waves. The grouped fixed basket is a sensitivity estimand, not an official FDA estimate.", "",
  "## Estimation and denominators", "",
  "Full and fixed estimates use identical respondents within each wave and the same NYTS weights, strata and PSUs. Invalid design records and residual missing values in available current-use indicators are excluded from both specifications; the sample audit reports these exclusions. Structural unavailability is never coded as nonuse. These analyses inherit script 060's current-use recodes, including its treatment of missing source frequency responses as no reported current use; this is a measurement-scope sensitivity, not a new item-nonresponse sensitivity.", "",
  "Residual missing current-use flags occur for pipe tobacco in 2015-2018. The matched complete-case sample reproduces script 140's FDA/CDC comparator; detailed-count estimates in those four waves differ from script 080, which counts residual missing flags as zero. Comparisons within this sensitivity always use the same complete-case denominator for both universes. Exclusions are shown below and should be considered when interpreting those years.", "",
  md_table(sample_audit[n_analysis != n_respondents]), "",
  "Outputs include 0/1/2/3+ categories, any use, multiple use (2+), mean product count, and mean number of co-used pairs, K(K-1)/2. The latter counts all pairs endorsed by a respondent and is not a count of statistically significant pairwise estimates. Multiple use and mean count are also estimated among each universe's own current users and among the common full-universe current-user domain. A user of products excluded from the basket can have fixed count zero; such respondents remain in population and common-user denominators but leave the fixed basket's own-user denominator. Conditional own-user changes therefore reflect both breadth and changing user composition.", "",
  "Within-wave full-minus-fixed gaps are estimated from respondent-level differences on common denominators, retaining covariance between specifications. Own-user means and proportions with different denominators are displayed separately, without labeling their difference a paired measurement effect. All primitive pairs within each fixed basket are followed with population co-use and overlap among users of either pair member. A pair's endorsement does not change when unrelated products are removed; the benefit is following a constant set of pairs rather than selecting a changing set of leading pairs.", "",
  "Estimates use survey design standard errors and normal 95% confidence intervals. User-domain estimates subset the constructed wave design. Point estimates are suppressed when the unweighted denominator is below 50 or RSE exceeds 30%; CSVs retain raw estimates, uncertainty, denominators and flags for audit. Endpoint differences assume independent survey waves and use the sum of their variances. A contrast is suppressed if either endpoint is suppressed; RSE is not applied to a signed change near zero. These are descriptive contrasts without adjustment for multiple comparisons.", "",
  "Every endpoint contrast is restricted to a single administration era. There are no contrasts across the 2019 or 2021 breaks, and 2021 is displayed as an isolated wave. The contemporary basket is fixed over 2021 onward, while its endpoint comparison uses 2022 onward. The long-run basket is constant throughout but its changes are reported separately within each administration era. Holding indicator membership constant does not establish invariant wording, product recognition, survey mode, or respondent composition.", "",
  "## Multiple-product prevalence with a fixed basket", "", md_table(selected), "",
  "## Breadth among users of each universe", "", md_table(conditional), "",
  sprintf("## Full-versus-fixed comparison in %s", latest), "", md_table(endpoint), "",
  "A full-minus-fixed gap quantifies sensitivity to included measurement scope in the same observed respondents. It cannot separate questionnaire expansion from uptake of newly measured products or recover their use in years when they were unmeasured.", "",
  "## Co-use of consistently measured pairs", "", md_table(illustrative), "",
  "These illustrative pairs were specified by product identity; the CSV tables contain every pair in each basket, including suppressed estimates. A confidence interval spanning zero indicates uncertainty about the direction of the endpoint change.", "",
  "![Fixed versus full product-universe sensitivity](../figures/nyts_fixed_product_sensitivity.png)", "",
  "## Interpretation", "",
  paste(findings, collapse = "\n\n"), "",
  "Read each fixed-basket contrast alongside its full-universe counterpart. A change that remains in the fixed basket demonstrates a change among consistently measured constructs. A change that is attenuated, absent, or reversed should narrow the corresponding breadth claim. Neither agreement nor a small contemporary gap establishes that heterogeneity increased over the entire 1999-2025 period. The fixed traditional-product basket omits emerging products by design, and pairwise overlap or breadth among remaining users can evolve differently from population multiple-use prevalence.", "",
  "The primary full-universe analysis remains substantively useful for describing the evolving observed product system. Conclusions about increasing product heterogeneity should be separated from conclusions about population prevalence, conditional breadth, and specific co-use relationships, and tied to the eras and baskets supported by these sensitivity results.", "",
  "## Reproduction and outputs", "",
  "Run `Rscript 160-fixed-product-sensitivity.r` from the repository root after building the final cross-section. No primary analysis files or respondent data are overwritten.", "",
  paste0("- `figures/nyts_fixed_product_", names(outputs), ".csv`"),
  "- `figures/nyts_fixed_product_sensitivity.png`", "",
  paste0("Generated from `", input_file, "` by `160-fixed-product-sensitivity.r`.")),
  "doc/09_fixed_product_sensitivity.md")
message("Wrote fixed-product sensitivity tables, figure and manuscript chapter.")
