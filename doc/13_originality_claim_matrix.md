# Originality Claim Matrix

## Purpose

This section defines the original contribution of the present harmonized NYTS project in relation to the main existing evidence and data resources. The aim is not to claim that the project is the first analysis of NYTS, youth tobacco use, e-cigarettes, nicotine pouches, or tobacco harm reduction. Instead, the claim is narrower and more defensible: the project creates a reproducible, article-oriented harmonized repeated cross-section that extends public-use NYTS microdata through the contemporary nicotine-product period and documents the construction of analytical variables.

The long-run series should be interpreted across marked methodological eras rather than as a set of perfectly comparable adjacent waves. CDC documented a 2019 shift to electronic administration and cautioned that the 2021 COVID-era administration prevents direct comparison with previous NYTS years.

The comparison is organized as a claim matrix. Each row identifies what an existing resource already contributes, what gap remains for the present research question, and what incremental contribution is made by the present project.

## Claim Matrix

| Comparator | Main claim or contribution | Empirical scope | What this establishes | Residual gap before this project | Incremental originality of the present project |
| --- | --- | --- | --- | --- | --- |
| FDA/CDC MMWR and FDA annual NYTS releases | Official surveillance estimates describe current youth tobacco product use, recent short-term changes, and selected product characteristics. | NYTS middle and high school students; annual official releases and MMWR reports, with the 2025 FDA release reporting 7.2% any tobacco product use and 5.2% e-cigarette use. | Provides benchmark estimates and public-health surveillance context against which local recodes can be checked. | Official releases are authoritative benchmarks and document year-specific methods, but do not provide a single harmonized 1999-2025 analytical file with transparent concept-level construction decisions. | Reproduces the 2025 any-product, combusted-product, multiple-product, and daily-use benchmarks to published precision, with local product-specific current-use estimates falling inside the official 95% confidence intervals, while flagging documented method breaks in the historical NYTS series. |
| Altria Underage Tobacco Use Survey (UTUS) portal | A quarterly, household-based underage survey tracks awareness, use, frequency, access, brands, and flavors among ages 13-20. | United States household-dwelling individuals aged 13-20; full execution began in 2020; target annual sample size is 5,000. | Shows that industry and regulatory stakeholders require timely monitoring of newer underage product categories. | UTUS is not NYTS, begins in 2020, uses a different sampling frame, and annual data access is restricted through a request process. | Uses the nationally representative school-based NYTS public-use series rather than a restricted industry survey and extends far earlier than 2020. |
| BMC Public Health UTUS article | Peer-reviewed UTUS publication reports 2020-2022 awareness and use among youth and underage young adults, emphasizing novel oral nicotine products and heated tobacco products. | May 2020 to August 2022; 14,708 respondents aged 13-20; quarterly repeated cross-sections. | Demonstrates the policy relevance of monitoring underage 18-20-year-olds and newer product awareness, not only school-based youth use. | The article is important but based on UTUS rather than a full historical NYTS harmonization; it does not solve 1999-2025 comparability. | Complements the UTUS evidence by placing newer products within a 1999-2025 school-based youth trend file. |
| Nicotine & Tobacco Research NYTS literature | Peer-reviewed NYTS analyses estimate product-specific prevalence, product-use patterns, and recent changes, including e-cigarettes and nicotine pouches. | Examples include 1999-2014 pattern analyses and 2022-2025 analyses of the latest NYTS waves. | Shows that NYTS supports peer-reviewed analyses of prevalence, intensity, product combinations, and short-run change. | Published articles answer specific research questions; they generally do not release a complete reusable harmonization pipeline with source-variable downgrade logs. | Provides the reusable data infrastructure needed to connect long-run trends, daily-use intensity, multi-product use, and newer oral/noncombustible categories in one file. |
| THR dashboard / GSTHR country profile | Country dashboard situates smoking, vaping, heated tobacco, snus, pouches, and NRT within a tobacco harm reduction frame. | Primarily adult country-level indicators and regulatory status for safer nicotine products, with periodic dashboard updates. | Connects US nicotine-product indicators to the broader harm-reduction policy environment and product availability. | The dashboard is designed for country-level THR surveillance rather than youth microdata harmonization or NYTS questionnaire comparability. | Supplies youth-specific microdata evidence that can inform THR discussions without relying only on adult country dashboards. |
| IPUMS NYTS | Foundational harmonized NYTS dataset combines public-use NYTS microdata available as of September 2016 into a consistent 1999-2014 file. | 1999, 2000, 2002, 2004, 2006, 2009, 2011, 2012, 2013, and 2014 public-use waves. | Establishes that harmonizing NYTS across waves is feasible and valuable for trend analysis. | The harmonized endpoint stops at 2014, before the full e-cigarette peak and before NYTS measurement of nicotine pouches, other oral nicotine, and several newer product modules. | Extends the harmonized design through 2025 and adds contemporary product constructs, synthetic indicators, and machine-readable audit artifacts. |
| Present harmonized NYTS project | This project creates a reproducible, article-oriented harmonized NYTS repeated cross-section covering 1999-2025, with documented administration breaks flagged for interpretation. | 21 public-use NYTS waves and 472,882 respondents, including 234,260 post-2014 respondents. | Turns separate public-use files into a rerunnable analytical dataset designed for contemporary product-system analyses. | The remaining limitation is substantive interpretation: product availability and survey administration differ by wave, so trend analyses must distinguish absence of measurement from absence of use and avoid treating all adjacent waves as perfectly comparable. | The core claim is a reproducible 21-wave, 472,882-record harmonized NYTS file with 109 columns, 10,338 selected source-variable-year mappings, and 8 audit artifacts. |

## Local Evidence Supporting the Originality Claim

The originality claim rests on measurable properties of the local analytical file and its metadata, not only on narrative positioning. The current build has the following characteristics:

| Metric | Value |
| --- | --- |
| Survey waves | 21 |
| Survey years | 1999, 2000, 2002, 2004, 2006, 2009, 2011, 2012, 2013, 2014, 2015, 2016, 2017, 2018, 2019, 2020, 2021, 2022, 2023, 2024, 2025 |
| Respondent records | 472,882 |
| Post-IPUMS waves | 11 |
| Post-IPUMS records | 234,260 (49.5% of records) |
| Final analytical columns | 109 |
| Product-level current-use indicators in 2025 | 11: cigarettes, cigars, e-cigarettes, smokeless tobacco, snus, nicotine pouches, other oral nicotine products, heated tobacco products, hookah, pipe tobacco, bidis |
| Selected source-variable-year mappings | 10,338 |
| Value-level crosswalk rows | 56,963 |
| Downgraded candidate source records | 440 |
| Machine-readable audit artifacts | 8 |

These values show why the contribution should be framed as an extension and synthesis rather than as a claim of first use. The project covers the IPUMS period but adds the post-2014 years in which the youth nicotine-product landscape changed most substantially. It also adds a reproducibility layer that is usually absent from article-specific analyses: source-variable inventories, value-label tables, crosswalks, yearly harmonization logs, downgrade logs, and a final column dictionary.

## Originality Claims for the Article

| Claim | Supported statement | Why it is defensible |
| --- | --- | --- |
| Temporal extension | The file extends the harmonized NYTS repeated cross-section from the IPUMS endpoint of 2014 to 2025, adding 11 survey waves and 234,260 respondents. | It is based on public-use NYTS years present in the local final file and directly contrasts with the documented IPUMS 1999-2014 endpoint. |
| Product-system extension | The 2025 endpoint contains 11 product-level current-use indicators: cigarettes, cigars, e-cigarettes, smokeless tobacco, snus, nicotine pouches, other oral nicotine products, heated tobacco products, hookah, pipe tobacco, bidis. | The product list is generated from the local final column dictionary rather than hand-counted from the manuscript text. |
| Analytical extension | The file supports combined analyses of prevalence, daily use, frequency-days, multi-product use, pairwise co-use, and aggregate FDA/CDC-style measures. | These outputs are already generated by the existing trend, frequency-intensity, multi-use, and FDA benchmark scripts. |
| Reproducibility extension | The construction process is inspectable through 8 audit artifacts, 10,338 selected source-variable-year mappings, and 56,963 value-level crosswalk rows. | The counts come from local metadata files generated by the pipeline. |
| Interpretive extension | The analysis frames youth nicotine use as a changing product system rather than as a sequence of isolated product-specific prevalence estimates. | This is the substantive synthesis enabled by the preceding four claims. |
| Methodological-era interpretation | Trend figures and text mark the 2019 electronic-administration break and the 2021 COVID-era online-administration break. | CDC documented that 2019 survey changes could affect estimates and that 2021 results cannot be compared directly with previous NYTS survey years. |

## Interpretation

The strongest originality claim is comparative and cumulative. FDA/CDC and FDA reports provide authoritative annual benchmarks; Altria's UTUS and the BMC Public Health article demonstrate the need for timely monitoring of underage use and newer product categories; the Nicotine & Tobacco Research literature shows that NYTS can support peer-reviewed analyses of product patterns and recent trends; the THR dashboard supplies broader country-level harm-reduction context; and IPUMS NYTS establishes the precedent for harmonizing NYTS microdata. None of these resources, however, provides a public, rerunnable, concept-audited NYTS harmonization that spans 1999-2025 and is organized around contemporary nicotine-product constructs.

The present project therefore contributes a distinct analytical object. It links the historical NYTS period, where cigarettes and other traditional tobacco products dominate the questionnaire, to the contemporary period, where e-cigarettes, nicotine pouches, heated tobacco products, and other oral nicotine products require explicit measurement. This design allows the article to ask whether youth nicotine use has declined uniformly or shifted across product categories, use intensity, and multi-product combinations. That question cannot be answered as directly by annual surveillance summaries, industry survey reports, country-level dashboards, article-specific NYTS analyses, or the 1999-2014 IPUMS release alone.

A concise manuscript-ready statement is:

> Building on the IPUMS NYTS harmonization of public-use data through 2014, this study constructs a reproducible harmonized NYTS repeated cross-section through 2025. The resulting file adds eleven post-2014 survey waves, incorporates contemporary nicotine-product constructs, documents variable construction through machine-readable audit artifacts, and marks documented administration breaks in 2019 and 2021. This enables long-run analyses of youth tobacco and nicotine use as a changing product system, interpreted across methodological eras rather than as one uninterrupted adjacent-wave series.

## Source Notes

| ID | Source | URL |
| --- | --- | --- |
| FDA-NYTS | U.S. Food and Drug Administration. National Youth Tobacco Survey (NYTS). | https://www.fda.gov/tobacco-products/youth-and-tobacco/national-youth-tobacco-survey-nyts |
| FDA-2025 | U.S. Food and Drug Administration. Results from the Annual National Youth Tobacco Survey (NYTS), 2025 findings. | https://www.fda.gov/tobacco-products/youth-and-tobacco/results-annual-national-youth-tobacco-survey-nyts |
| MMWR-2024 | Park-Lee E, Jamal A, Cowan H, et al. Notes from the Field: E-Cigarette and Nicotine Pouch Use Among Middle and High School Students - United States, 2024. MMWR Morb Mortal Wkly Rep. 2024;73:774-778. | https://doi.org/10.15585/mmwr.mm7335a3 |
| ALTRIA-UTUS | Altria Client Services. Underage Tobacco Use Survey. | https://sciences.altria.com/science-and-data/survey-data/underage-tobacco-use-survey |
| BMC-UTUS | Cheng HG, Vansickel AR, Largo EG. Awareness and use of tobacco products among underage individuals: findings from the Altria Client Services Underage Tobacco Use Survey 2020-2022. BMC Public Health. 2023;23:662. | https://doi.org/10.1186/s12889-023-15610-1 |
| NTR-2025 | Park-Lee E, Dutra LM, Cowan H, et al. Tobacco product use among middle and high school students in the United States: National Youth Tobacco Survey, 2025. Nicotine & Tobacco Research. 2026. | https://doi.org/10.1093/ntr/ntag116 |
| NTR-1999-2014 | Choi K. Trends in tobacco product use patterns among U.S. youth, 1999-2014. Nicotine & Tobacco Research. 2018;20(6):690-697. | https://doi.org/10.1093/ntr/ntx128 |
| CDC-2019-METHOD | Centers for Disease Control and Prevention. Tobacco product use and associated factors among middle and high school students - United States, 2019. MMWR Surveillance Summaries. 2019;68(12). | https://doi.org/10.15585/mmwr.ss6812a1 |
| CDC-2021-METHOD | Gentzke AS, Wang TW, Cornelius M, et al. Tobacco product use and associated factors among middle and high school students - National Youth Tobacco Survey, United States, 2021. MMWR Surveillance Summaries. 2022;71(5):1-29. | https://doi.org/10.15585/mmwr.ss7105a1 |
| GSTHR-USA | Global State of Tobacco Harm Reduction. Smoking, vaping, HTP, NRT and snus in United States. | https://gsthr.org/countries/profile/usa/ |
| IPUMS-NYTS | Sobek M, Williams KCW. IPUMS National Youth Tobacco Survey: Version 1.0. Minneapolis, MN: IPUMS; 2017. | https://doi.org/10.18128/D110.V1.0 |

Generated by `110-originality-claim-matrix.r` from `nyts_1999_2025_crosssection.rds` and local metadata.
