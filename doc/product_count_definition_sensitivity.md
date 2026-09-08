# Sensitivity Analysis: Official Product Count Versus Mutually Cautious Product-Family Count

## Purpose

This section evaluates whether conclusions about multi-product youth tobacco and nicotine use depend on the counting unit used to define product breadth. The primary surveillance-style specification follows the official FDA/CDC product-count logic: each measured product category is counted separately. The sensitivity specification uses a mutually cautious product-family count: cigarettes, cigars, e-cigarettes, heated tobacco, hookah, pipe tobacco, and bidis are counted separately, but overlapping oral tobacco and nicotine indicators are collapsed into a single oral tobacco/nicotine family.

The sensitivity analysis is not intended to replace the official count. Its purpose is to test whether the manuscript's substantive claims are robust to a more conservative definition that avoids mechanically inflating product breadth when respondents endorse more than one oral-product item. This is especially relevant in the contemporary NYTS waves, where nicotine pouches, snus, smokeless tobacco, dissolvable tobacco, and other oral nicotine products can all appear as separate questionnaire items.

## Definitions

| Definition | Counting unit | Components in 2025 endpoint | Interpretive use |
| --- | --- | --- | --- |
| Official FDA/CDC product count | Individual FDA/CDC product categories | E-cigarettes; Nicotine pouches; Cigarettes; Cigars; Smokeless tobacco; Snus; Dissolvable tobacco; Heated tobacco; Hookah; Other oral nicotine products; Pipe tobacco; Bidis | Comparable with official NYTS multiple-product surveillance measures when the same product set is measured. |
| Mutually cautious product-family count | Product families, with overlapping oral tobacco/nicotine items collapsed | Cigarettes; Cigars; E-cigarettes; Heated tobacco; Hookah; Pipe tobacco; Bidis; Oral tobacco/nicotine family: smokeless tobacco, snus, dissolvable tobacco, nicotine pouches, and other oral nicotine products | Sensitivity specification that avoids treating multiple measured oral items as independent product-family breadth. |

For each survey year, the script reconstructs the official FDA/CDC-style count from available product-level current-use indicators and compares it with the precomputed mutually cautious product-family count in the harmonized file. Both measures use the same respondent records and survey weights. The analysis reports any use, multiple use, use of three or more products or families, mean count, and reclassification between definitions. Estimates are weighted when valid survey weights are available for at least 90% of the analytic denominator.

The analytical file contains 472,882 respondents from 21 NYTS survey years (1999-2025). The endpoint is 2025.

## Main Sensitivity Results

| Year | Official products measured | Cautious families measured | Official multiple-product use | Cautious multi-family use | Difference | Official 3+ products | Cautious 3+ families | 3+ difference | Any lower cautious count |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1999 | 5 | 5 | 11.09% | 11.09% | 0.00 pp | 3.82% | 3.82% | 0.00 pp | 0.00% |
| 2014 | 4 | 4 | 6.09% | 6.09% | 0.00 pp | 2.61% | 2.61% | 0.00 pp | 0.00% |
| 2019 | 6 | 6 | 8.01% | 8.01% | 0.00 pp | 3.34% | 3.34% | 0.00 pp | 0.00% |
| 2021 | 11 | 8 | 2.72% | 2.64% | 0.08 pp | 1.02% | 0.91% | 0.11 pp | 0.44% |
| 2023 | 11 | 8 | 3.33% | 3.24% | 0.09 pp | 1.77% | 1.42% | 0.34 pp | 0.93% |
| 2024 | 11 | 8 | 3.01% | 2.80% | 0.21 pp | 1.58% | 1.24% | 0.34 pp | 1.12% |
| 2025 | 11 | 8 | 2.68% | 2.51% | 0.18 pp | 1.41% | 1.19% | 0.22 pp | 0.79% |

Across the selected years, the two definitions produce identical any-use estimates; no year showed a mismatch in whether a respondent had any current use. This is expected because the cautious definition changes only the counting unit, not whether any measured product was used. The definition matters for breadth. In 2025, official multiple-product use was 2.68%, while cautious multi-family use was 2.51%, a difference of 0.18 pp. The corresponding 3+ estimate changed from 1.41% under the official product count to 1.19% under the cautious family count, a difference of 0.22 pp.

The largest absolute difference in multiple-use prevalence occurred in 2024: 3.01% under the official definition versus 2.80% under the cautious definition, a gap of 0.21 pp. The first observed year with any respondent-level downward reclassification was 2021, coinciding with the period in which multiple oral tobacco and nicotine product indicators were measured in parallel.

## Mean Count and Reclassification

| Year | Official mean product count | Cautious mean family count | Mean-count difference | Mean difference among current users | Official multiple users reclassified as one family |
| --- | --- | --- | --- | --- | --- |
| 1999 | 0.41 | 0.41 | 0.00 | 0.00 | 0.00% |
| 2014 | 0.24 | 0.24 | 0.00 | 0.00 | 0.00% |
| 2019 | 0.37 | 0.37 | 0.00 | 0.00 | 0.00% |
| 2021 | 0.14 | 0.14 | 0.01 | 0.07 | 2.94% |
| 2023 | 0.18 | 0.16 | 0.01 | 0.15 | 2.68% |
| 2024 | 0.15 | 0.13 | 0.02 | 0.23 | 7.07% |
| 2025 | 0.13 | 0.12 | 0.01 | 0.17 | 6.61% |

Mean product breadth is also stable in substantive terms. In 2025, the official mean product count was 0.13 and the cautious mean family count was 0.12, a difference of 0.01 count units. Among current users, the mean respondent-level reduction from the official count to the cautious count was 0.17. This indicates that collapsing oral products changes the breadth measure for a small subset of users rather than altering the overall population pattern.

The strongest reclassification among official multiple-product users occurred in 2024, when 7.07% of respondents classified as official multiple-product users were classified as single-family users under the cautious definition. This subgroup is substantively important because it identifies respondents whose apparent product breadth is driven by multiple oral-product indicators rather than by use across distinct product families.

The 2025 cross-tabulation shows where the definitions diverge:

| Official product-count category | Cautious family-count category | Respondents | Unweighted n |
| --- | --- | --- | --- |
| 0 | 0 | 92.81% | 21,678 |
| 1 | 1 | 4.51% | 1,182 |
| 2 | 1 | 0.12% | 40 |
| 2 | 2 | 1.16% | 320 |
| 3+ | 1 | 0.06% | 13 |
| 3+ | 2 | 0.16% | 53 |
| 3+ | 3+ | 1.19% | 344 |

The respondent-level reclassification distribution in 2025 was:

| Reclassification | Respondents |
| --- | --- |
| Same count | 99.21% |
| Lower by 1 under cautious definition | 0.46% |
| Lower by 2+ under cautious definition | 0.33% |

## Interpretation

The sensitivity analysis supports two conclusions. First, the broad finding that youth tobacco and nicotine use has become a multi-product system is robust to the counting definition. The cautious family specification leaves the overall any-use pattern unchanged and produces only modest changes in multiple-use and mean-count estimates. Second, the definition is not irrelevant. In the contemporary waves, a small share of respondents moves from a higher official product count to a lower cautious family count because several oral tobacco and nicotine items are measured separately. This confirms that official product counts are appropriate for surveillance comparability, but product-family counts are preferable when the inferential target is breadth across distinct product families.

The cautious definition is therefore a sensitivity specification with a clear role in the manuscript. It demonstrates that multi-product conclusions are not merely an artefact of counting smokeless tobacco, snus, dissolvable tobacco, nicotine pouches, and other oral nicotine as separate units. At the same time, the official definition should remain visible because it aligns with FDA/CDC reporting and preserves comparability with annual NYTS surveillance summaries.

## Manuscript-Ready Conclusion

Sensitivity analyses comparing the official FDA/CDC product count with a mutually cautious product-family count show that the main conclusions are robust to the definition of product breadth. In 2025, multiple use was 2.68% under the official product count and 2.51% under the cautious family count; 3+ use was 1.41% and 1.19%, respectively. The difference is concentrated among respondents endorsing multiple oral tobacco or nicotine products, for whom the cautious specification reduces potential overstatement of breadth across distinct product families. These findings support reporting the FDA/CDC product count for surveillance comparability while using the mutually cautious product-family count as a conservative robustness check for claims about multi-product involvement.

## Output Files

- `figures/nyts_product_count_definition_sensitivity_trends.csv`
- `figures/nyts_product_count_definition_category_shares.csv`
- `figures/nyts_product_count_definition_crosstab_2025.csv`
- `figures/nyts_product_count_definition_reclassification_trends.csv`

Generated by `140-product-count-definition-sensitivity.r` from `nyts_1999_2025_crosssection.rds`.
