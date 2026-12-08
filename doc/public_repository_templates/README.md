# NYTS product use, 1999–2025

Reproducible R code, harmonization metadata, the final analytical dataset, and selected results for an analysis of tobacco and nicotine product prevalence, frequency, and multiple use in the US National Youth Tobacco Survey (NYTS).

The analytical file contains **472,882 respondents, 21 survey waves, and 109 columns**. These are repeated cross-sections, not a panel. Product coverage varies by wave. The analysis distinguishes administration periods through 2018, 2019–2020, the separate 2021 pandemic wave, and 2022–2025.

## Start here

Run commands from this repository's root directory. Install the R packages listed in [reproduction instructions](doc/reproduction.md).

```sh
Rscript run_all.R figures
Rscript run_all.R analysis
```

`figures` rebuilds Table 1 and Figures 1–3 from the included estimates. `analysis` recalculates the main estimates and sensitivity analyses from the included final RDS and runs the fixed-product and common-frequency tests. It does not recalculate subgroup estimates, which require annual source data for demographic recovery.

After obtaining the source files described in [data/README.md](data/README.md), run:

```sh
Rscript run_all.R full
```

This rebuilds the analytical file from SAS inputs, recalculates all analyses including subgroups, runs all three analytical tests, and regenerates the manuscript displays. Use a separate checkout for reproduction: these commands overwrite generated outputs in that checkout.

## Repository contents

| Location | Content |
| --- | --- |
| Numbered R scripts and `*-utils.r` | Data preparation, harmonization, analysis, and shared methods |
| `data/final/` | The only distributed respondent-level dataset |
| `metadata/` | Source inventory, value labels, crosswalks, availability, and audit records |
| `data/intermediate/*_variable_log.csv` | Variable-level audit logs, not intermediate respondent datasets |
| `figures/` | Selected complete numerical results and subgroup figures |
| `manuscript/` | Display generator, Table 1, figure captions, and Figures 1–3 |
| `doc/` | Data methods, definitions, supplementary guide, and reproduction instructions |

See [Table 1 and Figures 1–3](manuscript/08_tables_and_figures.md), the [supplementary results guide](doc/supplement.md), [harmonization methods](doc/01_nyts_harmonization_pipeline.md), and [product definitions](doc/02_nyts_product_definitions.md).

## Interpretation

Estimates account for survey weights, strata, and primary sampling units. The numerical outputs retain denominators, uncertainty, and suppression flags. Unmeasured product-years must not be treated as nonuse. Within available frequency items, the primary convention codes missing responses as no reported current use and zero use-days. Mean use-days measure product-specific frequency; they are not nicotine dose, health risk, or a sum of exposure across products.

## Data, credit, and release status

NYTS is produced by CDC/FDA. Obtain historical inputs from [CDC](https://www.cdc.gov/tobacco/about-data/surveys/historical-nyts-data-and-documentation.html) and 2024–2025 inputs from [FDA](https://www.fda.gov/tobacco-products/youth-and-tobacco/national-youth-tobacco-survey-nyts). This repository contains an independently harmonized derivative and does not represent an official CDC/FDA analysis. See [data provenance and use conditions](data/README.md).

This is a local publication candidate; a GitHub release and Zenodo DOI have not yet been assigned. Authorship and citation metadata will be completed before release. The project-created code and documentation are dedicated under [CC0 1.0](LICENSE); source data retain their producer's terms.
