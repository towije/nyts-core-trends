# NYTS Harmonized Repeated Cross-Section, 1999-2025

This repository contains the R pipeline used to construct a harmonized repeated cross-sectional dataset from National Youth Tobacco Survey (NYTS) public-use files for 1999-2025.

The repository intentionally tracks only:

- R processing scripts in the repository root;
- the final harmonized RDS file in `data/final/`;
- this README and `.gitignore`.

Raw annual SAS files, intermediate extracts, metadata tables, codebook-derived artefacts, and CSV exports are excluded from version control.

## Pipeline

Run the scripts in numerical order:

1. `010-structure.r` inventories source files and source variables.
2. `020-extract-data.r` imports SAS datasets and recovers SAS value labels.
3. `025-fill-value-labels-from-codebooks.r` supplements labels from PDF codebooks for 2021-2025.
4. `030-candidate-concepts.r` identifies candidate harmonized concepts.
5. `040-build-harmonization-crosswalk.r` builds the versioned harmonization crosswalk.
6. `050-harmonize-yearly.r` creates annual harmonized files.
7. `060-build-final-crosssection.r` builds the final pooled repeated cross-section.
8. `100-ipums-nyts-comparison.r` generates an article-ready comparison with IPUMS NYTS.
9. `110-originality-claim-matrix.r` generates an article-ready originality claim matrix.
10. `120-user-type-decomposition.r` generates an article-ready user-type decomposition chapter.
11. `130-parallel-product-system-report.r` generates an article-ready chapter reporting prevalence, daily use, 20+ day use, use-days, user intensity, and product-family co-use in parallel.
12. `140-product-count-definition-sensitivity.r` generates an article-ready sensitivity-analysis chapter comparing the official FDA/CDC product count with a mutually cautious product-family count.

## Final Dataset

The final tracked analytical file is:

`data/final/nyts_1999_2025_crosssection.rds`

It contains 472,882 respondent records from 21 NYTS survey years and 53 harmonized columns, including technical identifiers, survey design variables, respondent demographics, and tobacco/nicotine product-use constructs.

## Notes

The dataset is a repeated cross-section, not a panel. Product availability varies by survey year because the NYTS questionnaire evolved over time as new tobacco and nicotine products entered the market.
