# Construction of a Harmonized NYTS Repeated Cross-Section, 1999-2025

## Overview

This document describes the reproducible data-processing workflow used to construct a harmonized repeated cross-sectional dataset from the National Youth Tobacco Survey (NYTS) public-use files for 1999-2025. The source material consists of annual SAS datasets, SAS format catalogues or equivalent format definitions, and accompanying PDF codebooks. The aim of the workflow is to preserve the longitudinal comparability of core tobacco- and nicotine-related measures while allowing the questionnaire content to evolve as new products entered the market and the survey instrument expanded.

The final output is a pooled cross-sectional file containing harmonized respondent demographics, survey design variables, and selected product-use constructs. The workflow is intentionally metadata-driven: each transformation generates audit files that document file provenance, source variables, value labels, concept assignment, crosswalk decisions, selected source variables, and year-specific availability.

## Source Coverage

The workflow inventories all available NYTS year folders in the project directory. The available survey years are 1999, 2000, 2002, 2004, 2006, 2009, and 2011-2025. No public-use data folders were present in the working directory for 2001, 2003, 2005, 2007, 2008, or 2010, and these years are therefore not included in the final pooled dataset.

The final repeated cross-section contains 472,882 respondent records across 21 survey years. Each row is uniquely identified by `nyts_case_id`, which combines the survey year and the within-year row identifier.

## Step 1: File and Variable Inventory

Script: `010-structure.r`

The first stage performs a structural inventory of the raw survey archive. For each year folder, the script identifies SAS data files, SAS catalogues or format files, PDF codebooks, questionnaires, and methodology documentation. It then reads the SAS dataset headers without importing full data, extracting variable names, labels, storage classes, and variable ordering.

The inventory stage produces three core metadata files:

- `metadata/nyts_file_manifest.csv`, documenting discovered source files by year and file type.
- `metadata/nyts_variable_metadata.csv`, documenting source variables, labels, types, and ordering.
- `metadata/nyts_value_labels.csv`, initialized as the central value-label table and later populated from SAS catalogues, SAS format programs, and codebook extraction.

This stage also identifies survey design variables, such as weights, primary sampling units, strata, school identifiers, and respondent identifiers. These variables are retained separately from substantive questionnaire constructs because they are required for survey-weighted analysis but should not be treated as tobacco-related concepts.

## Step 2: SAS Data Extraction and Value-Label Recovery

Script: `020-extract-data.r`

The second stage imports the full annual SAS datasets and writes one raw RDS file per survey year to `data/raw/`. Character encoding is handled explicitly, with fallback attempts for Latin-1 and Windows-1252 encodings where required by older or non-standard files.

Where SAS format catalogues are available, the script uses them to recover value labels. For years where labels are supplied in SAS format programs rather than binary catalogues, the relevant format definitions are parsed and added to the central label table. This was necessary, for example, for the 2019 format program.

The extraction stage produces:

- `data/raw/nyts_YEAR_raw.rds`, one raw imported dataset per available survey year.
- `metadata/nyts_extraction_log.csv`, documenting extraction status, row counts, and file-level diagnostics.
- an updated `metadata/nyts_value_labels.csv`, containing recovered value labels.

At this point, the annual datasets remain structurally heterogeneous. No harmonization is applied during this stage; the objective is faithful extraction and complete metadata capture.

## Step 3: Codebook-Based Completion of Value Labels

Script: `025-fill-value-labels-from-codebooks.r`

For later survey years, especially 2021-2025, not all value labels were available through SAS catalogues or directly readable format files. To improve label coverage, the workflow extracts text from the PDF codebooks and parses value-label tables for those years. The extracted labels are normalized and merged into the central value-label table.

This stage writes:

- `metadata/codebook_text/nyts_2021_codebook.txt`
- `metadata/codebook_text/nyts_2022_codebook.txt`
- `metadata/codebook_text/nyts_2023_codebook.txt`
- `metadata/codebook_text/nyts_2024_codebook.txt`
- `metadata/codebook_text/nyts_2025_codebook.txt`
- `metadata/nyts_value_labels_2021_2025_codebook.csv`
- `metadata/nyts_value_label_coverage.csv`
- an updated `metadata/nyts_value_labels.csv`

The value-label coverage file is used as a quality-control artefact. It distinguishes true missing label definitions from cases where labels are not expected, such as continuous variables or identifiers.

## Step 4: Candidate Concept Identification

Script: `030-candidate-concepts.r`

The third analytical stage classifies source variables into candidate harmonization concepts. Rather than mechanically retaining only variables present in early survey waves, the classification accounts for the evolution of tobacco and nicotine markets. Products that appear only in later years, such as e-cigarettes, heated tobacco products, oral nicotine, or nicotine pouches, are retained as valid harmonization candidates when the questionnaire content supports them.

Each source variable is assigned metadata fields including:

- substantive domain;
- primary product;
- measure type;
- time frame;
- harmonized concept identifier;
- candidate priority;
- recode status.

The main concept identifier follows a structured naming convention:

`product__measure__time_frame`

Examples include:

- `cigarette__past_30_day_frequency__past_30_day`
- `pipe__current_use__past_30_day`
- `e_cigarette__ever_use__lifetime`
- `nicotine_pouch__past_30_day_frequency__past_30_day`
- `respondent__race_ethnicity`

Brand-related variables are classified but excluded from the harmonized analytical dataset, because brand-specific information was judged outside the scope of the present harmonization objective.

Published current-use recodes are retained when they are a defensible source for a product-year. For pipe tobacco, the derived `CPIPE` variable records whether a student smoked pipe tobacco on one or more of the past 30 days in several recent public-use files. The pipeline maps this source to `pipe__current_use__past_30_day` and uses it for current-use and multi-product estimates. Where a direct day-frequency item is also available, such as `QN87` in 2025, frequency and daily-use analyses continue to use the true day-frequency source.

This stage produces:

- `metadata/nyts_candidate_variables.csv`
- `metadata/nyts_candidate_concept_availability.csv`
- `metadata/nyts_product_measure_availability.csv`

These files provide the empirical basis for deciding which constructs are sufficiently meaningful and interpretable for harmonization.

## Step 5: Versioned Harmonization Crosswalk

Script: `040-build-harmonization-crosswalk.r`

The harmonization dictionary is stored as a versioned crosswalk under:

`metadata/harmonization/v0.1.0/`

The crosswalk separates variable-level mapping from value-level mapping. This distinction is important because a source variable may correspond to a harmonized concept even when its response categories require separate recoding or manual review.

The versioned harmonization directory contains:

- `concepts.csv`, listing harmonized concepts and their metadata.
- `variable_crosswalk.csv`, mapping source variables to harmonized concepts.
- `value_crosswalk.csv`, mapping raw response codes and labels to harmonized values.
- `concept_year_availability.csv`, documenting concept availability by year.
- `quality_checks.csv`, summarizing unresolved or review-required cases.
- `README.md`, documenting the crosswalk version.

The value harmonization rules are intentionally conservative. Standard missing-value codes, yes/no responses, sex, grade, age, and simple ordered frequency categories are harmonized automatically where labels support safe mapping. Ambiguous, product-specific, or non-standard response categories are marked for review rather than forced into potentially misleading common categories.

This design allows the harmonization dictionary to evolve while preserving versioned reproducibility. Future revisions can be stored as new versions without overwriting the assumptions used to build the current dataset.

## Step 6: Annual Harmonization and Source-Variable Downgrade

Script: `050-harmonize-yearly.r`

The fifth processing stage applies the versioned crosswalk to each raw annual dataset and creates one harmonized intermediate file per survey year in `data/intermediate/`.

For each year, the script:

1. reads the raw annual RDS file;
2. selects source variables included in the harmonization crosswalk;
3. excludes brand measures and low-priority open-text variables;
4. applies value-level harmonization where a value crosswalk is available;
5. writes an annual harmonized RDS file and a variable-level log.

An additional downgrade procedure is applied when several source variables in the same survey year map to the same harmonized concept. This situation frequently occurs because later NYTS instruments expanded a construct into multiple product-specific or module-specific components. To avoid proliferating suffixed columns in the analytical dataset, the script selects a single preferred source variable for each `concept_id × year`.

The downgrade algorithm prioritizes direct questionnaire items that best represent the narrow construct. For example, for past-30-day cigarette use, a direct item asking on how many days the respondent smoked cigarettes is preferred over related items about warning labels, advertising exposure, roll-your-own cigarettes, or school-property use. The algorithm also penalizes context, access, advertising, warning-label, brand, flavor, and other module-specific wording when these are not the target construct.

For demographic variables, the procedure applies special rules. Race and ethnicity preferentially use published single race/ethnicity recodes where available. Age, sex, and grade preferentially use direct questionnaire items rather than broad derived categories.

Survey design variables are assigned stable names such as:

- `design__weight`
- `design__psu`
- `design__stratum`
- `design__school_id`
- `design__student_id`

The annual harmonization stage writes:

- `data/intermediate/nyts_YEAR_harmonized.rds`
- `data/intermediate/nyts_YEAR_harmonized_variable_log.csv`
- `metadata/nyts_harmonized_yearly_log.csv`
- `metadata/nyts_harmonized_availability.csv`
- `metadata/nyts_harmonized_concept_year_counts.csv`
- `metadata/nyts_harmonized_downgrade_log.csv`

The downgrade log is a central audit file. It records source variables that were not selected, the selected alternative, and the rule-based reason for selection. After applying this procedure, no non-empty harmonized concept has more than one output column within any survey year.

A 2025 benchmark audit identified one important implementation risk in this stage: value-level mappings must be subset by the selected `year`, `raw_name`, and `concept_id`. If the raw-name filter is accidentally evaluated as a column-to-itself comparison, value labels from context modules, such as packaging warning-label frequency items, can leak into product-use frequency variables. The current script uses explicit local variables for this lookup, and the final-build stage now fails loudly if a past-30-day frequency field contains non-frequency values such as `never`, `rarely`, `sometimes`, or `always`.

## Step 7: Construction of the Final Pooled Cross-Section

Script: `060-build-final-crosssection.r`

The final stage combines the annual harmonized RDS files into a single repeated cross-sectional dataset. The script reads all files in `data/intermediate/`, constructs the union of all harmonized columns, fills year-specific unavailable variables with missing values, and orders columns into analytical groups:

1. technical identifiers;
2. survey design variables;
3. respondent demographics;
4. harmonized tobacco and nicotine product-use concepts;
5. academic and synthetic current-use indicators.

The final-build script also creates product-specific synthetic current-use flags named `synthetic__PRODUCT_current_use__past_30_day`. For products with day-frequency items, current use is defined as use on at least one of the past 30 days. For products with a defensible binary current-use recode, the binary source can contribute to current-use indicators and product counts. Numeric frequency indices named `synthetic__PRODUCT_use_frequency_days__past_30_day` preserve exact day responses where available and convert categorical ranges to midpoint day values.

Script `170-common-scale-frequency-sensitivity.r` adds a response-scale sensitivity after the primary frequency analysis. Original frequency responses are mapped onto fixed historical categories before common midpoint assignment, with product-specific handling of the wider bidi category. It preserves respondent denominators and current, 20+ day and daily classifications, exports paired mean-days differences and within-era changes, and generates [the common-scale sensitivity chapter](10_common_scale_frequency_sensitivity.md). Mean use-days per respondent are interpreted as product-use frequency.

In addition, the final stage constructs aggregate indicators used in downstream surveillance analyses:

- `academic__oral_family_current_use__past_30_day`
- `academic__other_oral_nicotine_current_use__past_30_day`
- `academic__mutually_cautious_product_count__past_30_day`
- `academic__mutually_cautious_product_families_available__past_30_day`
- `synthetic__any_tobacco_product_current_use__past_30_day`
- `synthetic__any_non_tobacco_nicotine_product_current_use__past_30_day`
- `synthetic__any_fda_cdc_tobacco_product_current_use__past_30_day`
- `synthetic__fda_cdc_product_count__past_30_day`
- `synthetic__fda_cdc_products_available__past_30_day`
- `synthetic__fda_cdc_multiple_product_current_use__past_30_day`

The final dataset is written to:

- `data/final/nyts_1999_2025_crosssection.rds`
- `data/final/nyts_1999_2025_crosssection.csv`

The RDS file is the preferred analytical format because it preserves R object structure and is substantially smaller than the CSV export. A gzip-compressed CSV export was attempted, but the local `data.table` installation lacked zlib support for compressed `fwrite()` output; therefore, an uncompressed CSV was written.

The final stage also writes:

- `metadata/nyts_final_year_summary.csv`
- `metadata/nyts_final_column_dictionary.csv`
- `metadata/nyts_final_column_year_availability.csv`
- `figures/nyts_scientific_product_taxonomy.csv`

These metadata and taxonomy files describe row counts by year, column-level completeness, the number of years in which each variable is available, year-specific non-missingness, and the scientific product classification used for derived indicators.

## Step 8: FDA 2025 Benchmark Check

Script: `095-fda-2025-benchmark.r`

The benchmark script compares selected 2025 estimates from the harmonized file with official FDA/CDC NYTS results and the peer-reviewed 2025 NYTS table of published 95% confidence intervals. It estimates the 10 FDA/CDC surveillance product categories, any combusted tobacco use, any FDA/CDC tobacco-product use, multiple-product use, and daily use among current e-cigarette and nicotine pouch users. The exact FDA/CDC multiple-product benchmark uses 10 surveillance categories: e-cigarettes, nicotine pouches, cigarettes, cigars, smokeless tobacco, other oral nicotine products, heated tobacco products, hookahs, pipe tobacco, and bidis. Snus is included inside smokeless tobacco; dissolvable tobacco products are included inside other oral nicotine products. This check is intended as a regression test for current-use recoding, product inclusion, complex-survey estimation, and 2025 numeric frequency handling.

The benchmark output is written to:

- `figures/nyts_2025_fda_benchmark.csv`

The current benchmark confirms that the harmonized file matches the official 2025 headline estimates closely. The local estimates are 5.18% for current e-cigarette use, 1.65% for current nicotine pouch use, 1.41% for current cigarette use, 2.58% for any combusted tobacco use, 7.19% for any FDA/CDC tobacco-product use, 2.68% for exact FDA/CDC multiple-product use, 27.53% daily use among current e-cigarette users, and 17.63% daily use among current nicotine pouch users. For all official 2025 current-use metrics with published confidence intervals, the local complex-survey estimate falls inside the official 95% confidence interval; the largest absolute point-estimate difference across these rows is 0.07 percentage points. The benchmark CSV also reports a separate detailed harmonized measured-product sensitivity count, where `snus` remains a distinct harmonized product construct rather than being collapsed into the FDA/CDC smokeless tobacco category.

## Final Dataset Structure

The final pooled dataset contains:

- 472,882 respondent records;
- 109 columns;
- 21 survey years;
- a unique `nyts_case_id` for every row;
- harmonization version identifier `nyts_harmonization_version`;
- stable survey design variables;
- harmonized respondent demographic variables;
- harmonized product-use variables for cigarettes, cigars, smokeless tobacco, snus, dissolvable tobacco, bidis, pipe tobacco, hookah, e-cigarettes, heated tobacco, oral nicotine, nicotine pouches, and any tobacco use;
- product-specific synthetic current-use flags and numeric frequency-day indices;
- aggregate scientific taxonomy indicators based on tobacco content and combustion/delivery;
- FDA/CDC-style current-use indicators used for surveillance comparability and benchmark validation.

The final row counts by survey year are:

| Survey year | Records |
|---:|---:|
| 1999 | 15,058 |
| 2000 | 35,828 |
| 2002 | 26,149 |
| 2004 | 27,933 |
| 2006 | 27,038 |
| 2009 | 22,679 |
| 2011 | 18,866 |
| 2012 | 24,658 |
| 2013 | 18,406 |
| 2014 | 22,007 |
| 2015 | 17,711 |
| 2016 | 20,675 |
| 2017 | 17,872 |
| 2018 | 20,189 |
| 2019 | 19,018 |
| 2020 | 14,531 |
| 2021 | 20,413 |
| 2022 | 28,291 |
| 2023 | 22,069 |
| 2024 | 29,861 |
| 2025 | 23,630 |

## Reproducibility and Auditability

The workflow is designed to be reproducible from the raw annual source folders. Each stage produces explicit intermediate artefacts, and no destructive overwrite of source files is performed. The central methodological principle is that harmonization decisions should be visible in machine-readable metadata rather than embedded only in script logic.

The most important audit artefacts are:

- `metadata/nyts_variable_metadata.csv`, documenting source variables.
- `metadata/nyts_value_labels.csv`, documenting recovered value labels.
- `metadata/nyts_candidate_variables.csv`, documenting candidate concept classification.
- `metadata/harmonization/v0.1.0/variable_crosswalk.csv`, documenting source-to-concept mappings.
- `metadata/harmonization/v0.1.0/value_crosswalk.csv`, documenting value harmonization.
- `metadata/nyts_harmonized_downgrade_log.csv`, documenting source-variable selection when a concept had multiple candidate components in a given year.
- `metadata/nyts_final_column_dictionary.csv`, documenting final column availability and completeness.

This structure supports transparent revision. If a harmonization decision is later revised, a new crosswalk version can be created and the downstream scripts rerun to generate a new final dataset while retaining the previous version for comparison.

## Methodological Limitations

The [limited subgroup robustness supplement](11_subgroup_robustness.md), generated by `180-subgroup-robustness.r`, uses reported grade to distinguish middle school (6-8) from high school (9-12), with sex as a separate supplementary stratification. Grade and sex are absent from the final harmonized file before 2015, and 2019 retains numeric demographic codes. Script 180 recovers these classifications only for its analysis using annual raw rows and source value labels, checks the joins, and exports the mapping and missingness audit. This recovery is necessary because sex-code direction changes across waves. Subgroup estimates use domains of each full wave's survey design; the primary analytical file is not rewritten.

Script `160-fixed-product-sensitivity.r` provides an analytical check on changing measurement scope. It intersects current-use indicators across the full period and within specified eras, freezes the underlying components before surveillance-category grouping, and estimates full-versus-fixed breadth and co-use using the same within-wave respondents and survey design. Availability, basket exclusions, respondent denominators, paired scope gaps, and within-administration-era endpoint changes are exported for audit. See [Fixed-product sensitivity](09_fixed_product_sensitivity.md) for methods and results.

The harmonized dataset should be interpreted as a repeated cross-section, not as a panel. Respondents are not followed over time, and year-to-year changes reflect population-level differences under the NYTS sampling design.

Although the workflow preserves product-specific constructs that appear only in later years, availability varies by product and measure. Later-emerging products should not be treated as absent in earlier years; rather, the corresponding variables are structurally unavailable before their inclusion in the questionnaire.

The downgrade procedure intentionally selects one source variable per concept-year to preserve a rectangular analytical structure. This improves usability but may discard more detailed subcomponents available in later questionnaires. The discarded components are not lost from the audit trail: they are documented in `metadata/nyts_harmonized_downgrade_log.csv` and can be revisited in future extensions.

Finally, automatic value harmonization is conservative. Some response categories remain review-dependent where labels or coding schemes are not sufficiently comparable. Analysts should consult the value crosswalk and column dictionary before estimating trends for constructs with changing response formats.
