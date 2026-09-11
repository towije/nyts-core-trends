# Parallel Product-System Indicators in the Harmonized NYTS Repeated Cross-Section, 1999-2025

## Purpose

This section reports a deliberately parallel set of tobacco and nicotine product indicators from the harmonized NYTS repeated cross-section. The aim is to strengthen the originality of the analysis by moving beyond isolated current-use prevalence estimates. For each measured product, the section reports current-use prevalence, high-frequency use on 20 or more days, daily use, mean days of use among all respondents, and mean and median days of use among current users. Products are labelled using a scientific taxonomy that distinguishes tobacco content from combustion and delivery. The section then adds product-family co-use, using a mutually cautious family definition that collapses overlapping oral indicators into a single oral family.

## Measures

Current use is defined as any use in the past 30 days. High-frequency use is defined as use on 20 or more of the past 30 days. Daily use is defined as use on all 30 of the past 30 days. The two high-frequency columns in the product table are population-level indicators, meaning that the denominator is all respondents with the relevant product measure in that wave. The final two columns show the corresponding 20+ day and daily shares among current users. Mean days among all respondents combines prevalence and frequency among users into a population-level product-use frequency measure; it does not quantify nicotine dose, toxicant exposure, dependence or health burden. Mean and median days among users describe intensity conditional on current use. Estimates use the NYTS complex survey design with analysis weights, strata, and PSUs. Prevalence and mean estimates are accompanied by standard errors, 95% confidence intervals, relative standard errors, and reliability flags in the CSV output. Reported estimates are suppressed when the unweighted denominator is below 50 or the relative standard error exceeds 30%.

Product-family co-use is defined from current-use flags for cigarettes, cigars, e-cigarettes, heated tobacco products, hookah, pipe tobacco, bidis, and a combined oral family. The oral family includes smokeless tobacco, snus, dissolvable tobacco, nicotine pouches, and other oral nicotine products. This co-use family is a counting device, not a statement that all oral products have the same tobacco content. It prevents the main co-use measure from mechanically inflating the number of product families when multiple oral-product questionnaire items overlap.

The local analytical file contains 472,882 respondents from 21 survey years. The current endpoint is 2025.

Long-run trend displays and text should be read across methodological eras rather than as one uninterrupted adjacent-wave series. NYTS used paper-and-pencil questionnaires through 2018, moved to electronic in-school administration in 2019, and was administered online during emergency COVID-19 protocols in 2021. CDC noted that changes to the 2019 survey could affect estimates and cautioned that 2021 results cannot be directly compared with previous NYTS years.

The key method breaks are:

| Break year | Break | Interpretive implication | Source | DOI |
| --- | --- | --- | --- | --- |
| 2019 | 2019 electronic administration | NYTS changed from paper-and-pencil administration to electronic in-school data collection; CDC noted that changes to mode, preambles, and product images could affect estimates. | CDC MMWR Surveillance Summaries 2019;68(12) | https://doi.org/10.15585/mmwr.ss6812a1 |
| 2021 | 2021 COVID-era administration | NYTS was administered online during emergency COVID-19 protocols, with students participating at school, at home, or elsewhere; CDC cautioned that 2021 results cannot be compared with previous NYTS survey results. | CDC MMWR Surveillance Summaries 2022;71(5) | https://doi.org/10.15585/mmwr.ss7105a1 |

## Parallel Product Metrics in 2025

| Product | Product family | Current use, all respondents | 20+ days, all respondents | Daily use, all respondents | Mean days, all respondents | Mean days among users | Median days among users | 20+ days among users | Daily use among users |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| E-cigarettes | Non-tobacco electronic aerosol | 5.18% | 2.13% | 1.42% | 0.74 | 14.32 | 10.00 | 41.18% | 27.53% |
| Nicotine pouches | Non-tobacco oral nicotine | 1.65% | 0.43% | 0.29% | 0.17 | 10.45 | 5.00 | 26.29% | 17.63% |
| Cigarettes | Combusted tobacco | 1.41% | 0.29% | 0.22% | 0.12 | 8.73 | 3.00 | 20.79% | 15.76% |
| Cigars | Combusted tobacco | 1.03% | 0.24% | 0.16% | 0.09 | 9.02 | 3.00 | 23.07% | 15.89% |
| Hookah | Combusted tobacco | 0.66% | 0.18% | 0.12% | 0.07 | 10.17 | 3.00 | 26.82% | 18.50% |
| Smokeless tobacco | Noncombusted oral tobacco | 0.66% | 0.23% | 0.18% | 0.08 | 12.70 | 6.00 | 34.23% | 27.37% |
| Heated tobacco | Noncombusted heated tobacco | 0.63% | 0.16% | 0.12% | 0.07 | 10.57 | 5.00 | 25.82% | 18.45% |
| Other oral nicotine | Oral nicotine, content indeterminate | 0.62% | 0.23% | 0.17% | 0.08 | 13.16 | 9.00 | 36.48% | 26.85% |
| Snus | Noncombusted oral tobacco | 0.57% | 0.21% | 0.15% | 0.07 | 13.05 | 8.00 | 36.03% | 26.26% |
| Bidis | Combusted tobacco | 0.44% | 0.15% | 0.08% | 0.05 | 12.06 | 6.00 | 33.75% | 19.03% |
| Pipe tobacco | Combusted tobacco | 0.36% | 0.10% | 0.07% | 0.04 | 10.80 | 5.00 | 29.05% | 20.25% |

The parallel reporting strategy changes the interpretation of the latest wave. In 2025, e-cigarettes remained the leading measured product by current-use prevalence, population-level daily use, and mean use-days among all respondents. E-cigarettes accounted for 5.18% current use, 2.13% use on 20 or more days, 1.42% daily use, and 0.74 mean use-days per respondent. These values show that e-cigarettes were not only the most prevalent product, but also the largest contributor to recent use-days.

The highest mean intensity among current users in 2025 was observed for E-cigarettes, at 14.32 days among users. This conditional intensity measure should be interpreted separately from population prevalence: lower-prevalence products can still have relatively frequent use among the subset of respondents who use them.

Nicotine pouches had 1.65% current use, 0.43% use on 20 or more days, 0.29% daily use, and 0.17 mean use-days among all respondents in 2025. Their mean use-days per respondent remained below e-cigarettes but was comparable to or higher than several traditional tobacco products, supporting their treatment as a distinct contemporary product category.

A complementary [common-scale mean-days sensitivity](10_common_scale_frequency_sensitivity.md), generated by `170-common-scale-frequency-sensitivity.r`, maps exact responses onto fixed historical frequency bands before midpoint assignment. It compares mean use-days per respondent and per current product user on identical samples and preserves the existing 20+ day and daily classifications. This response-scale check supports interpretation of mean-days trends alongside the documented administration breaks.

## Historical Anchors

| Product | First measured year | Peak current-use prevalence | Peak mean days, all respondents | Latest current use | Latest daily use |
| --- | --- | --- | --- | --- | --- |
| Bidis | 1999 | 1999 (3.82%) | 1999 (0.30) | 0.44% | 0.08% |
| Cigarettes | 1999 | 2000 (19.65%) | 2000 (3.02) | 1.41% | 0.22% |
| Cigars | 1999 | 2000 (11.13%) | 1999 (0.67) | 1.03% | 0.16% |
| Pipe tobacco | 1999 | 2002 (3.37%) | 2002 (0.39) | 0.36% | 0.07% |
| Smokeless tobacco | 1999 | 2000 (5.17%) | 2011 (0.66) | 0.66% | 0.18% |
| E-cigarettes | 2014 | 2019 (19.92%) | 2019 (2.31) | 5.18% | 1.42% |
| Hookah | 2016 | 2016 (3.50%) | 2016 (0.30) | 0.66% | 0.12% |
| Heated tobacco | 2019 | 2019 (1.57%) | 2019 (0.15) | 0.63% | 0.12% |
| Dissolvable tobacco | 2021 | 2022 (0.29%) | 2022 (0.04) | Not measured | Not measured |
| Nicotine pouches | 2021 | 2024 (1.72%) | 2024 (0.19) | 1.65% | 0.29% |
| Snus | 2021 | 2023 (0.74%) | 2024 (0.09) | 0.57% | 0.15% |
| Other oral nicotine | 2023 | 2024 (1.16%) | 2024 (0.13) | 0.62% | 0.17% |

The historical anchors show the product-system transition, but they should not be read as a perfectly comparable uninterrupted series. Cigarettes peaked during the paper-and-pencil era, whereas the highest observed e-cigarette value occurs in 2019, the first electronic-administration year. The shift is visible on every parallel dimension: current-use prevalence, daily use, and mean use-days among all respondents. Cigarette current use declined from 19.65% in 2000 and 18.99% in 1999 to 1.41% in 2025, while cigarette daily use declined from 5.54% in 1999 to 0.22% in 2025. E-cigarette current use was highest in 2019 at 19.92% and was 5.18% in 2025, but direct adjacent-wave interpretation across the 2018-2019 and 2020-2021 breaks should be avoided.

A compact selected-year view is useful for manuscript reporting:

| Year | Product | Current use | 20+ days | Daily use | Mean days, all | Mean/median days among users |
| --- | --- | --- | --- | --- | --- | --- |
| 1999 | Cigarettes | 18.99% | 7.82% | 5.54% | 2.83 | 14.88 / 14.50 |
| 1999 | Smokeless tobacco | 4.74% | 1.57% | 1.32% | 0.59 | 12.51 / 4.00 |
| 2014 | Cigarettes | 6.17% | 1.83% | 1.32% | 0.72 | 11.65 / 4.00 |
| 2014 | E-cigarettes | 9.16% | 1.36% | 0.86% | 0.72 | 7.86 / 4.00 |
| 2014 | Smokeless tobacco | 3.78% | 1.49% | 1.07% | 0.54 | 14.39 / 14.50 |
| 2018 | Cigarettes | 5.22% | 1.20% | 0.83% | 0.53 | 10.12 / 4.00 |
| 2018 | E-cigarettes | 13.49% | 3.50% | 2.37% | 1.50 | 11.11 / 4.00 |
| 2018 | Smokeless tobacco | 2.97% | 1.04% | 0.87% | 0.39 | 13.21 / 7.50 |
| 2019 | Cigarettes | 4.26% | 1.23% | 0.80% | 0.47 | 10.91 / 5.00 |
| 2019 | E-cigarettes | 19.92% | 6.06% | 3.67% | 2.31 | 11.59 / 5.00 |
| 2019 | Smokeless tobacco | 2.96% | 1.01% | 0.77% | 0.37 | 12.50 / 6.00 |
| 2021 | Cigarettes | 1.50% | 0.28% | 0.20% | 0.12 | 8.29 / 3.00 |
| 2021 | E-cigarettes | 7.48% | 2.94% | 1.84% | 1.02 | 13.66 / 10.00 |
| 2021 | Nicotine pouches | 0.73% | 0.12% | NA | 0.06 | 7.96 / 3.00 |
| 2021 | Smokeless tobacco | 0.72% | 0.21% | 0.14% | 0.08 | 11.43 / 5.00 |
| 2022 | Cigarettes | 1.61% | 0.42% | 0.31% | 0.16 | 9.95 / 3.00 |
| 2022 | E-cigarettes | 9.32% | 3.95% | 2.57% | 1.36 | 14.58 / 10.00 |
| 2022 | Nicotine pouches | 1.03% | 0.27% | 0.22% | 0.11 | 10.65 / 5.00 |
| 2022 | Smokeless tobacco | 0.93% | 0.34% | 0.32% | 0.13 | 13.51 / 9.00 |
| 2023 | Cigarettes | 1.54% | 0.42% | 0.31% | 0.16 | 10.25 / 4.00 |
| 2023 | E-cigarettes | 7.56% | 2.63% | 1.90% | 0.98 | 13.02 / 8.00 |
| 2023 | Nicotine pouches | 1.42% | 0.41% | 0.24% | 0.15 | 10.80 / 6.00 |
| 2023 | Other oral nicotine | 1.12% | 0.23% | 0.16% | 0.10 | 9.15 / 3.00 |
| 2023 | Smokeless tobacco | 0.79% | 0.24% | 0.18% | 0.09 | 11.78 / 7.00 |
| 2025 | Cigarettes | 1.41% | 0.29% | 0.22% | 0.12 | 8.73 / 3.00 |
| 2025 | E-cigarettes | 5.18% | 2.13% | 1.42% | 0.74 | 14.32 / 10.00 |
| 2025 | Nicotine pouches | 1.65% | 0.43% | 0.29% | 0.17 | 10.45 / 5.00 |
| 2025 | Other oral nicotine | 0.62% | 0.23% | 0.17% | 0.08 | 13.16 / 9.00 |
| 2025 | Smokeless tobacco | 0.66% | 0.23% | 0.18% | 0.08 | 12.70 / 6.00 |

## Product-Family Co-Use

The mutually cautious product-family count in 2025 was:

| Product-family count | Respondents | Families measured |
| --- | --- | --- |
| 0 families | 92.81% | 8 |
| 1 family | 4.68% | 8 |
| 2 families | 1.32% | 8 |
| 3+ families | 1.19% | 8 |

The most common product-family co-use pairs in 2025 were:

| Product-family pair | Co-use, all respondents | Overlap among users of either family | Unweighted co-users |
| --- | --- | --- | --- |
| E-cigarettes + Oral family | 1.12% | 17.69% | 322 |
| Cigarettes + E-cigarettes | 1.00% | 17.92% | 279 |
| Cigars + E-cigarettes | 0.58% | 10.22% | 162 |
| Cigarettes + Oral family | 0.56% | 17.86% | 176 |
| Cigars + Oral family | 0.45% | 15.87% | 136 |
| Cigarettes + Cigars | 0.42% | 21.03% | 124 |
| Heated tobacco (noncombusted) + Oral family | 0.42% | 16.93% | 131 |
| E-cigarettes + Heated tobacco (noncombusted) | 0.34% | 6.16% | 104 |
| E-cigarettes + Hookah | 0.34% | 6.10% | 98 |
| Hookah + Oral family | 0.31% | 11.84% | 104 |
| Cigars + Hookah | 0.26% | 17.84% | 76 |
| E-cigarettes + Bidis | 0.26% | 4.76% | 72 |

In 2025, the leading family co-use pair was E-cigarettes + Oral family: 1.12% of all respondents used both families, and 17.69% of respondents who used either family used both. This distinction is substantively important. Population-level co-use remains uncommon because most respondents do not use any measured product, but overlap within the current-user population can still be substantial.

The family count distribution reinforces this point. In 2025, 92.81% of respondents used no measured product family, 4.68% used one family, 1.32% used two families, and 1.19% used three or more families. Thus, single-family use was the modal pattern among current users, but multi-family use remained large enough to require explicit reporting rather than being treated as residual noise.

## Interpretation

The central substantive result is that youth tobacco and nicotine use cannot be adequately summarized by current-use prevalence alone. Prevalence identifies the size of the user population, but it does not show whether use is occasional or sustained. Daily use and 20+ day use identify the high-frequency tail. Mean days among all respondents summarizes population-level product-use frequency, while mean and median days among users distinguish the intensity profile of current users from the population average. Product-family co-use then adds the breadth of involvement across the product system.

The era-framed contrast between cigarettes and e-cigarettes illustrates why these dimensions should be reported together. Cigarette use declined from an early paper-and-pencil-era pattern of higher mean use-days to 1.41% current use and 0.22% daily use in 2025. E-cigarettes were highest in the 2019 electronic-administration wave and remained at 5.18% current use, 1.42% daily use, and 14.32 mean days among current users in 2025. This supports a product-system interpretation, but not direct causal attribution from adjacent changes across documented administration breaks.

The newer oral products add a second reason for parallel reporting. Their population prevalence and mean use-days per respondent are lower than e-cigarettes, but nicotine pouches and the broader oral family now contribute measurable current use, high-frequency use, and co-use with other product families. Nicotine pouches can be described as non-tobacco oral nicotine products. The broader other-oral-nicotine construct is more cautious: it is questionnaire-defined as oral nicotine, but its content and examples are heterogeneous enough that the scientific taxonomy treats tobacco content as partly indeterminate.

## Limited Subgroup Robustness

The [school-level and supplementary sex check](11_subgroup_robustness.md), generated by `180-subgroup-robustness.r`, supports the historical decline in daily cigarette use and the 2014-2018 increase in e-cigarette use-days in both school groups. E-cigarettes lead mean use-days per respondent in both school groups and both sex groups in 2025. Recent declines require qualification: in 2022-2025, fixed-basket multiple use fell from 4.92% to 3.23% in high school (change -1.69 percentage points; 95% CI -2.79 to -0.59), while middle-school estimates changed from 1.46% to 1.60% (change 0.14; 95% CI -0.50 to 0.77). Recent e-cigarette use-days declined in high school but were approximately flat and imprecisely estimated in middle school. Conditional fixed-basket breadth increased in both school-group point estimates, with both change intervals including zero. All 12 sex-specific endpoint checks agree in direction with the overall estimates, although several are imprecise. These descriptive survey-domain checks qualify the pooled conclusions without establishing between-group differences or equivalence.

## Manuscript-Ready Conclusion

A prevalence-only analysis would describe the decline in youth tobacco use but would miss how use is concentrated among remaining users and how products combine within the current-user subgroup. The harmonized NYTS repeated cross-section supports a more original product-system analysis by reporting current-use prevalence, daily use, 20+ day use, population-level use-days, user-level intensity, and product-family co-use in parallel. This framework shows that the youth product landscape shifted from cigarette-centered combusted tobacco use toward a more heterogeneous system in which e-cigarettes dominate recent use-days as non-tobacco electronic aerosol products, nicotine pouches are measurable non-tobacco oral nicotine products, heated tobacco products are tobacco-containing but noncombusted, and multi-family co-use persists among a small but analytically important subgroup of respondents.

## Output Files

- `figures/nyts_parallel_product_metrics_trends.csv`
- `figures/nyts_parallel_product_metrics_2025.csv`
- `figures/nyts_product_family_count_trends.csv`
- `figures/nyts_product_family_co_use_trends.csv`
- `figures/nyts_product_family_co_use_2025.csv`

Generated by `130-parallel-product-system-report.r` from `nyts_1999_2025_crosssection.rds`.
