# INPUT Manifest

## Alberta Income Support Caseload

Source: Alberta Assisted Living and Social Services, [Income Support Caseload][source].
Package ID: `e1ec585f-3f52-40f2-a022-5a38ea3397e5`; CSV resource ID:
`4f97a3ae-1b3a-48e9-a96f-f65c58526e07`. The publisher lists quarterly updates.
This pipeline pins the September 3, 2026 release, retrieved December 16, 2026 UTC.
Reuse is governed by the [Open Government Licence – Alberta][licence].

Ferry stages the original [CSV][csv] unchanged at
`data-private/raw/income-support-caseload-2026-06.csv`. The snapshot contains
4,063 data records and 224,478 bytes; MD5: `821b8a77db00f78deef0308efd139204`.
There are no query filters. Reference periods run from April 2005 through June 2026.

| Source Field | Meaning |
| --- | --- |
| `Ref_Date` | Month in `YY-Mmm` format, e.g. `26-Jun`. |
| `Geography` | Publisher geography label; all rows say `Alberta`. Regional labels are stored in `Measure`. |
| `Measure Type` | Breakdown, such as total caseload, client type, family composition, age, gender or region. |
| `Measure` | Published series or category label within the breakdown. |
| ` Value ` | Published count as text, with optional thousands separators. The raw file also contains dash markers outside the series selected by Ellis. |

Rows are reported by month, geography label, measure type and measure. This
combination is unique for the series used by Ellis, but the full source repeats
the November 2020 family composition total. A case is a household, not a person.

## Statistics Canada Context

Source: Statistics Canada, [Open Licence][statcan-licence]. Ferry retrieved the
complete English CSV archives on December 16, 2026 UTC and preserves them
unchanged under `data-private/raw/`. Ellis selects Alberta and the reference
windows below. The selected rows are keyed by `VECTOR` and `REF_DATE`, and
have no status, symbol or termination markers in these snapshots.

| Source | Release | Selected Window and Units |
| --- | --- | --- |
| [Table 36-10-0222-01][gdp], vector `v62788314` | November 5, 2026 | 2005–2025, annual expenditure-based GDP at market prices, millions of chained 2017 Canadian dollars. |
| [Table 17-10-0009-01][population], vector `v15` | December 16, 2026 | January 2005–October 2026, quarterly population estimates for all ages, in persons. |

| Staged Archive | CSV Member | Bytes | MD5 |
| --- | --- | --- | --- |
| [`statcan-36100222-2026-11-05.zip`][gdp-zip] | `36100222.csv` | 2,397,522 | `f906c01b3ad58f5eb9eaa038eef80b57` |
| [`statcan-17100009-2026-12-16.zip`][population-zip] | `17100009.csv` | 30,938 | `035ce591b2dacc65bee1ab66f50a3cdf` |

[source]: https://open.alberta.ca/opendata/income-support-caseload-alberta
[licence]: https://open.alberta.ca/licence
[csv]: https://open.alberta.ca/dataset/e1ec585f-3f52-40f2-a022-5a38ea3397e5/resource/4f97a3ae-1b3a-48e9-a96f-f65c58526e07/download/is-aggregated-data-april-2005-jun-2026.csv?download=1
[statcan-licence]: https://www.statcan.gc.ca/en/reference/licence
[gdp]: https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=3610022201
[population]: https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=1710000901
[gdp-zip]: https://www150.statcan.gc.ca/n1/tbl/csv/36100222-eng.zip
[population-zip]: https://www150.statcan.gc.ca/n1/tbl/csv/17100009-eng.zip

