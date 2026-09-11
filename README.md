# NYTS Harmonized Repeated Cross-Section, 1999-2025

This repository contains the R pipeline used to construct a harmonized repeated cross-sectional dataset from National Youth Tobacco Survey (NYTS) public-use files for 1999-2025.

The repository intentionally tracks only:

- R processing scripts in the repository root;
- the final harmonized RDS file in `data/final/`;
- this README and `.gitignore`.

Raw annual SAS files, intermediate extracts, metadata tables, codebook-derived artefacts, and CSV exports are excluded from version control.

## Documentation

See [the ordered reading guide](doc/00_README.md) for the analysis documents, numbered from data preparation and definitions through results, sensitivity checks, and the assessment of the original contribution. Document numbering describes the reading order; R script numbering describes the execution order.

## Pipeline

Run the scripts in numerical order:

1. `010-structure.r` inventories source files and source variables.
2. `020-extract-data.r` imports SAS datasets and recovers SAS value labels.
3. `025-fill-value-labels-from-codebooks.r` supplements labels from PDF codebooks for 2021-2025.
4. `030-candidate-concepts.r` identifies candidate harmonized concepts.
5. `040-build-harmonization-crosswalk.r` builds the versioned harmonization crosswalk.
6. `050-harmonize-yearly.r` creates annual harmonized files.
7. `060-build-final-crosssection.r` builds the final pooled repeated cross-section.
8. `095-fda-2025-benchmark.r` validates 2025 estimates against official FDA/CDC point estimates and published 95% confidence intervals.
9. `100-ipums-nyts-comparison.r` generates an article-ready comparison with IPUMS NYTS.
10. `110-originality-claim-matrix.r` generates an article-ready originality claim matrix.
11. `120-user-type-decomposition.r` generates an article-ready user-type decomposition chapter.
12. `130-parallel-product-system-report.r` generates an article-ready chapter reporting prevalence, daily use, 20+ day use, use-days, user intensity, and product-family co-use in parallel.
13. `140-product-count-definition-sensitivity.r` generates an article-ready sensitivity-analysis chapter comparing the official FDA/CDC product count with a mutually cautious product-family count.
14. `150-scientific-product-taxonomy.r` generates an article-ready scientific taxonomy chapter and taxonomy indicator tables.
15. `160-fixed-product-sensitivity.r` compares each wave's full product universe with long-run and era-specific common-product baskets, generating survey-weighted breadth, co-use, paired scope gaps, within-era endpoint changes, availability audits, and a manuscript chapter in `doc/09_fixed_product_sensitivity.md`.
16. `170-common-scale-frequency-sensitivity.r` maps exact day responses onto fixed historical frequency bands, then compares common-midpoint and primary mean use-days per respondent and per current product user. It writes mapping and threshold-invariance audits, survey-weighted estimates, paired differences, within-era changes, figures, and `doc/10_common_scale_frequency_sensitivity.md`.
17. `180-subgroup-robustness.r` checks the principal product-system findings separately by reported school grade (middle/high school) and sex. It recovers missing early-wave demographic fields from labelled annual sources for this analysis, estimates survey domains, and writes a limited supplement in `doc/11_subgroup_robustness.md` with classification audits, within-era endpoint checks and figures.

## Final Dataset

The final tracked analytical file is:

`data/final/nyts_1999_2025_crosssection.rds`

It contains 472,882 respondent records from 21 NYTS survey years and 109 harmonized columns, including technical identifiers, survey design variables, respondent demographics, and tobacco/nicotine product-use constructs.

## Notes

The dataset is a repeated cross-section, not a panel. Product availability varies by survey year because the NYTS questionnaire evolved over time as new tobacco and nicotine products entered the market. Long-run figures and interpretations should also mark the documented 2019 electronic-administration break and the 2021 COVID-era online-administration break rather than treating every adjacent wave as perfectly comparable.

Final manuscript analyses source `survey-design-utils.r` and estimate substantive statistics with the NYTS analysis weights, strata, and PSUs. The helper attaches standard errors, 95% confidence intervals, relative standard errors, and reliability flags; reported estimates are suppressed when the unweighted denominator is below 50 or the relative standard error exceeds 30%.

The fixed-product sensitivity holds underlying current-use indicators constant before grouping FDA/CDC categories. It reports both detailed and grouped counts, retains identical within-wave respondent bases, and distinguishes each basket's own users from the common full-universe user denominator. Run `Rscript test-fixed-product-sensitivity.r` after script 160 to check basket construction and reproduce the full-universe baseline estimates.

Mean use-days describe product-use frequency, not nicotine dose, toxicant exposure, dependence or health burden. The common-scale sensitivity uses seven historical bands for most products and six for bidis because of its retained 3-9-day category. Run `Rscript test-common-scale-frequency.r` after script 170 to check boundaries, missingness, primary-series replication and preservation of current, 20+ day and daily use classifications.

The subgroup supplement uses grades 6-8 and 9-12 consistently, keeps missing-grade and missing-sex exclusions separate, and constructs each wave's survey design before selecting subgroup domains. It requires the raw annual RDS files and local value-label metadata for demographic recovery before 2015 and in 2019. Run `Rscript test-subgroup-robustness.r` after script 180 to verify decoding, denominators, baseline reproduction, survey-domain estimates and suppression.
