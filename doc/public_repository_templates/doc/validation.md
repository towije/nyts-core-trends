# Validation record

Candidate prepared on 2026-09-14. Validation uses a separate temporary copy of the public package and the 47 locally held producer input files identified by SHA-256 in `metadata/source_files.tsv`. Source files are copied for testing only and are not packaged.

## Completed checks

- The export contains one respondent-level RDS: 472,882 rows and 109 columns. All 108 columns other than `nyts_source_file` are identical to the research dataset; the provenance column is converted to a relative path without changing its source filenames.
- All 26 included R scripts parse successfully.
- `Rscript run_all.R figures` completes. The generated Markdown table and captions match the research version byte for byte. All three generated PNG figures were visually inspected.
- Missing-input checks for `full` and `subgroup` stop with instructions before attempting the affected analyses.
- The source-file inventory contains 21 SAS datasets, 20 format catalogs, one SAS format program, and five codebooks. The full-route preflight verifies their hashes.
- Public text and metadata contain no absolute research-workspace paths and no `tonames` dependency.

## Full reproduction

`Rscript run_all.R full` completed successfully in the separate reproduction directory using the 47 hash-verified producer inputs. The run rebuilt all annual intermediate files and the final analytical dataset, ran every selected analytical stage, passed all three existing analytical tests, and regenerated the manuscript displays.

The rebuilt final dataset is identical to the publication candidate in all 108 columns other than technical source provenance. Source paths are equivalent after normalizing an optional leading `./`.

All **32 selected numerical output tables** match the packaged results using R `all.equal()` with tolerance `1e-10`, including uncertainty, denominators, contrasts, and reliability flags. The regenerated Table 1 and captions match byte for byte. The fixed-product, common-frequency, and subgroup tests all passed. No analytical changes were required to obtain this agreement.

The final runner also adds source-year and duplicate-dataset preflight guards; its syntax and missing-input branches were checked separately. These guards do not change the validated stage sequence or analytical code.

## Scope and limits

Validation uses the locally held producer files, not a fresh download of every historical source. The listed CDC/FDA landing pages have been checked, but source availability and byte identity after a future download remain external dependencies.

The environment record documents R 4.6.0 and the installed dependency versions. This run does not establish compatibility with all operating systems or R versions. The local renderer reported unwritable font-cache locations, but generated the requested PNG and SVG files successfully.
