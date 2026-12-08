# Reproducing the analysis

## Environment

Use R with `data.table`, `haven`, `ggplot2`, `scales`, and `survey`. `grid` is included with R. The recorded package versions, including transitive dependencies, are in [environment.json](../metadata/environment.json). [session-info.txt](../metadata/session-info.txt) records the validation environment without local library paths. This is an environment record, not an automatically restored package library.

For a standard installation:

```r
install.packages(c("data.table", "haven", "ggplot2", "scales", "survey"),
                 repos = "https://cloud.r-project.org")
```

For closest numerical reproduction, use the recorded R and package versions. The display generator requires R's SVG and Cairo PNG devices; the full data preparation requires Poppler's `pdftotext` executable on PATH. A source checksum check uses `shasum` or `sha256sum`.

## Commands

Run from the repository root, in a separate reproduction checkout. Each stage runs in a separate R process. The runner limits OpenMP threads to one and stops on any failed stage. It checks that the final-data directory contains only the intended 1999–2025 RDS.

| Command | Input and action |
| --- | --- |
| `Rscript run_all.R figures` | Three included CSV tables → Table 1, captions, Figures 1–3. No survey estimation. |
| `Rscript run_all.R analysis` | Included RDS and metadata → `080`, `090`, `095`, `120`–`170`, two relevant tests, displays. |
| `Rscript run_all.R subgroup` | Included RDS plus locally rebuilt annual RDS → `180` and its test. Requires the included baseline tables or a prior `analysis` run. |
| `Rscript run_all.R full` | Verified producer inputs → `010`, `020`, `025`, `030`, `040`, `050`, `060`, main analyses, `180`, three tests, displays. |

The full route intentionally verifies the hashes of the original inputs before overwriting outputs. If the producer has revised a file, investigate the difference rather than silently updating the checksum. The inventory identifies extracted files, not ZIP archives. Matching data and format files must be placed directly in the named year directories.

For subgroup analysis without redoing harmonization, obtain the source inputs and run `010-structure.r`, `020-extract-data.r`, and `025-fill-value-labels-from-codebooks.r`, then `Rscript run_all.R subgroup`. The full route is the simplest way to reproduce all stages.

## Expected outputs and checks

The final RDS must contain 472,882 rows, 109 columns, and the 21 documented years. Its source-file field is relative to the repository root. Technical row and case identifiers remain available for the subgroup join checks.

- `test-fixed-product-sensitivity.r` checks product baskets, denominators, and baseline reproduction.
- `test-common-scale-frequency.r` checks category boundaries, classification invariance, and primary-series reproduction.
- `test-subgroup-robustness.r` checks demographic mappings, denominators, survey domains, baseline reproduction, and suppression.

The tests use full output tables, not rounded manuscript values. Paired within-wave differences are rows in the trend tables; they are not independent samples. Endpoint contrasts assume independent survey waves.

The runner may produce additional diagnostics and legacy chapter outputs. These remain local under the publication allowlist. The curated supplementary guide is `doc/supplement.md` and is not overwritten by analytical scripts.

The supplied [release checksums](../metadata/release_checksums.sha256) identify the packaged artifacts. From the root, use `shasum -a 256 -c metadata/release_checksums.sha256` (or `sha256sum -c ...`) before running analyses. Reproduction will overwrite generated artifacts; differences in image bytes do not by themselves imply different estimates.

See [validation.md](validation.md) for the checks actually completed on this candidate and their limits.
