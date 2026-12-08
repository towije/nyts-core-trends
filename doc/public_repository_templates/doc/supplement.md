# Supplementary results guide

This guide organizes the numerical evidence accompanying Table 1 and Figures 1–3. The linked full CSV tables contain the estimates, uncertainty, denominators, and reliability flags needed to inspect results beyond the selected manuscript displays. They are organized by analytical purpose rather than by provisional journal table numbers.

| Block | Principal files in `figures/` | Code |
| --- | --- | --- |
| External validation | [2025 benchmark](../figures/nyts_2025_fda_benchmark.csv) | `095` |
| Product-specific measures | [All waves and products](../figures/nyts_parallel_product_metrics_trends.csv) | `130` |
| Mutually exclusive use patterns | [Decomposition](../figures/nyts_user_type_decomposition_trends.csv) | `120` |
| Pairwise co-use | [Products](../figures/nyts_pairwise_co_use_trends.csv), [families](../figures/nyts_product_family_co_use_trends.csv) | `080`, `130` |
| Scientific taxonomy | [Product definitions](../figures/nyts_scientific_product_taxonomy.csv), [indicators](../figures/nyts_scientific_taxonomy_indicator_trends.csv) | `060`, `150` |
| Counting definition | [Trends](../figures/nyts_product_count_definition_sensitivity_trends.csv), [reclassification](../figures/nyts_product_count_definition_reclassification_trends.csv) | `140` |
| Fixed measurement scope | [Baskets](../figures/nyts_fixed_product_baskets.csv), [matched samples](../figures/nyts_fixed_product_sample_audit.csv), [estimates](../figures/nyts_fixed_product_trends.csv), [endpoint changes](../figures/nyts_fixed_product_endpoint_changes.csv) | `160` |
| Common frequency scale | [Mapping](../figures/nyts_common_scale_frequency_mapping.csv), [invariance audit](../figures/nyts_common_scale_frequency_audit.csv), [estimates](../figures/nyts_common_scale_frequency_trends.csv), [changes](../figures/nyts_common_scale_frequency_endpoint_changes.csv) | `170` |
| School level and sex | [Estimates](../figures/nyts_subgroup_trends.csv), [demographic audit](../figures/nyts_subgroup_demographic_audit.csv), [source-value mapping](../figures/nyts_subgroup_recovered_value_mapping.csv), [endpoint checks](../figures/nyts_subgroup_endpoint_checks.csv) | `180` |

## Measurement and uncertainty

Current, 20+ day, and daily use mean use on at least 1, at least 20, and all 30 of the preceding 30 days. Population estimates and estimates conditional on current use have different denominators. Reportable means and prevalences require a denominator of at least 50 and relative standard error no greater than 30%, with estimable uncertainty. Median suppression uses the denominator criterion only.

The FDA/CDC-style count groups traditional smokeless tobacco with snus, and dissolvable tobacco with broad other oral nicotine when measured. The alternative family count collapses oral products. Fixed baskets intersect the underlying measured indicators before category grouping, so an unchanged category name does not conceal a change in measurement scope. Full and fixed comparisons use matched records within each wave; their own-user denominators can differ. Source tables also retain comparisons using the common full-universe user denominator.

The common-frequency analysis maps exact day responses to historical frequency bands and then uses midpoints. Bidis use the broader historical 3–9-day band. These checks preserve the primary missing-response convention and verify current, 20+ day, and daily classifications. Use-days remain product-specific frequency measures, not measures of nicotine dose or health burden.

Endpoint changes compare independent cross-sections within administration periods. Subgroup changes are descriptive; comparing separate confidence intervals is not a formal test of differences between subgroups. The 2021 wave remains separate from neighboring years. The 2025 benchmark is an external check, not a claim that every rounded point estimate is identical to the official publication.

## Subgroup figures

![School-level robustness](../figures/nyts_subgroup_school_level.png)

![Sex-stratified robustness](../figures/nyts_subgroup_sex.png)

Grade 6–8 and grade 9–12 define school level. Missing classifications are excluded separately for each dimension. Source recovery uses annual files and labels, as described in [data access](../data/README.md).
