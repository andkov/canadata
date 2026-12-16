# Income Support Pipeline

```text
Alberta Open Government CSV + Statistics Canada ZIPs
  -> 0 Ferry: checksum-verified source snapshots
    -> 1 Ellis: monthly caseload and client groups
    -> 2 Ellis: annual real GDP and quarterly population
  -> data-private/derived/main-database.sqlite
```

Run these commands from the project root with `config`, `DBI` and `RSQLite`
installed. The lanes are also registered in `flow.R`.

```powershell
Rscript --vanilla manipulation\0-ferry-income-support.R
Rscript --vanilla manipulation\1-ellis-income-support.R
Rscript --vanilla manipulation\2-ellis-alberta-context.R
```

Ferry reuses verified local snapshots in `data-private/raw/` when present.
To adopt a new release,
review the source contract and update the URL, checksum, snapshot path and
coverage settings in `config.yml`; then rebuild and refresh both manifests.
Each Ellis lane replaces only its own SQLite tables in a transaction and
records its build ID, build time in UTC and source checksums.

The bundled CACHE validator supports SQL Server and Parquet, not SQLite.
For SQLite, use the records in `pipeline-validation.dcf` and compare each
table's `PRAGMA table_info` output against its section in the
[CACHE manifest](../data-public/metadata/CACHE-manifest.md). Verify period
coverage, null counts and the client-type totals against the recorded build IDs.
