# Comparison with IPUMS NYTS: Scope, Extension, and Original Contribution

## Rationale

IPUMS NYTS is the most direct prior harmonization benchmark for this project. The IPUMS release combined the available public-use National Youth Tobacco Survey microdata into a single harmonized file spanning 1999-2014, with variables renamed and coded consistently across survey years and with codebook documentation of comparability issues. That contribution established the feasibility and value of harmonizing NYTS as a repeated cross-section. The present project is therefore not original simply because it harmonizes NYTS data; its original contribution is that it extends the harmonized design beyond the IPUMS endpoint and adapts the analytical file to the contemporary nicotine product system.

The comparison below treats IPUMS NYTS as a documented external reference rather than as a reprocessed input dataset. This is appropriate because the aim is to define the incremental contribution of the present harmonization pipeline: temporal coverage, product coverage, analytical constructs, and auditability.

Comparability is a separate interpretive constraint. Extending the file through 2025 does not mean that every adjacent survey wave should be interpreted as perfectly comparable. In particular, CDC documented a 2019 shift to electronic administration and cautioned that 2021 COVID-era online administration prevents direct comparison with previous NYTS years.

## Direct Scope Comparison

| Dimension | IPUMS NYTS | Present harmonized NYTS file | Original contribution |
| --- | --- | --- | --- |
| Survey coverage | Single harmonized file spanning 1999-2014. | 21 survey waves: 1999, 2000, 2002, 2004, 2006, 2009, 2011, 2012, 2013, 2014, 2015, 2016, 2017, 2018, 2019, 2020, 2021, 2022, 2023, 2024, 2025. | The project covers the IPUMS period and adds the contemporary NYTS period, with documented method breaks flagged separately. |
| Respondent records in the present file | Not recalculated here; the present comparison uses IPUMS documentation as the external scope reference. | 472,882 records and 109 columns. | The post-IPUMS period is large enough to support contemporary trend analyses, interpreted within methodological eras rather than as an uninterrupted adjacent-wave series. |
| Temporal extension beyond IPUMS NYTS | None beyond 2014 in Version 1.0. | 11 additional public-use survey waves after 2014: 2015, 2016, 2017, 2018, 2019, 2020, 2021, 2022, 2023, 2024, 2025; 234,260 records (49.5% of the present file). | The extension covers the main period in which e-cigarettes, heated tobacco, nicotine pouches, and other oral nicotine became central surveillance categories. |
| Analytical endpoint | Available public-use microdata as of September 2016. | Extends the repeated cross-section through 2025. | The endpoint aligns the harmonized file with the latest local public-use data available in this project. |
| Harmonization target | General all-variable harmonization with consistent names and codes across the 1999-2014 public-use files. | 109 harmonized analytical columns, including product-use constructs, survey design variables, respondent variables, and synthetic indicators. | The file is optimized for article-ready surveillance analyses rather than only data dissemination. |
| Contemporary nicotine products | Captures only products present in questionnaires through 2014, including early e-cigarette measures. | Retains e-cigarette measures through 2025 and adds post-2014 constructs for heated tobacco products, nicotine pouches, and other oral nicotine products. | The product system is not frozen at the cigarette-centered 1999-2014 instrument. |
| Audit trail | Codebook-level comparability documentation. | 8 machine-readable audit artifacts are present, including source inventories, value labels, crosswalks, yearly logs, downgrade logs, and a final column dictionary. | Harmonization decisions can be inspected, versioned, and rerun from metadata. |

The key difference is temporal. IPUMS NYTS stops at 2014, whereas the present repeated cross-section runs from 1999 through 2025 and includes 11 additional public-use NYTS waves after the IPUMS endpoint. These post-2014 waves contribute 234,260 records, or 49.5% of the present analytical file. The extension is not a marginal update: it adds the period in which youth nicotine surveillance shifted from a cigarette-centered product landscape toward e-cigarettes, heated tobacco products, nicotine pouches, and other oral nicotine products. The added years should be interpreted with explicit attention to documented administration breaks.

## Methodological Era Breaks

The long-run series is therefore best used as a harmonized repeated cross-section with marked eras, not as a single uninterrupted trend line. The two most important administration breaks for manuscript interpretation are:

| Break year | Break | Interpretive implication | Source | DOI |
| --- | --- | --- | --- | --- |
| 2019 | 2019 electronic administration | NYTS changed from paper-and-pencil administration to electronic in-school data collection; CDC noted that changes to mode, preambles, and product images could affect estimates. | CDC MMWR Surveillance Summaries 2019;68(12) | https://doi.org/10.15585/mmwr.ss6812a1 |
| 2021 | 2021 COVID-era administration | NYTS was administered online during emergency COVID-19 protocols, with students participating at school, at home, or elsewhere; CDC cautioned that 2021 results cannot be compared with previous NYTS survey results. | CDC MMWR Surveillance Summaries 2022;71(5) | https://doi.org/10.15585/mmwr.ss7105a1 |

## Product-System Extension

A 2014 endpoint necessarily limits the observable product system. In the present file, the number and composition of product-level current-use indicators differ sharply between the IPUMS endpoint year and the 2025 endpoint:

| Endpoint | Number of product indicators | Available product-level current-use indicators |
| --- | --- | --- |
| 2014 endpoint | 4 | Cigarettes, Cigars, E-cigarettes, Smokeless tobacco |
| 2025 endpoint | 11 | Cigarettes, Cigars, E-cigarettes, Smokeless tobacco, Snus, Nicotine pouches, Other oral nicotine, Heated tobacco products, Hookah, Pipe tobacco, Bidis |

This change is substantively important. In 2014, the harmonized current-use system available in the present file is still dominated by legacy tobacco products plus early e-cigarette measurement. By 2025, the analytical file contains current-use indicators for a broader product system that includes newer noncombustible and oral nicotine categories. This allows article-level analyses to examine whether declines in cigarette smoking coincided with substitution, diversification, or concentration across other nicotine products.

The main contemporary constructs added or extended beyond the IPUMS endpoint are:

| Product construct | First available year | Last available year | Number of final columns | Measures represented |
| --- | --- | --- | --- | --- |
| E-cigarettes | 2011 | 2025 | 8 | Age at First Use; Current Use; Ever Use; Frequency-Days Index; Lifetime Frequency; Past-30-Day Frequency |
| Heated tobacco products | 2019 | 2025 | 5 | Current Use; Ever Use; Frequency-Days Index; Past-30-Day Frequency |
| Nicotine pouches | 2021 | 2025 | 5 | Current Use; Ever Use; Frequency-Days Index; Past-30-Day Frequency |
| Other oral nicotine | 2023 | 2025 | 5 | Current Use; Ever Use; Frequency-Days Index; Past-30-Day Frequency |

E-cigarettes illustrate the value of the extension most clearly. IPUMS includes only the earliest NYTS e-cigarette years available by 2014, before later high-prevalence electronic-administration-era waves could be observed. The present file carries e-cigarette constructs through 2025 and adds frequency-days and current-use indicators that support prevalence, daily-use, intensity, and multi-product analyses. Heated tobacco products, nicotine pouches, and other oral nicotine products are necessarily absent from a 1999-2014 harmonized endpoint because their NYTS measurement occurs later; in the present file they become explicit harmonized constructs rather than residual or unclassified categories.

## Auditability and Reproducibility

The present contribution is also procedural. IPUMS provides a harmonized file and codebook-level comparability documentation. The present workflow instead exposes harmonization decisions as machine-readable intermediate artifacts. The reproducibility layer includes source-variable inventories, recovered value labels, candidate concept assignments, versioned variable and value crosswalks, yearly harmonization logs, source-variable downgrade logs, and a final column dictionary. These artifacts make the construction of each analytical column inspectable and rerunnable.

| Audit artifact | Repository file | Present |
| --- | --- | --- |
| source variable inventory | metadata/nyts_variable_metadata.csv | yes |
| value-label inventory | metadata/nyts_value_labels.csv | yes |
| candidate concept table | metadata/nyts_candidate_variables.csv | yes |
| versioned variable crosswalk | metadata/harmonization/v0.1.0/variable_crosswalk.csv | yes |
| versioned value crosswalk | metadata/harmonization/v0.1.0/value_crosswalk.csv | yes |
| yearly harmonization log | metadata/nyts_harmonized_yearly_log.csv | yes |
| source-variable downgrade log | metadata/nyts_harmonized_downgrade_log.csv | yes |
| final column dictionary | metadata/nyts_final_column_dictionary.csv | yes |

This audit layer matters because later NYTS instruments often contain multiple variables that can appear related to the same construct. For example, product-use items coexist with warning-label, access, advertising, flavor, brand, school-property, and secondhand-exposure modules. The pipeline therefore includes a downgrade log that records which candidate source variables were not selected for a concept-year and why. This design reduces the risk that context-module variables are inadvertently treated as direct product-use measures, while preserving a record that allows future revisions.

## Quantitative Summary of the Incremental Contribution

| Metric | Value |
| --- | --- |
| IPUMS reference waves | 10 |
| Present-file waves | 21 |
| Additional post-2014 waves | 11 |
| Records in IPUMS-period years within present file | 238,622 |
| Records in post-IPUMS years within present file | 234,260 |
| Final columns | 109 |
| Selected source-variable-year mappings | 10,338 |
| Value-level crosswalk rows | 56,963 |
| Candidate core product concepts | 48 |

The empirical contribution is therefore twofold. First, the project preserves the IPUMS-era repeated cross-section and extends it with 234,260 respondent records from 11 post-2014 survey waves. Second, it creates an article-oriented analytical structure with 109 final columns and explicit synthetic indicators for current use, frequency-days, product families, any tobacco product use, non-tobacco nicotine use, and FDA/CDC-style aggregate measures.

## Interpretation for the Present Study

The comparison with IPUMS clarifies the originality claim. IPUMS NYTS should be cited as the foundational harmonized NYTS resource for 1999-2014. The present project builds on that methodological precedent but contributes a different analytical object: a reproducible harmonized repeated cross-section through 2025, designed to study contemporary youth tobacco and nicotine product use across marked methodological eras. The added years are precisely the years in which the substantive research question changed. A file ending in 2014 can describe long-run cigarette, cigar, smokeless, hookah, and early e-cigarette patterns; it cannot evaluate the later e-cigarette peak, the 2020s decline, or the entry of nicotine pouches and other oral nicotine products into youth surveillance.

The appropriate originality statement is therefore: IPUMS NYTS harmonized the available 1999-2014 public-use microdata; the present project extends harmonization through 2025, adds contemporary nicotine product constructs, and documents the harmonization process with machine-readable audit trails. This makes the present file suitable for analyses of the post-2014 nicotine product system while remaining anchored to the earlier NYTS repeated cross-section.

## Source Notes

- IPUMS NYTS project page, accessed 2026-08-28: https://www.ipums.org/projects/ipums-nyts
- CDC historical NYTS data and documentation page, accessed 2026-08-28: https://www.cdc.gov/tobacco/about-data/surveys/historical-nyts-data-and-documentation.html
- FDA annual NYTS results page, accessed 2026-08-28: https://www.fda.gov/tobacco-products/youth-and-tobacco/results-annual-national-youth-tobacco-survey-nyts
- CDC 2019 NYTS MMWR Surveillance Summary: https://doi.org/10.15585/mmwr.ss6812a1
- CDC 2021 NYTS MMWR Surveillance Summary: https://doi.org/10.15585/mmwr.ss7105a1

Generated by `100-ipums-nyts-comparison.r` from `nyts_1999_2025_crosssection.rds` and local metadata.
