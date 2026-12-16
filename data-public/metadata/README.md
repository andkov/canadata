# Metadata Directory

This directory contains documentation about project data assets and their structure.

`INPUT-manifest.md` describes data entering the pipeline. `CACHE-manifest.md` describes data
produced by the Ellis transformation. Update these manifests when their corresponding data assets
change.

## Ellis-to-Composing Handoff

Before using a canonical Ellis output for analysis, consult these project-local sources:

- `manipulation/pipeline-project-spec.md` identifies the canonical output and its intended grain.
- `manipulation/pipeline-validation.dcf` binds the output, `CACHE-manifest.md`, and validation
  report. The binding must provide a stable dataset identity: a fingerprint for Parquet, or a
  project-defined identity query for a database target.
- The report path declared by that binding (default:
  `data-private/derived/manifest-validation/validation-report.md`) records the verdict and the
  identities of the output and manifest that were checked.
- `data-public/metadata/CACHE-manifest.md` documents the output schema.

The project specification, binding, canonical output, or report may not exist in a fresh clone.
That means the canonical handoff is **not configured yet**, not that validation failed. Point the
project owner to Pipeline Bootstrap to configure it; do not invent a target or run validation
without authorization.

A report's `PASS` means only that the manifest's documented columns matched the bound target at
validation time. Before treating the output as current, verify that its dataset identity and the
manifest fingerprint in the report match the current output and manifest. If they differ, or
current identity cannot be verified, the evidence is stale or unverified; rerun validation only
when authorized. This check does not certify analytical assumptions.

`NEEDS ATTENTION` blocks canonical use unless the named project owner records an exception in
`manipulation/pipeline-project-spec.md`, tied to the exact dataset identity and manifest
fingerprint, with a reason and approval date. `FAIL` blocks the handoff. Exploratory work may use
explicitly identified provisional data, but must not describe it as analysis-ready.

The `INPUT-manifest.md`, `manipulation/pipeline.md`, and any data primer are optional supporting
references for this handoff. They do not replace the required specification, binding, manifest,
and matching validation evidence.

## No Protected Information

Files with PHI should **not** be stored in a GitHub repository, even a private GitHub repository.  We recommend using an enterprise database (such as MySQL or SQL Server) to store the data, and read & write the information to/from the software right before and after it's used.  If a database isn't feasible, consider storing the files in [`data-private/`](../../data-private/), whose contents are not committed to the repository; a line in [`.gitignore`](../../.gitignore) keeps the files uncommitted/unstaged.  However, there could be some information that is sensitive enough that it shouldn't even be stored locally without encryption (such as PHI).
