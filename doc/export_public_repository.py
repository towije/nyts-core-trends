#!/usr/bin/env python3
"""Build a new public snapshot without changing the research workspace.

Usage: python3 doc/export_public_repository.py NEW_DIRECTORY
The destination must not exist. Review and merge snapshots into the separately
versioned public repository; this script never overwrites its Git history.
"""
import csv
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
TEMPLATES = ROOT / 'doc/public_repository_templates'


def sha(path):
    return hashlib.file_digest(path.open('rb'), 'sha256').hexdigest()


def main():
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    target = Path(sys.argv[1]).resolve()
    if target.exists():
        raise SystemExit('Destination already exists; choose a new snapshot directory.')
    files = json.loads((ROOT / 'doc/public_export_manifest.json').read_text())['files']
    if len(files) != len(set(files)):
        raise SystemExit('Duplicate paths in the publication manifest.')
    for rel in files:
        if Path(rel).is_absolute() or '..' in Path(rel).parts or not (ROOT / rel).is_file():
            raise SystemExit(f'Invalid or missing source: {rel}')
    target.mkdir(parents=True)
    provenance = []
    for rel in files:
        src, dst = ROOT / rel, target / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        if src.suffix.lower() == '.csv':
            # Preserve source-label encodings; replace the ASCII path prefix only.
            dst.write_bytes(src.read_bytes().replace((str(ROOT) + '/').encode(), b''))
        elif src.suffix.lower() in {'.r', '.md', '.json', '.txt'}:
            text = src.read_text().replace(str(ROOT) + '/', '')
            text = text.replace('root_dir <- getwd()', 'root_dir <- "."')
            if rel.startswith('doc/'):
                for old in ['09_fixed_product_sensitivity.md',
                            '10_common_scale_frequency_sensitivity.md',
                            '11_subgroup_robustness.md']:
                    text = text.replace(f']({old})', '](supplement.md)')
                text = text.replace('reproduces the official headline current-use, multiple-product, and daily-use estimates to published precision',
                    'provides an external check on current-use, multiple-product, and daily-use estimates; some rounded point estimates differ')
            dst.write_text(text)
        else:
            shutil.copyfile(src, dst)
        provenance.append({'source': rel, 'target': rel, 'source_sha256': sha(src)})
    # Only provenance changes in the public analytical dataset.
    r_code = '''
args <- commandArgs(TRUE)
library(data.table)
x <- readRDS(args[1]); original <- copy(x)
prefix <- paste0(args[3], "/")
path <- x$nyts_source_file
within_root <- startsWith(path, prefix)
path[within_root] <- substring(path[within_root], nchar(prefix) + 1L)
stopifnot(!anyNA(path), !any(grepl("^(/|~|[A-Za-z]:)", path)))
path <- sub("^[.]/", "", path)
stopifnot(all(grepl("^data/raw/nyts_[0-9]{4}_raw[.]rds$", path)))
x[, nyts_source_file := path]
keep <- setdiff(names(x), "nyts_source_file")
stopifnot(identical(original[, ..keep], x[, ..keep]))
stopifnot(nrow(x) == 472882L, ncol(x) == 109L)
saveRDS(x, args[2], compress="xz")
cat("Final dataset: all 108 non-provenance columns unchanged.\\n")
'''
    subprocess.run(['Rscript', '-e', r_code,
                    str(ROOT / 'data/final/nyts_1999_2025_crosssection.rds'),
                    str(target / 'data/final/nyts_1999_2025_crosssection.rds'), str(ROOT)],
                   env={**os.environ, 'OMP_NUM_THREADS': '1'}, check=True)
    for src in sorted(TEMPLATES.rglob('*')):
        if src.is_file():
            dst = target / src.relative_to(TEMPLATES)
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(src, dst)
    # Inventory the exact SAS inputs and supporting formats used by script 020,
    # plus the five PDF inputs used by script 025. No raw data are exported.
    rows = []
    years = [1999, 2000, 2002, 2004, 2006, 2009, *range(2011, 2026)]
    pdfs = ['2021/2021-NYTS-Codebook.pdf', '2022/2022-NYTS-Codebook_508.pdf',
            '2023/2023_NYTS Codebook_508.pdf', '2024/2024_NYTS_Codebook_508_PUF.pdf',
            '2025/2025 National Youth Tobacco Survey Codebook - Version 2-28-26.pdf']
    for year in years:
        sources = []
        for ext, role in [('.sas7bdat', 'dataset'), ('.sas7bcat', 'format_catalog'), ('.sas', 'format_program')]:
            matches = sorted(p for p in (ROOT / str(year)).iterdir() if p.suffix.lower() == ext)
            if matches:
                sources.append((matches[0], role))
        sources += [(ROOT / p, 'codebook') for p in pdfs if p.startswith(str(year))]
        for path, role in sources:
            landing = ('https://www.fda.gov/tobacco-products/youth-and-tobacco/national-youth-tobacco-survey-nyts'
                       if year >= 2024 else 'https://www.cdc.gov/tobacco/about-data/surveys/historical-nyts-data-and-documentation.html')
            rows.append([year, role, str(path.relative_to(ROOT)), sha(path), landing])
    with (target / 'metadata/source_files.tsv').open('w') as f:
        writer = csv.writer(f, delimiter='\t', lineterminator='\n')
        writer.writerow(['year', 'role', 'local_path', 'sha256', 'producer_landing_page'])
        writer.writerows(rows)
    for row in provenance:
        row['exported_sha256'] = sha(target / row['target'])
    (target / 'metadata/export_provenance.json').write_text(json.dumps({
        'description': 'Source and exported content hashes; source paths are relative to the research workspace.',
        'files': provenance}, indent=2) + '\n')
    # Deny by default: newly generated diagnostics and downloaded inputs remain
    # local unless a later publication manifest explicitly selects them.
    selected = sorted(str(p.relative_to(target)) for p in target.rglob('*') if p.is_file())
    selected += ['.gitignore', 'metadata/release_checksums.sha256']
    dirs = sorted({str(p) for rel in selected for p in Path(rel).parents if str(p) != '.'})
    (target / '.gitignore').write_text('# Publication allowlist; generated and downloaded files stay local.\n*\n'
        + ''.join(f'!/{d}/\n' for d in dirs)
        + ''.join(f'!/{p}\n' for p in sorted(set(selected))))
    entries = sorted(p for p in target.rglob('*') if p.is_file())
    (target / 'metadata/release_checksums.sha256').write_text(''.join(
        f'{sha(p)}  {p.relative_to(target)}\n' for p in entries))
    print(f'Created {target}: {len(entries) + 1} publication files; no source or intermediate microdata.')


if __name__ == '__main__':
    main()
