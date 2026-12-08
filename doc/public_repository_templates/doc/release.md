# Release preparation

This candidate is a separate local repository with its own Git history. The research workspace and its history are retained separately.

Before the first public release, finalize the author list and ORCIDs, repository URL, title, release version, and related article identifier. Create valid `CITATION.cff` and `.zenodo.json` with matching metadata; no invented authors or DOI placeholders are supplied in machine-readable citation files. Confirm the CC0 dedication for project contributions and retain the producer data-use notice.

Review the validation record, source access instructions, and publication allowlist. Refresh `metadata/release_checksums.sha256` after any final edits, excluding the checksum file itself and all Git internals. Create a GitHub repository with a new history and publish the reviewed files. Connect that repository to Zenodo before creating the release to be archived. Record the assigned DOI and cite the specific version used for the paper.

The export provenance records source and exported hashes. Changes made directly in this public repository must also be reflected in the research workspace's export inputs/templates before preparing another snapshot. Export to a new directory and review the diff against this repository; do not replace its `.git` directory.
