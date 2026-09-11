# Common-Scale Sensitivity for Mean Product Use-Days

## Purpose and reference

The primary frequency series retains exact 0-30-day responses and assigns midpoints to historical categorical responses. This sensitivity uses a fixed response scale over time for each product: exact responses are first placed into historical frequency bands, then assigned the same midpoint values as categorical responses. This follows the recategorization principle in [Sun, Mendez and Warner (2021), Trends in Nicotine Product Use Among US Adolescents, 1999-2020](https://jamanetwork.com/journals/jamanetworkopen/fullarticle/2783483), doi:10.1001/jamanetworkopen.2021.18788. Only the response-scale approach is adopted here; results remain product-specific use-days, with no risk weighting or cross-product total.

## Fixed response scales

The standard historical scale is 0, 1-2, 3-5, 6-9, 10-19, 20-29 and 30 days, assigned 0, 1.5, 4, 7.5, 14.5, 24.5 and 30 use-days. All products except bidis use these seven bands. Products measured only with exact responses use the same reference scale, without implying that those products were observed in earlier surveys.

The retained bidi series includes a 3-9-day category. To avoid inventing a division within this category, bidis use 0, 1-2, 3-9, 10-19, 20-29 and 30 days throughout, with midpoints 0, 1.5, 6, 14.5, 24.5 and 30. Earlier narrower bidi categories are also coarsened. Thus scale membership is fixed within each product over time. The exact source categories and affected waves are exported in the audit; the mapping table covers every valid exact day and categorical token.

The conversion reads original harmonized frequency responses, not synthetic midpoint numbers: an exact response of 4 days and a 3-5-day category can then be handled explicitly. Synthetic frequency availability gates every product-wave, so binary current-use-only items cannot acquire invented use-days. Source missingness in available items retains script 060's zero/no-reported-use convention, and structurally unavailable product-waves remain missing. This isolates response-scale sensitivity rather than changing sample composition or missing-data treatment.

## Estimation and interpretation

Both scales use identical respondents, weights, strata and PSUs within each product-wave. Means are reported for all respondents and conditional on current product use. The latter denominator is identical across scales because zero/nonzero status is preserved. The same survey estimator and user-subgroup convention as script 090 are used. CSVs include raw and reportable estimates, standard errors, normal 95% confidence intervals, denominators and reliability flags. Mean estimates are suppressed for denominators below 50 or RSE above 30%. Signed common-minus-primary differences use respondent-level differences, retaining paired covariance, and are reported only when both component means and uncertainty are available; RSE suppression is not applied to a signed near-zero difference.

Within-era endpoint changes assume independent survey waves and use the sum of endpoint variances. Their intervals are descriptive and unadjusted for multiple comparisons. No endpoint contrasts cross the 2019 or 2021 administration breaks; 2021 is displayed separately. Common midpoints address response granularity, not changes in wording, recall, product recognition, administration mode, or the product universe. Midpoints remain approximations to unknown within-band frequency distributions.

Use-days measure frequency of product use. Mean use-days per respondent combines prevalence and frequency among users; it does not measure nicotine dose, toxicant exposure, dependence, or health burden. Values are product-specific and should not be interpreted as risk-equivalent across products.

## Long-run anchors and within-era changes

| Product | Year | Primary mean days | Common-scale mean days | Difference, days |
| --- | --- | --- | --- | --- |
| Cigarette | 1999 | 2.827 | 2.827 | 0.000 |
| Cigarette | 2018 | 0.529 | 0.529 | 0.000 |
| Cigarette | 2019 | 0.465 | 0.481 | 0.016 |
| Cigarette | 2021 | 0.124 | 0.131 | 0.007 |
| Cigarette | 2025 | 0.123 | 0.128 | 0.005 |
| E-cigarette | 2018 | 1.498 | 1.498 | 0.000 |
| E-cigarette | 2019 | 2.309 | 2.408 | 0.099 |
| E-cigarette | 2021 | 1.021 | 1.059 | 0.037 |
| E-cigarette | 2025 | 0.741 | 0.763 | 0.022 |

| Product | Period | Scale | Change in mean days | 95% CI |
| --- | --- | --- | --- | --- |
| Cigarette | 1999-2018 | primary | -2.298 | -2.733 to -1.863 |
| Cigarette | 1999-2018 | common_scale | -2.298 | -2.733 to -1.863 |
| Cigarette | 2019-2020 | primary | -0.193 | -0.357 to -0.030 |
| Cigarette | 2019-2020 | common_scale | -0.195 | -0.362 to -0.028 |
| Cigarette | 2022-2025 | primary | -0.038 | -0.085 to 0.010 |
| Cigarette | 2022-2025 | common_scale | -0.035 | -0.083 to 0.014 |
| E-cigarette | 2014-2018 | primary | 0.779 | 0.528 to 1.031 |
| E-cigarette | 2014-2018 | common_scale | 0.779 | 0.528 to 1.031 |
| E-cigarette | 2019-2020 | primary | -0.599 | -1.020 to -0.178 |
| E-cigarette | 2019-2020 | common_scale | -0.649 | -1.079 to -0.218 |
| E-cigarette | 2022-2025 | primary | -0.618 | -0.892 to -0.344 |
| E-cigarette | 2022-2025 | common_scale | -0.638 | -0.918 to -0.359 |

Across reportable product-waves, the largest absolute population-mean recoding difference was 0.099 days for E-cigarette in 2019 (common minus primary).

The direction of the cigarette and e-cigarette endpoint changes agrees between scales in 6 of 6 reportable within-era comparisons. The primary and common-scale confidence intervals should still be consulted: agreement in direction is not evidence that every change differs from zero. The cigarette and e-cigarette series are unchanged before the introduction of exact responses; recoding newer observations alters their levels modestly while preserving the principal within-era patterns shown above.

## Product-specific comparison in 2025

| Product | Primary mean days | Common-scale mean days | Difference, days |
| --- | --- | --- | --- |
| Bidis | 0.053 | 0.055 | 0.002 |
| Cigar | 0.093 | 0.099 | 0.006 |
| Cigarette | 0.123 | 0.128 | 0.005 |
| E-cigarette | 0.741 | 0.763 | 0.022 |
| Heated Tobacco | 0.067 | 0.069 | 0.002 |
| Hookah | 0.067 | 0.070 | 0.002 |
| Nicotine Pouch | 0.172 | 0.180 | 0.008 |
| Oral Nicotine | 0.082 | 0.084 | 0.002 |
| Pipe | 0.039 | 0.039 | 0.000 |
| Smokeless | 0.084 | 0.086 | 0.003 |
| Snus | 0.074 | 0.077 | 0.003 |

![Mean use-days per respondent](../figures/nyts_common_scale_frequency_all_respondents.png)

![Mean use-days among product users](../figures/nyts_common_scale_frequency_current_product_users.png)

## Robust comparative anchors

Respondent-level checks found 0 current-use, 0 20+ day and 0 daily-use classification mismatches across all available product-waves. Accordingly, current-use denominators and the existing 20+ day and daily indicators are preserved exactly by this recoding. Those threshold measures remain complementary anchors for interpreting mean-days trends.

## Reproduction and outputs

Run `Rscript 170-common-scale-frequency-sensitivity.r` after scripts 060 and 090, then `Rscript test-common-scale-frequency.r` to verify band boundaries, structural missingness, baseline replication, paired differences and threshold invariance.

- `figures/nyts_common_scale_frequency_mapping.csv`
- `figures/nyts_common_scale_frequency_audit.csv`
- `figures/nyts_common_scale_frequency_trends.csv`
- `figures/nyts_common_scale_frequency_endpoint_changes.csv`
- `figures/nyts_common_scale_frequency_all_respondents.png`
- `figures/nyts_common_scale_frequency_current_product_users.png`

Generated from `data/final/nyts_1999_2025_crosssection.rds`.
