# Limited product-system robustness by school level and, separately, sex.
# Run from the repository root: Rscript 180-subgroup-robustness.r
library(data.table)
library(ggplot2)
source("survey-design-utils.r")
source("fixed-product-utils.r")
source("subgroup-robustness-utils.r")

files <- list.files("data/final", "^nyts_[0-9]{4}_[0-9]{4}_crosssection\\.rds$", full.names = TRUE)
if (!length(files)) stop("No final cross-section found.")
input_file <- files[which.max(as.integer(sub(".*_([0-9]{4})_crosssection\\.rds$", "\\1", files)))]
nyts <- as.data.table(readRDS(input_file))
years <- sort(unique(nyts$nyts_survey_year))
latest <- max(years)
value_labels <- fread("metadata/nyts_value_labels.csv")
variable_metadata <- fread("metadata/nyts_variable_metadata.csv")
harmonized_log <- fread("metadata/nyts_harmonized_yearly_log.csv")
dir.create("figures", showWarnings = FALSE)
dir.create("doc", showWarnings = FALSE)

product_cols <- grep("^synthetic__.*_current_use__past_30_day$", names(nyts), value = TRUE)
product_cols <- product_cols[!grepl("^synthetic__(any_|fda_cdc_)", product_cols)]
products <- sub("_current_use__past_30_day$", "", sub("^synthetic__", "", product_cols))
availability <- rbindlist(lapply(years, function(y) data.table(nyts_survey_year = y, product_id = products,
  available = vapply(product_cols, function(col) any(!is.na(nyts[[col]][nyts$nyts_survey_year == y])), logical(1L)))))
contemporary_years <- years[years >= 2021L]
fixed_products <- fixed_product_intersection(availability, contemporary_years)
if (length(fixed_products) < 2L) stop("Contemporary common basket is too small.")

# Choose the scope before inspecting subgroup outcomes: cigarette/e-cigarette/
# pouch trajectories; all products at the endpoint to check the leading product;
# full/cautious breadth; contemporary fixed breadth; two specified co-use pairs.
core_products <- c("cigarette", "e_cigarette", "nicotine_pouch")
domain_spec <- data.table(dimension = c("overall", "school_level", "school_level", "sex", "sex"),
  subgroup = c("all", "middle_school", "high_school", "female", "male"))
rows <- list(); audit_rows <- list(); map_rows <- list()
for (year in years) {
  message("Estimating subgroup robustness: ", year)
  dt <- nyts[nyts_survey_year == year]
  demo <- recover_wave_subgroups(dt, value_labels, variable_metadata, harmonized_log)
  if (nrow(demo$mappings)) map_rows[[length(map_rows) + 1L]] <- demo$mappings
  weight <- suppressWarnings(as.numeric(dt$design__weight))
  valid_design <- is.finite(weight) & weight > 0 & !is.na(dt$design__psu) & !is.na(dt$design__stratum)
  if (!any(valid_design)) stop("No valid survey design records in ", year)
  design <- survey::svydesign(ids = ~design__psu, strata = ~design__stratum, weights = ~analysis_weight,
    nest = TRUE, data = dt[valid_design, .(design__psu, design__stratum, analysis_weight = weight[valid_design])])
  for (dimension_i in names(demo$groups)) {
    labels <- demo$groups[[dimension_i]]
    for (g in c(domain_spec[dimension == dimension_i, subgroup], "unclassified")) {
      members <- if (g == "unclassified") is.na(labels) else !is.na(labels) & labels == g
      audit_rows[[length(audit_rows) + 1L]] <- data.table(nyts_survey_year = year, dimension = dimension_i,
        subgroup = g, n_respondents = nrow(dt), n_subgroup = sum(members), n_valid_design = sum(members & valid_design),
        weighted_share_pct = 100 * sum(weight[members & valid_design]) / sum(weight[valid_design]),
        classification_source = demo$sources[[dimension_i]])
    }
  }
  indicators <- list()
  add_indicator <- function(metric, x, denominator = "all_subgroup_respondents", users = rep(TRUE, nrow(dt)), unit = "percent") {
    indicators[[metric]] <<- list(x = as.numeric(x), users = users, denominator = denominator, unit = unit)
  }
  for (p in if (year == latest) products else core_products) {
    flag <- as.numeric(dt[[paste0("synthetic__", p, "_current_use__past_30_day")]] == "yes")
    days <- as.numeric(dt[[paste0("synthetic__", p, "_use_frequency_days__past_30_day")]])
    add_indicator(paste0(p, "_current"), flag)
    add_indicator(paste0(p, "_daily"), days == 30)
    add_indicator(paste0(p, "_mean_days_all"), days, unit = "use_days")
    add_indicator(paste0(p, "_mean_days_users"), days, "current_product_users", days > 0, "use_days")
  }
  full_count <- as.numeric(dt$synthetic__fda_cdc_product_count__past_30_day)
  cautious_count <- as.numeric(dt$academic__mutually_cautious_product_count__past_30_day)
  add_indicator("full_multiple", full_count >= 2)
  add_indicator("full_mean_count_users", full_count, "full_universe_current_users", full_count > 0, "product_categories")
  add_indicator("cautious_multiple", cautious_count >= 2)
  if (year %in% contemporary_years) {
    fixed_count <- fixed_product_count(fixed_product_matrix(dt, fixed_products), "fda_cdc")
    fixed_count[is.na(full_count)] <- NA_real_
    stopifnot(all(fixed_count <= full_count, na.rm = TRUE))
    add_indicator("fixed_multiple", fixed_count >= 2)
    add_indicator("fixed_mean_count_users", fixed_count, "fixed_basket_current_users", fixed_count > 0, "product_categories")
  }
  for (pair in list(c("cigarette", "e_cigarette"), c("e_cigarette", "nicotine_pouch"))) {
    a <- dt[[paste0("synthetic__", pair[1L], "_current_use__past_30_day")]]
    b <- dt[[paste0("synthetic__", pair[2L], "_current_use__past_30_day")]]
    both <- if (all(is.na(a)) || all(is.na(b))) rep(NA_real_, nrow(dt)) else as.numeric(a == "yes" & b == "yes")
    add_indicator(paste0(paste(pair, collapse = "_"), "_co_use"), both)
  }
  for (j in seq_len(nrow(domain_spec))) {
    dimension <- domain_spec$dimension[j]; subgroup <- domain_spec$subgroup[j]
    members <- if (dimension == "overall") rep(TRUE, nrow(dt)) else demo$groups[[dimension]] == subgroup
    members[is.na(members)] <- FALSE
    for (metric in names(indicators)) {
      ind <- indicators[[metric]]
      domain <- members & ind$users
      result <- fixed_survey_result(design, ind$x[valid_design], domain[valid_design], binary = ind$unit == "percent")
      if (ind$unit == "percent") {
        result[c("estimate", "estimate_raw", "se", "ci_low", "ci_high")] <-
          lapply(result[c("estimate", "estimate_raw", "se", "ci_low", "ci_high")], function(x) 100 * x)
      }
      rows[[length(rows) + 1L]] <- as.data.table(c(list(nyts_survey_year = year, dimension = dimension,
        subgroup = subgroup, metric = metric, denominator = ind$denominator, unit = ind$unit), result))
    }
  }
}
trends <- rbindlist(rows)
audit <- rbindlist(audit_rows)
mapping <- rbindlist(map_rows)
trends[, methodological_era := nyts_methodological_era(nyts_survey_year)]
assert_no_unweighted_estimation(trends)

checks <- data.table(
  check_id = c("cigarette_decline", "ecigarette_expansion", "recent_ecigarette_use_days", "recent_multiple", "recent_fixed_multiple", "recent_fixed_user_breadth"),
  metric = c("cigarette_daily", "e_cigarette_mean_days_all", "e_cigarette_mean_days_all", "full_multiple", "fixed_multiple", "fixed_mean_count_users"),
  start_year = c(1999L, 2014L, 2022L, 2022L, 2022L, 2022L),
  end_year = c(2018L, 2018L, latest, latest, latest, latest))
stopifnot(all(nyts_methodological_era(checks$start_year) == nyts_methodological_era(checks$end_year)))
contrasts <- rbindlist(lapply(seq_len(nrow(checks)), function(i) {
  check <- checks[i]
  x <- trends[metric == check$metric & nyts_survey_year %in% c(check$start_year, check$end_year)]
  x[, {
    a <- .SD[nyts_survey_year == check$start_year]; b <- .SD[nyts_survey_year == check$end_year]
    if (nrow(a) != 1L || nrow(b) != 1L) stop("Missing robustness endpoint.")
    ok <- !a$suppressed & !b$suppressed
    delta <- b$estimate_raw - a$estimate_raw
    se <- sqrt(a$se^2 + b$se^2)
    .(check_id = check$check_id, metric = check$metric, start_year = check$start_year, end_year = check$end_year,
      unit = a$unit, start_estimate = a$estimate, end_estimate = b$estimate, change_raw = delta,
      change = if (ok) delta else NA_real_, se = se,
      ci_low = if (ok) delta - qnorm(.975) * se else NA_real_, ci_high = if (ok) delta + qnorm(.975) * se else NA_real_,
      suppressed = !ok, estimation_method = "survey_design_independent_wave_contrast")
  }, by = .(dimension, subgroup)]
}))
reference <- contrasts[dimension == "overall", .(check_id, overall_change = change)]
contrasts <- merge(contrasts, reference, by = "check_id", sort = FALSE)
contrasts[, interpretation := fifelse(suppressed | is.na(overall_change), "Insufficient precision",
  fifelse(sign(change) == sign(overall_change), "Same direction", "Different direction"))]
contrasts[!suppressed & ci_low <= 0 & ci_high >= 0, interpretation := paste0(interpretation, "; CI includes zero")]

latest_means <- trends[nyts_survey_year == latest & grepl("_mean_days_all$", metric)]
leaders <- latest_means[, {
  valid <- .SD[!suppressed][order(-estimate)]
  .(leading_reportable_product = if (nrow(valid)) sub("_mean_days_all$", "", valid$metric[1L]) else NA_character_,
    leading_mean_days = if (nrow(valid)) valid$estimate[1L] else NA_real_,
    n_available_products = sum(n_unweighted_denominator > 0), n_reportable_products = nrow(valid))
}, by = .(dimension, subgroup)]

outputs <- list(trends = trends, endpoint_checks = contrasts, demographic_audit = audit,
  recovered_value_mapping = mapping, latest_leading_product = leaders,
  fixed_basket = data.table(product_id = fixed_products, start_year = min(contemporary_years), end_year = max(contemporary_years)))
for (name in names(outputs)) fwrite(outputs[[name]], paste0("figures/nyts_subgroup_", name, ".csv"))

labels <- c(all = "All respondents", middle_school = "Middle school", high_school = "High school", female = "Female", male = "Male")
panel_labels <- c(cigarette_daily = "Daily cigarette use (%)", e_cigarette_mean_days_all = "E-cigarette use-days per respondent",
  full_multiple = "Multiple-product use (%)", fixed_mean_count_users = "Fixed-basket mean count among users")
for (dim_i in c("school_level", "sex")) {
  plot_dt <- copy(trends[dimension == dim_i & metric %in% names(panel_labels) & n_unweighted_denominator > 0])
  plot_dt[, panel := factor(panel_labels[metric], levels = unname(panel_labels))]
  plot_dt[, group_label := labels[subgroup]]
  breaks_dt <- plot_dt[, {
    first_year <- min(nyts_survey_year); last_year <- max(nyts_survey_year)
    nyts_methodological_breaks()[nyts_survey_year >= first_year & nyts_survey_year <= last_year]
  }, by = panel]
  p <- ggplot(plot_dt, aes(nyts_survey_year, estimate, color = group_label,
    group = interaction(subgroup, methodological_era))) +
    geom_line(linewidth = .7, na.rm = TRUE) + geom_point(size = 1.4, na.rm = TRUE) +
    facet_wrap(~panel, scales = "free", ncol = 2) +
    geom_vline(data = breaks_dt, aes(xintercept = nyts_survey_year), inherit.aes = FALSE,
      linetype = "dotted", color = "#585858", linewidth = .4) +
    scale_x_continuous(breaks = function(limits) { x <- pretty(limits); unique(round(x[abs(x - round(x)) < 1e-7])) }) +
    scale_color_manual(values = c("#2C6E7F", "#A34B28")) +
    labs(x = "Survey year", y = NULL, color = NULL,
      title = if (dim_i == "school_level") "Product-system robustness by school level" else "Supplementary product-system robustness by sex",
      caption = "Separate subgroup survey domains; lines stop at administration-era boundaries. 2021 is isolated.\nFull-universe breadth varies with measured products; the contemporary fixed basket holds indicators constant. 95% CIs are in the tables.") +
    theme_minimal(base_size = 11) + theme(legend.position = "top", panel.grid.minor = element_blank())
  ggsave(paste0("figures/nyts_subgroup_", dim_i, ".png"), p, width = 11, height = 8, dpi = 170)
}

fmt <- function(x) ifelse(is.na(x), "Suppressed", sprintf("%.2f", x))
fmt_change <- function(x) ifelse(is.na(x), "Suppressed", sprintf("%.3f", x))
md_table <- function(dt) {
  paste(c(paste0("| ", paste(names(dt), collapse = " | "), " |"),
    paste0("| ", paste(rep("---", ncol(dt)), collapse = " | "), " |"),
    apply(as.data.frame(dt), 1L, function(row) paste0("| ", paste(row, collapse = " | "), " |"))), collapse = "\n")
}
check_labels <- c(cigarette_decline = "Daily cigarette use (%)", ecigarette_expansion = "E-cigarette mean use-days",
  recent_ecigarette_use_days = "Recent e-cigarette mean use-days", recent_multiple = "Full-universe multiple use (%)",
  recent_fixed_multiple = "Fixed-basket multiple use (%)", recent_fixed_user_breadth = "Fixed-basket mean count among users")
check_table <- function(dimension_i) contrasts[dimension == dimension_i,
  .(Check = check_labels[check_id], Period = paste0(start_year, "-", end_year), Group = labels[subgroup],
    Start = fmt(start_estimate), End = fmt(end_estimate), `Change [95% CI]` = ifelse(suppressed, "Suppressed",
      paste0(fmt_change(change), " [", fmt_change(ci_low), ", ", fmt_change(ci_high), "]")), `Compared with overall direction` = interpretation)]
latest_metrics <- c("e_cigarette_current", "nicotine_pouch_current", "full_multiple", "cautious_multiple",
  "cigarette_e_cigarette_co_use", "e_cigarette_nicotine_pouch_co_use")
indicator_labels <- c(e_cigarette_current = "Current e-cigarette use", nicotine_pouch_current = "Current nicotine-pouch use",
  full_multiple = "Multiple-product use", cautious_multiple = "Multiple-family use (cautious)",
  cigarette_e_cigarette_co_use = "Cigarette / e-cigarette co-use", e_cigarette_nicotine_pouch_co_use = "E-cigarette / nicotine-pouch co-use")
latest_table <- trends[nyts_survey_year == latest & metric %in% latest_metrics,
  .(Group = labels[subgroup], Indicator = indicator_labels[metric], `Estimate, % [95% CI]` = ifelse(suppressed, "Suppressed",
    paste0(fmt(estimate), " [", fmt(ci_low), ", ", fmt(ci_high), "]")))]
leader_table <- leaders[, .(Group = labels[subgroup], `Leading reportable product by mean use-days` = gsub("_", "-", leading_reportable_product),
  `Mean use-days per respondent` = fmt(leading_mean_days), `Reportable / available products` = paste0(n_reportable_products, " / ", n_available_products))]
missing_table <- audit[subgroup == "unclassified", .(Year = nyts_survey_year, Dimension = dimension,
  `Unclassified n` = n_subgroup, `Weighted share (%)` = fmt(weighted_share_pct))]
school_recent <- contrasts[check_id == "recent_fixed_multiple" & dimension == "school_level"]
ms <- school_recent[subgroup == "middle_school"]; hs <- school_recent[subgroup == "high_school"]
sex_checks <- contrasts[dimension == "sex" & !suppressed]
interpretation_lines <- c(
  "The school-level analysis supports the historical decline in daily cigarette use and the 2014-2018 increase in e-cigarette use-days in both middle and high school. E-cigarettes are the leading reportable product by mean use-days in 2025 in both school groups and both sex groups. Nicotine-pouch use and each of the two specified co-use pairs remain measurable in all four groups. These findings support the broad change in the observed product system across subgroups.",
  sprintf("The recent decline should be qualified by school level. In %s-%s, fixed-basket multiple use changed from %s%% to %s%% among high-school students (change %s pp; 95%% CI %s to %s), versus %s%% to %s%% among middle-school students (change %s pp; 95%% CI %s to %s). The overall decline is therefore visible in high school, while the middle-school estimate provides no clear evidence of decline. Recent e-cigarette use-days show the same distinction: a decline in high school and an imprecise, approximately flat middle-school change. Separate within-group intervals do not establish that the between-group changes differ statistically.",
    hs$start_year, hs$end_year, fmt(hs$start_estimate), fmt(hs$end_estimate), fmt(hs$change), fmt(hs$ci_low), fmt(hs$ci_high),
    fmt(ms$start_estimate), fmt(ms$end_estimate), fmt(ms$change), fmt(ms$ci_low), fmt(ms$ci_high)),
  "Mean count among contemporary fixed-basket users increases in the point estimates for both school groups, but both subgroup change intervals include zero. This is compatible with the overall conditional-breadth result without independently establishing an increase within either school group. It also describes changing populations of users, not individual escalation.",
  sprintf("In the supplementary sex analysis, %s of %s reportable endpoint checks have the same point-estimate direction as the overall analysis. Precision differs: the recent multiple-use decline is clearer among female respondents, while the male intervals include zero; conditional fixed-basket breadth increases are imprecise in both groups. The sex check therefore supports qualitative direction agreement without establishing equivalence or motivating a broader disparities analysis.",
    sum(sign(sex_checks$change) == sign(sex_checks$overall_change)), nrow(sex_checks))
)
writeLines(c(
  "# Limited Subgroup Robustness: School Level and Supplementary Sex Stratification", "",
  "## Scope", "",
  "This supplement asks whether the principal product-system findings are visible separately among middle-school and high-school students. Sex is a second, separate stratification. It is a descriptive robustness check, not an analysis of disparities: there are no school-by-sex intersections, between-group hypothesis tests, adjusted disparity models, or causal explanations for subgroup differences.", "",
  "The scope covers cigarette, e-cigarette and nicotine-pouch current use, daily use, mean use-days per respondent and mean days among product users; full-universe and cautious-family multiple use; contemporary fixed-basket breadth; and two named co-use pairs (cigarettes/e-cigarettes and e-cigarettes/nicotine pouches). All products are checked at the latest endpoint to identify the leading reportable product by mean use-days. Other product-specific longitudinal series and pair searches are outside this supplement.", "",
  "## Classification and estimation", "",
  "School level is defined consistently by reported grade: grades 6-8 are middle school and grades 9-12 are high school. Ungraded/other and missing grade responses are excluded only from the school-level domains. The sampling-frame HS/MS field is not substituted for grade because it measures a different classification. Male/female responses to the harmonized questionnaire sex item define the supplementary domains; missing sex responses are excluded only from that stratification. These categories do not measure gender identity. Overall reference estimates include respondents with unclassified demographics.", "",
  "The final file lacks harmonized grade and sex before 2015 and retains numeric codes in 2019. These fields are recovered only for this analysis from the original annual RDS files and year-specific source value labels. The recovery checks wave and row counts, unique row IDs, source filenames and case IDs, and the student ID when available. Script 050 defines the row ID as the original annual row position. In 2019, labelled direct Q2/Q3 responses are used. Historical sex codes change direction (code 1 is female through 2012 and male in 2013 onward), so codes are decoded using each wave's labels, not a universal numeric rule. The recovered mapping and classification/missingness audits are exported; the final analytical RDS is not modified.", "",
  "Each wave's complete survey design is constructed before subgroup selection, using weights, strata and PSUs. Subgroups and current-user samples are estimated as domains of that wave design. Outputs contain raw and reportable point estimates, standard errors, normal 95% confidence intervals, denominators, RSE and suppression flags. Point estimates are suppressed for an unweighted denominator below 50 or RSE above 30%. Product availability and source missingness follow the primary harmonized measures; availability is assessed over the whole wave, not separately by subgroup. Full counts retain the primary count's valid-record denominator; the contemporary basket uses the same ten underlying indicators as script 160, grouped into nine FDA/CDC categories, and the same respondent base within wave.", "",
  "Six endpoint checks compare directions with the overall sample. Endpoint variances are added under the independent-wave assumption; a change is suppressed if either endpoint is suppressed. Signed change RSE is not used as a suppression rule. Every contrast stays within an administration era: there are no changes across 2019 or 2021, and 2021 is plotted separately. Same-direction point estimates support qualitative consistency; a confidence interval including zero means the subgroup change remains imprecise. This is not evidence of statistical equivalence between groups, and the descriptive intervals have no multiple-comparison adjustment.", "",
  "## Main interpretation", "", paste(interpretation_lines, collapse = "\n\n"), "",
  "## Overall reference checks", "", md_table(check_table("overall")), "",
  "## School-level endpoint checks", "", md_table(check_table("school_level")), "",
  "![School-level robustness](../figures/nyts_subgroup_school_level.png)", "",
  "## Supplementary sex endpoint checks", "", md_table(check_table("sex")), "",
  "![Supplementary sex robustness](../figures/nyts_subgroup_sex.png)", "",
  sprintf("## Product-system profile in %s", latest), "", md_table(leader_table), "",
  "The leading product is ranked by reportable point estimates; this is not a formal test of all pairwise product differences. Suppressed products cannot be definitively ranked. Mean use-days measure product-use frequency, not nicotine dose, toxicant exposure, dependence or health burden.", "",
  md_table(latest_table), "",
  "## Unclassified demographics", "", md_table(missing_table), "",
  "Missingness exclusions are specific to each stratification; neither subgroup analysis silently becomes a joint grade-and-sex complete-case sample. Trends can still reflect changing composition within subgroups. The fixed-basket and common-scale sensitivities remain separate checks on measurement scope and response granularity.", "",
  "## Reproduction", "",
  "Run `Rscript 180-subgroup-robustness.r`, then `Rscript test-subgroup-robustness.r`. Inputs include the final cross-section, annual raw RDS files for demographic recovery, and the extraction value-label and variable metadata plus the harmonized yearly log. Only subgroup outputs are written.", "",
  paste0("- `figures/nyts_subgroup_", names(outputs), ".csv`"),
  "- `figures/nyts_subgroup_school_level.png`", "- `figures/nyts_subgroup_sex.png`", "",
  paste0("Generated from `", input_file, "`.")), "doc/11_subgroup_robustness.md")
message("Wrote limited subgroup robustness tables, figures and chapter.")
