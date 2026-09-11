# Fixed-Product / Common-Universe Sensitivity Analysis

## Purpose

The primary analysis retains every harmonized current-use product available in each wave. This sensitivity asks which changes in product breadth and co-use remain when the opportunity to observe products is held constant. It complements the oral-product grouping sensitivity in `08_product_count_definition_sensitivity.md`: fixing the counting unit alone does not fix measurement scope.

## Basket construction

Each basket is the intersection of underlying past-30-day product indicators with at least one nonmissing value in every included wave. Availability is determined from the final harmonized file, not from whether any respondent reports use, first/last availability dates, or lifetime ever-use coverage. The audit records every included and excluded indicator and the exact unavailable waves. The baskets refer to harmonized measurement availability, not necessarily all items ever asked in the original questionnaires.

| Basket | Period | Common indicators | Products |
| --- | --- | --- | --- |
| long_run | 1999-2025 | 3 | Cigarettes; Cigars; Smokeless tobacco |
| pre_ecigarette | 1999-2013 | 4 | Cigarettes; Cigars; Smokeless tobacco; Pipe tobacco |
| early_ecigarette | 2014-2018 | 4 | Cigarettes; Cigars; E-cigarettes; Smokeless tobacco |
| electronic | 2019-2020 | 6 | Cigarettes; Cigars; E-cigarettes; Smokeless tobacco; Heated tobacco; Hookah |
| contemporary | 2021-2025 | 10 | Cigarettes; Cigars; E-cigarettes; Smokeless tobacco; Snus; Nicotine pouches; Heated tobacco; Hookah; Pipe tobacco; Bidis |

The long-run basket deliberately excludes newer products. It tests continuity in traditional-product breadth and cannot describe the entire modern product system. The early e-cigarette basket excludes pipe tobacco because it is unavailable in 2014 and hookah because its harmonized current-use series begins in 2016. The contemporary basket excludes both dissolvable tobacco (unavailable after 2022) and broad oral nicotine (unavailable before 2023); they are not spliced into a supposedly constant item.

Two counting definitions are exported: detailed harmonized product indicators (matching script 080) and FDA/CDC category grouping (matching script 140). For the latter, smokeless tobacco and snus are combined, and dissolvable tobacco and broad oral nicotine are combined, only after restricting the component indicators to the basket. Thus a fixed category cannot acquire a new component in later waves. The grouped fixed basket is a sensitivity estimand, not an official FDA estimate.

## Estimation and denominators

Full and fixed estimates use identical respondents within each wave and the same NYTS weights, strata and PSUs. Invalid design records and residual missing values in available current-use indicators are excluded from both specifications; the sample audit reports these exclusions. Structural unavailability is never coded as nonuse. These analyses inherit script 060's current-use recodes, including its treatment of missing source frequency responses as no reported current use; this is a measurement-scope sensitivity, not a new item-nonresponse sensitivity.

Residual missing current-use flags occur for pipe tobacco in 2015-2018. The matched complete-case sample reproduces script 140's FDA/CDC comparator; detailed-count estimates in those four waves differ from script 080, which counts residual missing flags as zero. Comparisons within this sensitivity always use the same complete-case denominator for both universes. Exclusions are shown below and should be considered when interpreting those years.

| nyts_survey_year | n_respondents | n_invalid_design | n_missing_available_product | n_analysis |
| --- | --- | --- | --- | --- |
| 2015 | 17711 | 0 | 767 | 16944 |
| 2016 | 20675 | 0 | 823 | 19852 |
| 2017 | 17872 | 0 | 544 | 17328 |
| 2018 | 20189 | 0 | 730 | 19459 |

Outputs include 0/1/2/3+ categories, any use, multiple use (2+), mean product count, and mean number of co-used pairs, K(K-1)/2. The latter counts all pairs endorsed by a respondent and is not a count of statistically significant pairwise estimates. Multiple use and mean count are also estimated among each universe's own current users and among the common full-universe current-user domain. A user of products excluded from the basket can have fixed count zero; such respondents remain in population and common-user denominators but leave the fixed basket's own-user denominator. Conditional own-user changes therefore reflect both breadth and changing user composition.

Within-wave full-minus-fixed gaps are estimated from respondent-level differences on common denominators, retaining covariance between specifications. Own-user means and proportions with different denominators are displayed separately, without labeling their difference a paired measurement effect. All primitive pairs within each fixed basket are followed with population co-use and overlap among users of either pair member. A pair's endorsement does not change when unrelated products are removed; the benefit is following a constant set of pairs rather than selecting a changing set of leading pairs.

Estimates use survey design standard errors and normal 95% confidence intervals. User-domain estimates subset the constructed wave design. Point estimates are suppressed when the unweighted denominator is below 50 or RSE exceeds 30%; CSVs retain raw estimates, uncertainty, denominators and flags for audit. Endpoint differences assume independent survey waves and use the sum of their variances. A contrast is suppressed if either endpoint is suppressed; RSE is not applied to a signed change near zero. These are descriptive contrasts without adjustment for multiple comparisons.

Every endpoint contrast is restricted to a single administration era. There are no contrasts across the 2019 or 2021 breaks, and 2021 is displayed as an isolated wave. The contemporary basket is fixed over 2021 onward, while its endpoint comparison uses 2022 onward. The long-run basket is constant throughout but its changes are reported separately within each administration era. Holding indicator membership constant does not establish invariant wording, product recognition, survey mode, or respondent composition.

## Multiple-product prevalence with a fixed basket

| Basket | Period | Universe | Start (%) | End (%) | Change, pp [95% CI] |
| --- | --- | --- | --- | --- | --- |
| long_run | 1999-2018 | full | 11.09 | 6.78 | -4.31 [-5.86, -2.76] |
| long_run | 1999-2018 | fixed | 9.28 | 2.93 | -6.36 [-7.74, -4.97] |
| pre_ecigarette | 1999-2013 | full | 11.09 | 6.22 | -4.87 [-6.44, -3.30] |
| pre_ecigarette | 1999-2013 | fixed | 10.00 | 6.22 | -3.77 [-5.33, -2.22] |
| early_ecigarette | 2014-2018 | full | 6.09 | 6.78 | 0.69 [-0.40, 1.78] |
| early_ecigarette | 2014-2018 | fixed | 6.09 | 6.06 | -0.03 [-1.10, 1.03] |
| long_run | 2019-2020 | full | 8.01 | 5.71 | -2.30 [-3.71, -0.88] |
| long_run | 2019-2020 | fixed | 2.82 | 1.94 | -0.89 [-1.69, -0.08] |
| electronic | 2019-2020 | full | 8.01 | 5.71 | -2.30 [-3.71, -0.88] |
| electronic | 2019-2020 | fixed | 8.01 | 5.71 | -2.30 [-3.71, -0.88] |
| long_run | 2022-2025 | full | 3.53 | 2.68 | -0.85 [-1.68, -0.02] |
| long_run | 2022-2025 | fixed | 0.82 | 0.60 | -0.22 [-0.46, 0.02] |
| contemporary | 2022-2025 | full | 3.53 | 2.68 | -0.85 [-1.68, -0.02] |
| contemporary | 2022-2025 | fixed | 3.48 | 2.57 | -0.90 [-1.72, -0.08] |

## Breadth among users of each universe

| Basket | Period | Universe | Start mean | End mean | Change [95% CI] |
| --- | --- | --- | --- | --- | --- |
| long_run | 1999-2018 | full | 1.69 | 1.65 | -0.04 [-0.12, 0.04] |
| long_run | 1999-2018 | fixed | 1.46 | 1.42 | -0.04 [-0.11, 0.02] |
| pre_ecigarette | 1999-2013 | full | 1.69 | 1.64 | -0.05 [-0.11, 0.02] |
| pre_ecigarette | 1999-2013 | fixed | 1.56 | 1.64 | 0.09 [0.03, 0.15] |
| early_ecigarette | 2014-2018 | full | 1.63 | 1.65 | 0.03 [-0.06, 0.11] |
| early_ecigarette | 2014-2018 | fixed | 1.63 | 1.53 | -0.10 [-0.17, -0.02] |
| long_run | 2019-2020 | full | 1.59 | 1.57 | -0.02 [-0.13, 0.08] |
| long_run | 2019-2020 | fixed | 1.42 | 1.35 | -0.07 [-0.15, 0.01] |
| electronic | 2019-2020 | full | 1.59 | 1.57 | -0.02 [-0.13, 0.08] |
| electronic | 2019-2020 | fixed | 1.59 | 1.57 | -0.02 [-0.13, 0.08] |
| long_run | 2022-2025 | full | 1.62 | 1.79 | 0.17 [0.04, 0.30] |
| long_run | 2022-2025 | fixed | 1.33 | 1.35 | 0.03 [-0.05, 0.11] |
| contemporary | 2022-2025 | full | 1.62 | 1.79 | 0.17 [0.04, 0.30] |
| contemporary | 2022-2025 | fixed | 1.60 | 1.73 | 0.13 [0.01, 0.26] |

## Full-versus-fixed comparison in 2025

| Basket | Universe | Indicators, fixed/full | Multiple use, % or gap in pp [95% CI] |
| --- | --- | --- | --- |
| long_run | full | 3/11 | 2.68 [2.28, 3.07] |
| long_run | fixed | 3/11 | 0.60 [0.47, 0.73] |
| long_run | full_minus_fixed | 3/11 | 2.08 [1.72, 2.43] |
| contemporary | full | 10/11 | 2.68 [2.28, 3.07] |
| contemporary | fixed | 10/11 | 2.57 [2.20, 2.95] |
| contemporary | full_minus_fixed | 10/11 | 0.10 [0.06, 0.15] |

A full-minus-fixed gap quantifies sensitivity to included measurement scope in the same observed respondents. It cannot separate questionnaire expansion from uptake of newly measured products or recover their use in years when they were unmeasured.

## Co-use of consistently measured pairs

| Basket | Period | Pair | Start (%) | End (%) | Change, pp [95% CI] |
| --- | --- | --- | --- | --- | --- |
| pre_ecigarette | 1999-2013 | Cigarettes + Cigars | 7.39 | 4.03 | -3.36 [-4.40, -2.33] |
| early_ecigarette | 2014-2018 | Cigarettes + Cigars | 2.67 | 2.22 | -0.44 [-1.00, 0.11] |
| early_ecigarette | 2014-2018 | Cigarettes + E-cigarettes | 3.31 | 3.46 | 0.15 [-0.59, 0.90] |
| electronic | 2019-2020 | Cigarettes + Cigars | 2.06 | 1.33 | -0.73 [-1.38, -0.08] |
| electronic | 2019-2020 | Cigarettes + E-cigarettes | 3.56 | 2.52 | -1.03 [-2.04, -0.03] |
| contemporary | 2022-2025 | Cigarettes + Cigars | 0.55 | 0.42 | -0.12 [-0.32, 0.07] |
| contemporary | 2022-2025 | Cigarettes + E-cigarettes | 1.13 | 1.00 | -0.13 [-0.48, 0.22] |
| contemporary | 2022-2025 | E-cigarettes + Nicotine pouches | 0.65 | 0.84 | 0.20 [-0.15, 0.54] |

These illustrative pairs were specified by product identity; the CSV tables contain every pair in each basket, including suppressed estimates. A confidence interval spanning zero indicates uncertainty about the direction of the endpoint change.

![Fixed versus full product-universe sensitivity](../figures/nyts_fixed_product_sensitivity.png)

## Interpretation

In 2014-2018, full-universe multiple-use prevalence changed from 6.09% to 6.78%, whereas the four-indicator fixed basket changed from 6.09% to 6.06% (fixed change -0.03 pp; 95% CI -1.10 to 1.03). The apparent full-universe endpoint increase is absent in the fixed-basket point estimates, and both change intervals include zero. This period does not support a clear increase in population multiple use under constant measurement scope.

In 2022-2025, multiple use declined from 3.53% to 2.68% with the full universe and from 3.48% to 2.57% with the contemporary fixed basket (fixed change -0.90 pp; 95% CI -1.72 to -0.08). At the same time, mean FDA/CDC-grouped count among users of that fixed basket rose from 1.60 to 1.73 (change 0.13; 95% CI 0.01 to 0.26). Thus the recent decline in population multiple-use prevalence and the increase in breadth among remaining basket users both persist when the measured indicators are held constant. The latter is a conditional population-composition result, not evidence that individual respondents increased their product use.

Read each fixed-basket contrast alongside its full-universe counterpart. A change that remains in the fixed basket demonstrates a change among consistently measured constructs. A change that is attenuated, absent, or reversed should narrow the corresponding breadth claim. Neither agreement nor a small contemporary gap establishes that heterogeneity increased over the entire 1999-2025 period. The fixed traditional-product basket omits emerging products by design, and pairwise overlap or breadth among remaining users can evolve differently from population multiple-use prevalence.

The primary full-universe analysis remains substantively useful for describing the evolving observed product system. Conclusions about increasing product heterogeneity should be separated from conclusions about population prevalence, conditional breadth, and specific co-use relationships, and tied to the eras and baskets supported by these sensitivity results.

## Reproduction and outputs

Run `Rscript 160-fixed-product-sensitivity.r` from the repository root after building the final cross-section. No primary analysis files or respondent data are overwritten.

- `figures/nyts_fixed_product_availability.csv`
- `figures/nyts_fixed_product_baskets.csv`
- `figures/nyts_fixed_product_sample_audit.csv`
- `figures/nyts_fixed_product_trends.csv`
- `figures/nyts_fixed_product_endpoint_changes.csv`
- `figures/nyts_fixed_product_pairwise.csv`
- `figures/nyts_fixed_product_pairwise_changes.csv`
- `figures/nyts_fixed_product_sensitivity.png`

Generated from `data/final/nyts_1999_2025_crosssection.rds` by `160-fixed-product-sensitivity.r`.
