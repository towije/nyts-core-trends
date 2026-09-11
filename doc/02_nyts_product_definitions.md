# Product Definitions in the Harmonized NYTS Repeated Cross-Section, 1999-2025

## Purpose and Scope

This document describes the tobacco and nicotine product categories represented in the harmonized National Youth Tobacco Survey (NYTS) repeated cross-section for 1999-2025. It is intended as a methods appendix for scientific reporting. The descriptions are based on the source questionnaire labels retained in the harmonization logs and on the final harmonized column dictionary.

The harmonized file treats each product as a questionnaire-defined construct rather than as a fixed regulatory or commercial category. This distinction is important because NYTS wording changed over time as the tobacco and nicotine product market changed. Some products were measured continuously across the series, whereas others appeared only after they became relevant to youth surveillance.

The principal harmonized measures are lifetime ever use, binary current use, age at first use, past-30-day frequency, lifetime frequency, and quantity used per use day. Not every measure is available for every product or year.

## General Harmonization Rules

Product definitions were inferred from the wording of source variables selected into the harmonized analytical file. Most source items asked about one of three behaviors:

- ever use, usually phrased as ever having tried or used a product;
- current use, either as a direct binary recode or as use on one or more days in the past 30 days;
- past-30-day use frequency, usually phrased as the number of days used during the past 30 days;
- age at first use or intensity among users, where available.

Minor wording differences were treated as equivalent when the product category and behavioral construct were stable. For example, "tried" and "used" were harmonized for lifetime ever-use constructs, and abbreviated labels in older codebooks were interpreted in the context of their full product wording.

When item wording changed in a way that could affect interpretation, the change is noted below. These notes should be considered when estimating long-run trends or comparing prevalence across periods.

## Product Coverage

| Product category | Harmonized identifier | Available years in final file | Main measures available |
|---|---|---:|---|
| Any tobacco product | `any_tobacco` | 2015-2025 | ever use, past-30-day frequency |
| Bidis | `bidis` | 1999-2014, 2021-2025 | ever use, past-30-day frequency |
| Cigars, cigarillos, or little cigars | `cigar` | 1999-2025 | ever use, age at first use, past-30-day frequency, quantity per use day |
| Cigarettes | `cigarette` | 1999-2025 | ever use, age at first use, past-30-day frequency, quantity per use day |
| Dissolvable tobacco products | `dissolvable` | 2011-2014, 2020-2022 | ever use, past-30-day frequency |
| E-cigarettes | `e_cigarette` | 2011-2025 | ever use, age at first use, lifetime frequency, past-30-day frequency |
| Heated tobacco products | `heated_tobacco` | 2019-2025 | ever use, past-30-day frequency |
| Hookah or waterpipe tobacco | `hookah` | 2011-2014, 2016-2025 | ever use, age at first use, past-30-day frequency |
| Nicotine pouches | `nicotine_pouch` | 2021-2025 | ever use, past-30-day frequency |
| Oral nicotine products | `oral_nicotine` | 2023-2025 | ever use, past-30-day frequency |
| Pipe tobacco | `pipe` | 1999-2013, 2015-2018, 2020-2025 | ever use, binary current use, past-30-day frequency |
| Smokeless tobacco | `smokeless` | 1999-2025 | ever use, age at first use, past-30-day frequency |
| Snus | `snus` | 2011-2014, 2020-2025 | ever use, past-30-day frequency |

## Product-Specific Definitions and Wording Changes

### Cigarettes

The cigarette category refers to conventional combustible cigarettes. Across the series, lifetime items were generally worded as having tried cigarette smoking or having smoked a cigarette, often with the threshold "even one or two puffs." Age-at-first-use items also changed slightly: older labels refer to the age when the respondent first smoked a whole cigarette, whereas later labels ask when the respondent first tried cigarette smoking or first smoked a cigarette, even one or two puffs.

This creates a potential definitional discontinuity. The "whole cigarette" wording is narrower than "even one or two puffs" and may undercount very limited experimentation relative to later wording. Past-30-day frequency items are more stable, asking on how many days the respondent smoked cigarettes during the past 30 days. Quantity items ask how many cigarettes were smoked per day on smoking days; later questionnaires sometimes add the clarification that a pack usually has 20 cigarettes.

The harmonized file contains both `cigarette__ever_use__unspecified` and `cigarette__ever_use__lifetime` because the source materials distinguish older or derived ever-smoking variables from directly worded lifetime items in some years. Analyses should avoid combining these two columns mechanically without a documented rule.

### Cigars, Cigarillos, and Little Cigars

The cigar category combines cigars, cigarillos, and little cigars. Earlier labels use abbreviated wording such as "smkg cigars, cigarillos, or little cigars"; later labels ask whether the respondent ever smoked, or tried smoking, a cigar, cigarillo, or little cigar. Several waves include brand examples, such as Black and Mild, Swisher Sweets, Dutch Masters, White Owl, Phillies Blunts, Garcia y Vega, or Cheyenne.

The main definitional issue is that brand examples changed across years. The core product wording remained broad, but brand examples may have affected recognition among youth respondents. Later wording also shifts from "tried smoking" to "smoked" while retaining the low threshold "even one or two puffs." Past-30-day frequency and quantity-per-day items are otherwise consistent in targeting cigars, cigarillos, or little cigars as a combined category.

### Smokeless Tobacco

The smokeless category refers to chewing tobacco, snuff, or dip. Older labels abbreviate the category as "chew tobacco, snuff, or dip"; later wording asks about chewing tobacco, snuff, or dip, sometimes listing examples such as Redman, Levi Garrett, Beechnut, Skoal, Skoal Bandits, Copenhagen, Grizzly, or Longhorn.

This category is relatively stable as a traditional smokeless tobacco construct. The main definitional variation is the changing set of brand examples and the later explicit threshold "even just a small amount." That threshold may make clear that very limited use should count as ever use. Beginning in 2015, the final file also includes age at first use for this category.

### Pipe Tobacco

The pipe category refers to smoking tobacco in a pipe, explicitly excluding hookah or waterpipe wording in later questionnaires. Ever-use items ask whether respondents ever tried or smoked pipes filled with tobacco, and past-30-day frequency items ask on how many days they smoked pipes filled with tobacco.

The wording is narrow and combustible-specific. It should not be interpreted as including hookah, waterpipe, e-cigarette, or other vaporized products. The harmonized file also retains a derived current-use recode, `pipe__current_use__past_30_day`, in years where the public-use file provides a binary indicator for smoking pipe tobacco on one or more of the past 30 days. Current-use and multi-product analyses can use this binary source when available, while frequency and daily-use analyses should rely only on true day-frequency items.

### Bidis

The bidis category captures smoking bidis. Some older labels combine bidis with kreteks in ever-use wording, whereas later retained labels ask specifically about having smoked bidis, even just one time. Past-30-day items ask on how many days respondents smoked bidis.

The main comparability concern is that early ever-use wording may include kreteks, while later wording is narrower. The past-30-day construct is more consistently bidi-specific in the retained labels. The category is available in early waves and reappears in 2021-2025; the gap should be treated as non-availability in the final file.

### Hookah or Waterpipe Tobacco

The hookah category refers to smoking tobacco in a hookah or waterpipe. Ever-use items ask whether respondents ever tried smoking tobacco in a hookah or waterpipe, or whether they ever smoked tobacco in a hookah or waterpipe, usually with the threshold "even one or two puffs." Past-30-day items ask on how many days respondents smoked tobacco in a hookah or waterpipe.

The phrase "tobacco in a hookah or waterpipe" is important. The harmonized category is tobacco-specific and should not be generalized to non-tobacco waterpipe use. Wording changes from "tried smoking" to "smoked" are unlikely to be large definitional shifts because both are paired with a very low use threshold.

### E-Cigarettes

The e-cigarette category includes electronic cigarettes and e-cigarettes. Early labels refer to "electronic cigarettes" and sometimes include an example such as Ruyan. Later wording uses "electronic cigarette or e-cigarette" and then simply "e-cigarette." Measures include lifetime ever use, age at first use, lifetime frequency, and past-30-day use frequency.

This category has important wording evolution. Early product recognition was supported by older terminology and examples; later years reflect the more common term "e-cigarette." The harmonized past-30-day use measure begins in 2014, while lifetime ever-use information begins in 2011. Beginning in later years, the questionnaire also uses "vaped" wording in some substance-specific items. In the final harmonized file, one retained construct, `e_cigarette__ever_use__past_30_day`, comes from a vaping-substance item asking about substances vaped during the past 30 days and ever vaped even once. This construct is not equivalent to the main lifetime ever-use or past-30-day frequency measures and should be analyzed separately.

For scientific taxonomy, e-cigarettes are classified as non-tobacco electronic aerosol products. The product-level current-use construct should not be described as confirmed nicotine-containing e-cigarette use unless the underlying questionnaire item explicitly identifies nicotine-containing vaping.

### Dissolvable Tobacco Products

The dissolvable category refers to dissolvable tobacco products. Earlier labels include examples such as Ariva. Later labels include examples such as Ariva, Stonewall, Camel Orbs, Camel Sticks, Marlboro Sticks, or Camel Strips, and still later labels ask generally whether respondents ever used dissolvable tobacco products. Past-30-day frequency is available only in 2021 and 2022 in the final file.

The category is product-form specific, not a general oral nicotine category. Because examples changed across years and the product class was niche, recognition may vary by wave. It should not be combined with nicotine pouches or oral nicotine products unless the analysis explicitly defines a broader non-combustible oral product construct.

### Snus

The snus category refers to snus products. Some labels give examples such as Camel, Marlboro, or General Snus. Later labels ask whether respondents ever used snus, even just one time, and past-30-day items ask on how many days they used snus.

The construct is distinct from the broader smokeless category in the harmonized file. However, snus may also be understood by respondents as a type of smokeless tobacco. Analysts should therefore avoid summing `smokeless` and `snus` as mutually exclusive categories unless the source questionnaire design and response structure for the target years support that interpretation.

### Heated Tobacco Products

The heated tobacco category refers to products described in the questionnaire as "heated tobacco products." It appears from 2019 through 2025. Ever-use items ask whether respondents ever tried or used a heated tobacco product, even just one time; past-30-day items ask on how many days they used a heated tobacco product.

The main wording change is the shift from "tried" in early retained wording to "used" in later wording. Both forms indicate a lifetime ever-use construct. The quoted phrase "heated tobacco product" appears in some labels, reflecting that this was a newer product category and may have required explicit terminology for respondents.

For scientific taxonomy, heated tobacco products are tobacco-containing but noncombusted. They should not be included in combusted-tobacco composites, although they remain part of the FDA/CDC surveillance product universe.

### Nicotine Pouches

The nicotine pouch category appears from 2021 through 2025. Ever-use items ask whether respondents ever used a nicotine pouch, even just one time, and past-30-day items ask on how many days they used a nicotine pouch.

The wording is stable across the available period. The category is narrower than the later `oral_nicotine` construct and should not be assumed to include all oral nicotine products. It also should not be treated as a tobacco product in a strict product-content sense without considering the questionnaire wording and the analytic definition being used.

### Oral Nicotine Products

The oral nicotine category appears from 2023 through 2025. Ever-use items ask whether respondents ever used any oral nicotine products, even just one time, and past-30-day items ask on how many days they used oral nicotine products.

This category is broader than nicotine pouches and may include multiple oral nicotine product forms depending on the questionnaire context. Because it enters after the nicotine pouch category, it should not be used as a direct continuation of `nicotine_pouch`. If an analysis combines these variables, the combined construct should be described as broader oral nicotine use and should acknowledge the change in scope beginning in 2023.

For scientific taxonomy, this broad construct is treated as content-indeterminate rather than forced into either a tobacco-containing or non-tobacco category. The questionnaire wording identifies oral nicotine products, but examples and respondent interpretation can be heterogeneous.

### Any Tobacco Product

The any-tobacco category is a composite questionnaire construct rather than a single product. In 2015-2020, retained ever-use items are based on multi-select questions asking which tobacco products respondents had ever tried or used. In 2021-2025, the final file retains past-30-day items asking on how many days respondents used any tobacco product(s).

This construct is especially sensitive to the set of products listed in a given questionnaire year. As new products entered the instrument, the scope of "any tobacco product" changed. It should therefore be interpreted as "any tobacco product as operationalized in that survey year," not as a fixed product universe.

One 2015 source label classified during candidate identification referred to breathing smoke from someone smoking tobacco products in a public place. The annual downgrade procedure selected the direct "use any tobacco product(s)" item for the 2015 past-30-day harmonized output, but this mismatch should remain visible as an audit note when using the any-tobacco construct.

## Cross-Product Interpretation Notes

Several categories are not mutually exclusive. For example, snus can be conceptually related to smokeless tobacco, nicotine pouches and oral nicotine overlap in product form, and "any tobacco" is a composite measure. Product-specific prevalence estimates should therefore be interpreted as separate questionnaire constructs unless the analysis explicitly defines a mutually exclusive hierarchy.

Availability gaps are structural. A missing harmonized value in a year where a product was not measured does not indicate non-use. Trend analyses should restrict each product to years in which the relevant construct is available or should model non-availability explicitly.

Finally, wording changes are smallest for past-30-day frequency items that ask directly about number of days used. They are larger for lifetime ever-use constructs, where examples, low-use thresholds, and product terminology changed over time.

## Oral-Product Overlap and Recommended Analytic Classifications

The oral-product categories require special handling in multi-product analyses. The source labels show that `smokeless`, `snus`, `dissolvable`, `nicotine_pouch`, and `oral_nicotine` are measured as separate questionnaire constructs, but the constructs are not guaranteed to be mutually exclusive. This is especially important for product-count outcomes because a respondent can be counted in more than one oral-product category when one item captures a broad construct and another captures a narrower product form.

The main overlap risks are:

- `smokeless` refers to chewing tobacco, snuff, or dip, while `snus` is measured separately. Although the harmonized file treats these as distinct questionnaire constructs, snus may be understood as related to smokeless tobacco by respondents or analysts.
- `dissolvable` refers to dissolvable tobacco products and should not be treated as equivalent to nicotine pouches or general oral nicotine products.
- `nicotine_pouch` is a narrow product-form construct available from 2021 onward.
- `oral_nicotine` is a broader construct available from 2023 onward and may overlap with nicotine pouches, snus, dissolvables, or other oral nicotine product forms depending on respondent interpretation and questionnaire context.

For product-specific harmonized reporting, analyses may retain the questionnaire-defined constructs separately. Under this classification, product-specific prevalence can be reported for `smokeless`, `snus`, `dissolvable`, `nicotine_pouch`, and `oral_nicotine`, with clear language that these are not mutually exclusive surveillance categories. The composite `any_tobacco` construct should remain excluded from product-count analyses because it is not a product-specific measure.

For comparability with published FDA/CDC surveillance statistics, the product count should instead follow the official 10-category construction: e-cigarettes, nicotine pouches, cigarettes, cigars, smokeless tobacco, other oral nicotine products, heated tobacco products, hookahs, pipe tobacco, and bidis. In this construction, `snus` is included within smokeless tobacco, and `dissolvable` is included within other oral nicotine products when the dissolvable construct is available. This distinction matters because the separate harmonized `dissolvable` construct is not available at the 2025 endpoint, while the broader FDA/CDC oral category is available through the contemporary oral nicotine item.

For academic analyses that require a more conservative multi-product count, oral products should be grouped into a mutually cautious product-family classification. A recommended current-use family indicator is:

`oral_family_current = smokeless_current OR snus_current OR dissolvable_current OR nicotine_pouch_current OR oral_nicotine_current`

Under this classification, the oral family contributes at most one product-family count to a multi-product outcome. This reduces the risk that overlap between broad and narrow oral-product constructs mechanically inflates the estimated number of products used. If a more detailed decomposition is needed for 2023 onward, an auxiliary indicator can be constructed:

`other_oral_nicotine_current = oral_nicotine_current AND NOT smokeless_current AND NOT snus_current AND NOT dissolvable_current AND NOT nicotine_pouch_current`

This auxiliary variable should be interpreted cautiously. It identifies respondents reporting current oral nicotine use without current use of the other measured oral product forms, but it does not prove that the product used was a distinct commercial category. It is best treated as a residual questionnaire-defined category.

Multi-product analyses should therefore present, at minimum, a sensitivity comparison between the questionnaire-defined product count and the mutually cautious product-family count. If results differ materially, the product-family count should be preferred for substantive interpretation of co-use intensity, while the questionnaire-defined count can be retained for comparability and descriptive surveillance context.

The final analytic file includes the following derived current-use fields:

- `academic__oral_family_current_use__past_30_day`: any current use of smokeless tobacco, snus, dissolvable tobacco products, nicotine pouches, or oral nicotine products.
- `academic__other_oral_nicotine_current_use__past_30_day`: current oral nicotine use without current use of the other measured oral product forms; available only from 2023 onward.
- `academic__mutually_cautious_product_count__past_30_day`: count of current product families, with the oral family contributing at most one count.
- `academic__mutually_cautious_product_families_available__past_30_day`: number of product families available for the mutually cautious count in that survey year.
- `academic__any_tobacco_containing_product_current_use__past_30_day`: any current use of measured tobacco-containing products, excluding e-cigarettes, nicotine pouches, and broad content-indeterminate oral nicotine products.
- `academic__any_combusted_tobacco_product_current_use__past_30_day`: any current use of cigarettes, cigars, hookah or waterpipe tobacco, pipe tobacco, or bidis.
- `academic__any_noncombusted_tobacco_product_current_use__past_30_day`: any current use of smokeless tobacco, snus, dissolvable tobacco products, or heated tobacco products.
- `academic__any_non_tobacco_confirmed_nicotine_product_current_use__past_30_day`: any current use of non-tobacco products whose nicotine content is confirmed by the questionnaire product wording; currently nicotine pouches.
- `academic__any_non_tobacco_product_current_use__past_30_day`: any current use of measured non-tobacco products, including e-cigarettes and nicotine pouches, without implying confirmed nicotine content for e-cigarette current use.
- `academic__any_content_indeterminate_oral_nicotine_product_current_use__past_30_day`: any current use of the broad oral nicotine construct whose tobacco content is treated as indeterminate.
- `academic__any_oral_product_current_use__past_30_day`: any current use of measured oral products, regardless of tobacco-content certainty.
- `academic__any_inhaled_noncombusted_aerosol_product_current_use__past_30_day`: any current use of e-cigarettes or heated tobacco products.
- `synthetic__any_tobacco_product_current_use__past_30_day`: legacy alias for the strict tobacco-containing product composite.
- `synthetic__any_non_tobacco_nicotine_product_current_use__past_30_day`: backward-compatible composite for confirmed non-tobacco nicotine products plus content-indeterminate oral nicotine products; e-cigarettes are excluded unless a nicotine-specific e-cigarette construct is added.
- `synthetic__fda_cdc_smokeless_tobacco_current_use__past_30_day`: FDA/CDC smokeless tobacco category, combining smokeless tobacco and snus.
- `synthetic__fda_cdc_other_oral_nicotine_current_use__past_30_day`: FDA/CDC other oral nicotine products category, combining broad oral nicotine products and dissolvable tobacco products where available.
- `synthetic__any_fda_cdc_tobacco_product_current_use__past_30_day`: any current use across the exact FDA/CDC benchmark product universe.
- `synthetic__fda_cdc_product_count__past_30_day`: count of the exact FDA/CDC 10-category surveillance product universe.
- `synthetic__fda_cdc_products_available__past_30_day`: number of FDA/CDC surveillance categories available in the respondent's survey year.
- `synthetic__fda_cdc_multiple_product_current_use__past_30_day`: use of two or more exact FDA/CDC surveillance categories.

The final analytic file includes product-specific current-use fields named `synthetic__PRODUCT_current_use__past_30_day`, where `PRODUCT` is one of `cigarette`, `cigar`, `e_cigarette`, `smokeless`, `snus`, `dissolvable`, `nicotine_pouch`, `oral_nicotine`, `heated_tobacco`, `hookah`, `pipe`, or `bidis`. Where a day-frequency item is available, current use is defined as 1-30 days of use in the past 30 days. Where only a binary current-use recode is available, such as some pipe tobacco years, the binary source contributes to current-use and product-count indicators.

The final analytic file also includes product-specific frequency indices named `synthetic__PRODUCT_use_frequency_days__past_30_day` for the same product set. These numeric fields express past-30-day frequency as estimated days of use. Exact day responses are retained as their numeric value; categorical ranges are converted to midpoints: `1_or_2_days` = 1.5, `3_5_days` or `3_to_5_days` = 4, `3_to_9_days` = 6, `6_9_days` or `6_to_9_days` = 7.5, `10_19_days` or `10_to_19_days` = 14.5, `20_29_days` or `20_to_29_days` = 24.5, and `all_30_days` = 30. In years where a product-specific past-30-day frequency construct is available, missing or non-current source values are coded as 0 to match the current-use logic used in the multi-product analyses. In years where the product frequency construct is not available, the frequency index is structurally missing.

The [common-scale mean-days sensitivity](10_common_scale_frequency_sensitivity.md), generated by script `170-common-scale-frequency-sensitivity.r`, maps exact responses onto fixed historical bands before midpoint assignment. It retains seven bands for most products and uses a six-band scale for bidis, combining 3-5 and 6-9 days throughout to accommodate its broader retained historical category. Primary frequency indices remain unchanged. Mean use-days per respondent describe product-use frequency, not nicotine dose, toxicant exposure, dependence or health burden.

The harmonized current-use recoding rule for exact numeric frequency variables is intentionally simple: values from 1 through 30 are current use, value 30 is daily use, and value 0 is non-current use. A 2025 FDA benchmark check confirmed that this rule reproduces the official headline current-use, multiple-product, and daily-use estimates to published precision; for all official 2025 current-use metrics with published confidence intervals, the local complex-survey estimate falls inside the official 95% confidence interval. The scientific taxonomy table is exported as `figures/nyts_scientific_product_taxonomy.csv`.

## Source Artefacts Used

The product descriptions above were derived from:

- `data/intermediate/nyts_YEAR_harmonized_variable_log.csv`, especially `source_label`, `product_primary`, `measure`, `time_frame`, and `output_name`;
- `metadata/nyts_final_column_dictionary.csv`, for final-file availability and retained harmonized columns;
- `metadata/nyts_harmonized_downgrade_log.csv`, for source-variable selection notes where multiple variables mapped to the same concept-year.
