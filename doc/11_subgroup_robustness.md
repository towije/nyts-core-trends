# Limited Subgroup Robustness: School Level and Supplementary Sex Stratification

## Scope

This supplement asks whether the principal product-system findings are visible separately among middle-school and high-school students. Sex is a second, separate stratification. It is a descriptive robustness check, not an analysis of disparities: there are no school-by-sex intersections, between-group hypothesis tests, adjusted disparity models, or causal explanations for subgroup differences.

The scope covers cigarette, e-cigarette and nicotine-pouch current use, daily use, mean use-days per respondent and mean days among product users; full-universe and cautious-family multiple use; contemporary fixed-basket breadth; and two named co-use pairs (cigarettes/e-cigarettes and e-cigarettes/nicotine pouches). All products are checked at the latest endpoint to identify the leading reportable product by mean use-days. Other product-specific longitudinal series and pair searches are outside this supplement.

## Classification and estimation

School level is defined consistently by reported grade: grades 6-8 are middle school and grades 9-12 are high school. Ungraded/other and missing grade responses are excluded only from the school-level domains. The sampling-frame HS/MS field is not substituted for grade because it measures a different classification. Male/female responses to the harmonized questionnaire sex item define the supplementary domains; missing sex responses are excluded only from that stratification. These categories do not measure gender identity. Overall reference estimates include respondents with unclassified demographics.

The final file lacks harmonized grade and sex before 2015 and retains numeric codes in 2019. These fields are recovered only for this analysis from the original annual RDS files and year-specific source value labels. The recovery checks wave and row counts, unique row IDs, source filenames and case IDs, and the student ID when available. Script 050 defines the row ID as the original annual row position. In 2019, labelled direct Q2/Q3 responses are used. Historical sex codes change direction (code 1 is female through 2012 and male in 2013 onward), so codes are decoded using each wave's labels, not a universal numeric rule. The recovered mapping and classification/missingness audits are exported; the final analytical RDS is not modified.

Each wave's complete survey design is constructed before subgroup selection, using weights, strata and PSUs. Subgroups and current-user samples are estimated as domains of that wave design. Outputs contain raw and reportable point estimates, standard errors, normal 95% confidence intervals, denominators, RSE and suppression flags. Point estimates are suppressed for an unweighted denominator below 50 or RSE above 30%. Product availability and source missingness follow the primary harmonized measures; availability is assessed over the whole wave, not separately by subgroup. Full counts retain the primary count's valid-record denominator; the contemporary basket uses the same ten underlying indicators as script 160, grouped into nine FDA/CDC categories, and the same respondent base within wave.

Six endpoint checks compare directions with the overall sample. Endpoint variances are added under the independent-wave assumption; a change is suppressed if either endpoint is suppressed. Signed change RSE is not used as a suppression rule. Every contrast stays within an administration era: there are no changes across 2019 or 2021, and 2021 is plotted separately. Same-direction point estimates support qualitative consistency; a confidence interval including zero means the subgroup change remains imprecise. This is not evidence of statistical equivalence between groups, and the descriptive intervals have no multiple-comparison adjustment.

## Main interpretation

The school-level analysis supports the historical decline in daily cigarette use and the 2014-2018 increase in e-cigarette use-days in both middle and high school. E-cigarettes are the leading reportable product by mean use-days in 2025 in both school groups and both sex groups. Nicotine-pouch use and each of the two specified co-use pairs remain measurable in all four groups. These findings support the broad change in the observed product system across subgroups.

The recent decline should be qualified by school level. In 2022-2025, fixed-basket multiple use changed from 4.92% to 3.23% among high-school students (change -1.69 pp; 95% CI -2.79 to -0.59), versus 1.46% to 1.60% among middle-school students (change 0.14 pp; 95% CI -0.50 to 0.77). The overall decline is therefore visible in high school, while the middle-school estimate provides no clear evidence of decline. Recent e-cigarette use-days show the same distinction: a decline in high school and an imprecise, approximately flat middle-school change. Separate within-group intervals do not establish that the between-group changes differ statistically.

Mean count among contemporary fixed-basket users increases in the point estimates for both school groups, but both subgroup change intervals include zero. This is compatible with the overall conditional-breadth result without independently establishing an increase within either school group. It also describes changing populations of users, not individual escalation.

In the supplementary sex analysis, 12 of 12 reportable endpoint checks have the same point-estimate direction as the overall analysis. Precision differs: the recent multiple-use decline is clearer among female respondents, while the male intervals include zero; conditional fixed-basket breadth increases are imprecise in both groups. The sex check therefore supports qualitative direction agreement without establishing equivalence or motivating a broader disparities analysis.

## Overall reference checks

| Check | Period | Group | Start | End | Change [95% CI] | Compared with overall direction |
| --- | --- | --- | --- | --- | --- | --- |
| Daily cigarette use (%) | 1999-2018 | All respondents | 5.54 | 0.83 | -4.708 [-5.728, -3.687] | Same direction |
| E-cigarette mean use-days | 2014-2018 | All respondents | 0.72 | 1.50 | 0.779 [0.528, 1.031] | Same direction |
| Recent e-cigarette mean use-days | 2022-2025 | All respondents | 1.36 | 0.74 | -0.618 [-0.892, -0.344] | Same direction |
| Full-universe multiple use (%) | 2022-2025 | All respondents | 3.53 | 2.68 | -0.849 [-1.680, -0.019] | Same direction |
| Fixed-basket multiple use (%) | 2022-2025 | All respondents | 3.48 | 2.57 | -0.903 [-1.722, -0.083] | Same direction |
| Fixed-basket mean count among users | 2022-2025 | All respondents | 1.60 | 1.73 | 0.134 [0.013, 0.255] | Same direction |

## School-level endpoint checks

| Check | Period | Group | Start | End | Change [95% CI] | Compared with overall direction |
| --- | --- | --- | --- | --- | --- | --- |
| Daily cigarette use (%) | 1999-2018 | Middle school | 1.53 | 0.28 | -1.247 [-1.677, -0.816] | Same direction |
| Daily cigarette use (%) | 1999-2018 | High school | 9.00 | 1.22 | -7.782 [-9.234, -6.331] | Same direction |
| E-cigarette mean use-days | 2014-2018 | Middle school | 0.25 | 0.39 | 0.136 [0.019, 0.252] | Same direction |
| E-cigarette mean use-days | 2014-2018 | High school | 1.08 | 2.37 | 1.293 [0.886, 1.701] | Same direction |
| Recent e-cigarette mean use-days | 2022-2025 | Middle school | 0.29 | 0.30 | 0.008 [-0.105, 0.120] | Different direction; CI includes zero |
| Recent e-cigarette mean use-days | 2022-2025 | High school | 2.18 | 1.05 | -1.127 [-1.476, -0.777] | Same direction |
| Full-universe multiple use (%) | 2022-2025 | Middle school | 1.49 | 1.67 | 0.176 [-0.476, 0.827] | Different direction; CI includes zero |
| Full-universe multiple use (%) | 2022-2025 | High school | 4.99 | 3.36 | -1.627 [-2.748, -0.505] | Same direction |
| Fixed-basket multiple use (%) | 2022-2025 | Middle school | 1.46 | 1.60 | 0.137 [-0.500, 0.774] | Different direction; CI includes zero |
| Fixed-basket multiple use (%) | 2022-2025 | High school | 4.92 | 3.23 | -1.690 [-2.794, -0.586] | Same direction |
| Fixed-basket mean count among users | 2022-2025 | Middle school | 1.68 | 1.85 | 0.169 [-0.074, 0.411] | Same direction; CI includes zero |
| Fixed-basket mean count among users | 2022-2025 | High school | 1.55 | 1.68 | 0.126 [-0.003, 0.256] | Same direction; CI includes zero |

![School-level robustness](../figures/nyts_subgroup_school_level.png)

## Supplementary sex endpoint checks

| Check | Period | Group | Start | End | Change [95% CI] | Compared with overall direction |
| --- | --- | --- | --- | --- | --- | --- |
| Daily cigarette use (%) | 1999-2018 | Female | 5.08 | 0.65 | -4.434 [-5.512, -3.355] | Same direction |
| Daily cigarette use (%) | 1999-2018 | Male | 5.98 | 0.93 | -5.053 [-6.206, -3.900] | Same direction |
| E-cigarette mean use-days | 2014-2018 | Female | 0.58 | 1.10 | 0.525 [0.304, 0.747] | Same direction |
| E-cigarette mean use-days | 2014-2018 | Male | 0.85 | 1.87 | 1.018 [0.690, 1.347] | Same direction |
| Recent e-cigarette mean use-days | 2022-2025 | Female | 1.47 | 0.74 | -0.728 [-1.020, -0.437] | Same direction |
| Recent e-cigarette mean use-days | 2022-2025 | Male | 1.24 | 0.73 | -0.509 [-0.826, -0.191] | Same direction |
| Full-universe multiple use (%) | 2022-2025 | Female | 3.12 | 2.07 | -1.047 [-1.768, -0.327] | Same direction |
| Full-universe multiple use (%) | 2022-2025 | Male | 3.92 | 3.23 | -0.694 [-1.806, 0.419] | Same direction; CI includes zero |
| Fixed-basket multiple use (%) | 2022-2025 | Female | 3.04 | 2.03 | -1.011 [-1.729, -0.293] | Same direction |
| Fixed-basket multiple use (%) | 2022-2025 | Male | 3.90 | 3.07 | -0.832 [-1.927, 0.263] | Same direction; CI includes zero |
| Fixed-basket mean count among users | 2022-2025 | Female | 1.44 | 1.56 | 0.119 [-0.009, 0.247] | Same direction; CI includes zero |
| Fixed-basket mean count among users | 2022-2025 | Male | 1.77 | 1.88 | 0.107 [-0.063, 0.276] | Same direction; CI includes zero |

![Supplementary sex robustness](../figures/nyts_subgroup_sex.png)

## Product-system profile in 2025

| Group | Leading reportable product by mean use-days | Mean use-days per respondent | Reportable / available products |
| --- | --- | --- | --- |
| All respondents | e-cigarette | 0.74 | 11 / 11 |
| Middle school | e-cigarette | 0.30 | 11 / 11 |
| High school | e-cigarette | 1.05 | 11 / 11 |
| Female | e-cigarette | 0.74 | 11 / 11 |
| Male | e-cigarette | 0.73 | 11 / 11 |

The leading product is ranked by reportable point estimates; this is not a formal test of all pairwise product differences. Suppressed products cannot be definitively ranked. Mean use-days measure product-use frequency, not nicotine dose, toxicant exposure, dependence or health burden.

| Group | Indicator | Estimate, % [95% CI] |
| --- | --- | --- |
| All respondents | Current e-cigarette use | 5.18 [4.60, 5.75] |
| All respondents | Current nicotine-pouch use | 1.65 [1.32, 1.98] |
| All respondents | Multiple-product use | 2.68 [2.28, 3.07] |
| All respondents | Multiple-family use (cautious) | 2.51 [2.15, 2.86] |
| All respondents | Cigarette / e-cigarette co-use | 1.00 [0.83, 1.17] |
| All respondents | E-cigarette / nicotine-pouch co-use | 0.84 [0.65, 1.04] |
| Middle school | Current e-cigarette use | 2.54 [2.02, 3.07] |
| Middle school | Current nicotine-pouch use | 0.90 [0.68, 1.11] |
| Middle school | Multiple-product use | 1.67 [1.25, 2.08] |
| Middle school | Multiple-family use (cautious) | 1.54 [1.15, 1.93] |
| Middle school | Cigarette / e-cigarette co-use | 0.48 [0.33, 0.63] |
| Middle school | E-cigarette / nicotine-pouch co-use | 0.30 [0.19, 0.41] |
| High school | Current e-cigarette use | 7.07 [6.23, 7.92] |
| High school | Current nicotine-pouch use | 2.20 [1.69, 2.71] |
| High school | Multiple-product use | 3.36 [2.77, 3.94] |
| High school | Multiple-family use (cautious) | 3.15 [2.62, 3.68] |
| High school | Cigarette / e-cigarette co-use | 1.33 [1.07, 1.59] |
| High school | E-cigarette / nicotine-pouch co-use | 1.25 [0.95, 1.54] |
| Female | Current e-cigarette use | 5.49 [4.78, 6.20] |
| Female | Current nicotine-pouch use | 0.93 [0.73, 1.14] |
| Female | Multiple-product use | 2.07 [1.71, 2.43] |
| Female | Multiple-family use (cautious) | 2.05 [1.70, 2.40] |
| Female | Cigarette / e-cigarette co-use | 0.90 [0.69, 1.11] |
| Female | E-cigarette / nicotine-pouch co-use | 0.49 [0.36, 0.62] |
| Male | Current e-cigarette use | 4.88 [4.23, 5.53] |
| Male | Current nicotine-pouch use | 2.34 [1.84, 2.84] |
| Male | Multiple-product use | 3.23 [2.68, 3.78] |
| Male | Multiple-family use (cautious) | 2.92 [2.42, 3.41] |
| Male | Cigarette / e-cigarette co-use | 1.08 [0.82, 1.33] |
| Male | E-cigarette / nicotine-pouch co-use | 1.19 [0.89, 1.48] |

## Unclassified demographics

| Year | Dimension | Unclassified n | Weighted share (%) |
| --- | --- | --- | --- |
| 1999 | school_level | 143 | 0.89 |
| 1999 | sex |  97 | 0.56 |
| 2000 | school_level | 125 | 0.31 |
| 2000 | sex |  23 | 0.07 |
| 2002 | school_level | 137 | 0.43 |
| 2002 | sex |  68 | 0.25 |
| 2004 | school_level | 161 | 0.45 |
| 2004 | sex | 206 | 0.64 |
| 2006 | school_level | 148 | 0.49 |
| 2006 | sex | 239 | 0.80 |
| 2009 | school_level |  88 | 0.33 |
| 2009 | sex |  64 | 0.23 |
| 2011 | school_level | 266 | 1.67 |
| 2011 | sex | 267 | 1.54 |
| 2012 | school_level |  92 | 0.31 |
| 2012 | sex |  14 | 0.06 |
| 2013 | school_level | 105 | 0.48 |
| 2013 | sex |  13 | 0.06 |
| 2014 | school_level | 189 | 0.73 |
| 2014 | sex | 212 | 0.77 |
| 2015 | school_level | 108 | 0.53 |
| 2015 | sex | 131 | 0.75 |
| 2016 | school_level | 120 | 0.63 |
| 2016 | sex | 155 | 0.78 |
| 2017 | school_level | 124 | 0.55 |
| 2017 | sex | 176 | 0.92 |
| 2018 | school_level | 143 | 0.66 |
| 2018 | sex | 200 | 0.92 |
| 2019 | school_level |  84 | 0.39 |
| 2019 | sex | 116 | 0.54 |
| 2020 | school_level |  36 | 0.24 |
| 2020 | sex |  39 | 0.27 |
| 2021 | school_level | 135 | 0.56 |
| 2021 | sex | 126 | 0.56 |
| 2022 | school_level | 132 | 0.54 |
| 2022 | sex | 224 | 0.80 |
| 2023 | school_level | 123 | 0.36 |
| 2023 | sex | 152 | 0.61 |
| 2024 | school_level | 183 | 0.64 |
| 2024 | sex | 187 | 0.65 |
| 2025 | school_level |  73 | 0.33 |
| 2025 | sex |  59 | 0.30 |

Missingness exclusions are specific to each stratification; neither subgroup analysis silently becomes a joint grade-and-sex complete-case sample. Trends can still reflect changing composition within subgroups. The fixed-basket and common-scale sensitivities remain separate checks on measurement scope and response granularity.

## Reproduction

Run `Rscript 180-subgroup-robustness.r`, then `Rscript test-subgroup-robustness.r`. Inputs include the final cross-section, annual raw RDS files for demographic recovery, and the extraction value-label and variable metadata plus the harmonized yearly log. Only subgroup outputs are written.

- `figures/nyts_subgroup_trends.csv`
- `figures/nyts_subgroup_endpoint_checks.csv`
- `figures/nyts_subgroup_demographic_audit.csv`
- `figures/nyts_subgroup_recovered_value_mapping.csv`
- `figures/nyts_subgroup_latest_leading_product.csv`
- `figures/nyts_subgroup_fixed_basket.csv`
- `figures/nyts_subgroup_school_level.png`
- `figures/nyts_subgroup_sex.png`

Generated from `data/final/nyts_1999_2025_crosssection.rds`.
