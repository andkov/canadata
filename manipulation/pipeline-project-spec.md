# Pipeline Project Spec

This pipeline covers Alberta's provincial Income Support caseload, real GDP
and total population. It excludes AISH, regional breakdowns and other provinces.
The client-type breakdown does not imply that cases received an employment service.

| Lane | Input | Output |
| --- | --- | --- |
| `0-ferry-income-support.R` | Alberta Open Government CSV `4f97a3ae-1b3a-48e9-a96f-f65c58526e07` and Statistics Canada tables `36-10-0222-01`, `17-10-0009-01` | Byte-preserved snapshots under `data-private/raw/` |
| `1-ellis-income-support.R` | Pinned CSV, April 2005 to June 2026 | `alberta_income_support_monthly` |
| `2-ellis-alberta-context.R` | Pinned Statistics Canada archives: GDP 2005–2025 (`v62788314`); population Q1 2005–Q4 2026 (`v15`) | `alberta_real_gdp_annual` and `alberta_population_quarterly` |

The canonical SQLite database is `data-private/derived/main-database.sqlite`.
The caseload grain is one row per month, province-wide. Ellis uses the
published total and, starting April 2012, the four mutually exclusive
client-type counts, checking coverage, uniqueness and reconciliation. The
context lane validates Alberta, units, unflagged values and period coverage, then
preserves annual and quarterly frequencies in separate tables. See the
[INPUT manifest](../data-public/metadata/INPUT-manifest.md) for source details.

For a later cross-province comparison, consider Maytree's
[Social Assistance Summaries][maytree]. Keep it in a separate annual table:
program eligibility, disability-program treatment and reporting periods
vary by jurisdiction. Do not append those counts to this monthly series.

[maytree]: https://maytree.com/changing-systems/data-measuring/social-assistance-summaries/
