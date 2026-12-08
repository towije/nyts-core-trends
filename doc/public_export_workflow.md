# Maintaining the public repository

The separate local Git repository lives in `public-repository/nyts-product-use/`.
The outer research repository ignores that directory. Its source history,
working analyses, original data, and drafts remain in place.

## Create a reviewable snapshot

From the research root:

```sh
python3 doc/export_public_repository.py /tmp/nyts-public-next-snapshot
```

The destination must not exist. The exporter reads the explicit file list in
`doc/public_export_manifest.json`, adapts paths in copied code and metadata,
normalizes the final RDS provenance field, and copies the English templates in
`doc/public_repository_templates/`. It also creates the producer-input inventory,
source/export hashes, a publication allowlist, and package checksums. It never
initializes Git or replaces an existing public repository.

Compare the new snapshot with the existing public checkout and apply reviewed
file changes there. Preserve its `.git` directory and commit each public update
in that repository. Never copy the research `.git` directory into it.

## Change sources, not just generated copies

Maintain analytical code and selected outputs in the research workspace, the
file selection in the JSON manifest, and public-facing support files in the
template directory. Update environment and validation records when relevant
inputs change. The exporter does not rerun analyses or revalidate an old
validation record automatically; validation describes the specific candidate
and comparisons recorded in it.

The exporter deliberately rejects an existing target, missing source files, or
invalid source paths. Publication files are allowlisted; newly downloaded or
generated files are not automatically versioned. The research-only manifest,
templates, and export script are tracked by the outer repository's existing
`doc/` rule. They are not included in the public snapshot.

Only the final harmonized RDS is distributed. All source-file checksums refer to
locally available extracted producer files; the export contains their inventory,
not those inputs. The public reproduction instructions distinguish the analyses
available from the final RDS from subgroup recovery requiring annual inputs.
