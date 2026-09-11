# Scientific Product Taxonomy for the Harmonized NYTS Repeated Cross-Section

## Purpose

This section defines the scientific product taxonomy used in the harmonized NYTS repeated cross-section. The taxonomy is separated from the FDA/CDC statutory-surveillance composite. FDA/CDC categories remain essential for benchmark validation and comparability with official surveillance releases, but they do not determine the scientific terminology used in manuscript interpretation.

The taxonomy is organized along two primary dimensions: tobacco content and combustion/delivery. This separation prevents common category errors. Heated tobacco products are tobacco-containing but noncombusted. Nicotine pouches are non-tobacco oral nicotine products. E-cigarettes are non-tobacco electronic aerosol products, but the product-level current-use item does not by itself confirm that the respondent used nicotine-containing e-liquid. The broad other-oral-nicotine construct is kept partly indeterminate because questionnaire wording and examples can be heterogeneous.

## Product-Level Taxonomy

| Product | Tobacco content | Nicotine status | Delivery route | Combustion status | Scientific family | FDA/CDC category |
| --- | --- | --- | --- | --- | --- | --- |
| Cigarettes | tobacco_containing | tobacco_nicotine_expected | inhaled | combusted | combusted_tobacco | cigarette |
| Cigars | tobacco_containing | tobacco_nicotine_expected | inhaled | combusted | combusted_tobacco | cigar |
| Smokeless tobacco | tobacco_containing | tobacco_nicotine_expected | oral | noncombusted | oral_tobacco | smokeless_tobacco |
| Snus | tobacco_containing | tobacco_nicotine_expected | oral | noncombusted | oral_tobacco | smokeless_tobacco |
| Dissolvable tobacco products | tobacco_containing | tobacco_nicotine_expected | oral | noncombusted | oral_tobacco | other_oral_nicotine |
| Heated tobacco products | tobacco_containing | tobacco_nicotine_expected | inhaled_aerosol | heated_noncombusted | heated_tobacco | heated_tobacco |
| Hookah or waterpipe tobacco | tobacco_containing | tobacco_nicotine_expected | inhaled | combusted | combusted_tobacco | hookah |
| Pipe tobacco | tobacco_containing | tobacco_nicotine_expected | inhaled | combusted | combusted_tobacco | pipe |
| Bidis | tobacco_containing | tobacco_nicotine_expected | inhaled | combusted | combusted_tobacco | bidis |
| Nicotine pouches | non_tobacco | questionnaire_confirmed_nicotine | oral | noncombusted | non_tobacco_oral_nicotine | nicotine_pouch |
| E-cigarettes | non_tobacco | not_confirmed_by_product_current_use_item | inhaled_aerosol | electronic_aerosol_noncombusted | non_tobacco_electronic_aerosol | e_cigarette |
| Other oral nicotine products | indeterminate_or_mixed | questionnaire_nicotine_wording_but_content_heterogeneous | oral | noncombusted_content_indeterminate | oral_nicotine_indeterminate | other_oral_nicotine |

## Derived Scientific Indicators

| Indicator | Axis | Final-file column | Interpretation |
| --- | --- | --- | --- |
| Any tobacco-containing product | Tobacco content | academic__any_tobacco_containing_product_current_use__past_30_day | Strict scientific tobacco-content composite; excludes e-cigarettes, nicotine pouches, and indeterminate oral nicotine products. |
| Any combusted tobacco product | Combustion/delivery | academic__any_combusted_tobacco_product_current_use__past_30_day | Combusted tobacco products only. |
| Any noncombusted tobacco product | Combustion/delivery | academic__any_noncombusted_tobacco_product_current_use__past_30_day | Tobacco-containing products not classified as combusted, including heated tobacco products and oral tobacco products. |
| Any confirmed non-tobacco nicotine product | Tobacco content and nicotine confirmation | academic__any_non_tobacco_confirmed_nicotine_product_current_use__past_30_day | Non-tobacco products with nicotine confirmed by the questionnaire product wording; currently nicotine pouches. |
| Any non-tobacco product | Tobacco content | academic__any_non_tobacco_product_current_use__past_30_day | Non-tobacco products regardless of whether the current-use item confirms nicotine content; currently e-cigarettes and nicotine pouches. |
| Any content-indeterminate oral nicotine product | Tobacco content and nicotine confirmation | academic__any_content_indeterminate_oral_nicotine_product_current_use__past_30_day | Broad oral nicotine construct with heterogeneous content/examples, retained as indeterminate rather than forced into tobacco or non-tobacco status. |
| Any oral product | Delivery route | academic__any_oral_product_current_use__past_30_day | All oral products, regardless of tobacco content certainty. |
| Any inhaled noncombusted aerosol product | Delivery route | academic__any_inhaled_noncombusted_aerosol_product_current_use__past_30_day | E-cigarettes and heated tobacco products as noncombusted aerosol-delivery products. |
| Any non-tobacco nicotine or indeterminate oral nicotine product | Legacy/current composite | synthetic__any_non_tobacco_nicotine_product_current_use__past_30_day | Backward-compatible composite for explicit non-tobacco nicotine plus indeterminate oral nicotine; excludes e-cigarettes unless a nicotine-specific e-cigarette construct is added. |
| Any FDA/CDC statutory-surveillance tobacco product | Parallel validation/surveillance | synthetic__any_fda_cdc_tobacco_product_current_use__past_30_day | FDA/CDC surveillance benchmark composite; intentionally parallel to, not determinative of, scientific terminology. |

## Scientific Indicator Estimates in 2025

| Indicator | Axis | Respondents in 2025 | Unweighted denominator |
| --- | --- | --- | --- |
| Any tobacco-containing product | Tobacco content | 3.19% | 23,630 |
| Any combusted tobacco product | Combustion/delivery | 2.58% | 23,630 |
| Any noncombusted tobacco product | Combustion/delivery | 1.36% | 23,630 |
| Any confirmed non-tobacco nicotine product | Tobacco content and nicotine confirmation | 1.65% | 23,630 |
| Any non-tobacco product | Tobacco content | 5.98% | 23,630 |
| Any content-indeterminate oral nicotine product | Tobacco content and nicotine confirmation | 0.62% | 23,630 |
| Any oral product | Delivery route | 2.27% | 23,630 |
| Any inhaled noncombusted aerosol product | Delivery route | 5.47% | 23,630 |
| Any non-tobacco nicotine or indeterminate oral nicotine product | Legacy/current composite | 1.98% | 23,630 |
| Any FDA/CDC statutory-surveillance tobacco product | Parallel validation/surveillance | 7.19% | 23,630 |

In 2025, the strict tobacco-content composite estimated 3.19% current use of tobacco-containing products. Within that composite, 2.58% used combusted tobacco products and 1.36% used noncombusted tobacco products. The FDA/CDC statutory-surveillance composite was higher at 7.19% because it intentionally includes products that the scientific taxonomy does not classify as tobacco-containing, including e-cigarettes and nicotine pouches.

The confirmed non-tobacco nicotine indicator estimated 1.65% in 2025 and is currently driven by nicotine pouches. The broader non-tobacco product indicator estimated 5.98% because it also includes e-cigarettes as non-tobacco electronic aerosol products. This broader indicator should not be described as confirmed nicotine-containing e-cigarette use unless a nicotine-specific e-cigarette construct is added from questionnaire items that directly identify nicotine-containing vaping.

The content-indeterminate oral nicotine indicator estimated 0.62% in 2025. It is retained separately because forcing this construct into either a tobacco-containing or non-tobacco category would overstate what the harmonized questionnaire construct can prove.

## Product-Specific Notes

| Product | Scientific note |
| --- | --- |
| Cigarettes | Tobacco-containing combusted inhaled product. |
| Cigars | Tobacco-containing combusted inhaled product. |
| Smokeless tobacco | Tobacco-containing noncombusted oral product. |
| Snus | Tobacco-containing noncombusted oral product, retained separately but grouped with smokeless tobacco in FDA/CDC surveillance counts. |
| Dissolvable tobacco products | Tobacco-containing noncombusted oral product; grouped with other oral nicotine products only for FDA/CDC surveillance replication. |
| Heated tobacco products | Tobacco-containing heated aerosol product; not classified as combusted in the scientific taxonomy. |
| Hookah or waterpipe tobacco | Tobacco-containing combusted inhaled product as worded in NYTS. |
| Pipe tobacco | Tobacco-containing combusted inhaled product as worded in NYTS. |
| Bidis | Tobacco-containing combusted inhaled product. |
| Nicotine pouches | Non-tobacco oral nicotine product by questionnaire wording. |
| E-cigarettes | Non-tobacco electronic aerosol product; current-use item does not by itself confirm nicotine-containing e-liquid. |
| Other oral nicotine products | Questionnaire-defined oral nicotine construct; content/examples can be heterogeneous, so tobacco content is treated as indeterminate. |

## Manuscript-Ready Wording

The manuscript should distinguish three parallel layers. First, product-specific NYTS measures should be described using the questionnaire-defined product name. Second, scientific composites should be based on tobacco content and combustion/delivery: tobacco-containing products, combusted tobacco products, noncombusted tobacco products, non-tobacco products, confirmed non-tobacco nicotine products, oral products, and noncombusted aerosol products. Third, FDA/CDC composites should be reported as statutory-surveillance or benchmark composites, not as the source of scientific classification.

A concise phrasing for the methods section is:

> We classified harmonized NYTS product constructs using a scientific taxonomy defined by tobacco content and combustion/delivery. Combusted tobacco products included cigarettes, cigars, hookah or waterpipe tobacco, pipe tobacco, and bidis. Noncombusted tobacco products included smokeless tobacco, snus, dissolvable tobacco products, and heated tobacco products. Nicotine pouches were classified as non-tobacco oral nicotine products. E-cigarettes were classified as non-tobacco electronic aerosol products; they were not described as confirmed nicotine-containing products unless the underlying questionnaire item specifically established nicotine content. The broad other-oral-nicotine construct was retained as content-indeterminate. FDA/CDC tobacco-product composites were used separately for surveillance comparability and benchmark validation.

## Output Files

- `figures/nyts_scientific_product_taxonomy.csv`
- `figures/nyts_scientific_taxonomy_indicator_trends.csv`
- `figures/nyts_scientific_taxonomy_indicators_2025.csv`

Generated by `150-scientific-product-taxonomy.r` from `nyts_1999_2025_crosssection.rds` and `figures/nyts_scientific_product_taxonomy.csv`.
