# CACHE Manifest

The three analysis tables below reside in `data-private/derived/main-database.sqlite`.
Observed facts are from the December 16, 2026 build. See the
[INPUT manifest](INPUT-manifest.md) for publisher citations and licences.

## Alberta Income Support Monthly

`alberta_income_support_monthly` contains **255 rows**, one per Alberta reference
month from April 2005 to June 2026, with no gaps or duplicate months.
The build metadata is stored separately in `alberta_income_support_monthly_build`.
Counts are households receiving Alberta Income Support, not individuals,
employment-service participants, or all social assistance programs. Do not sum
monthly counts to estimate unique households served over a year.

| Column | SQLite Type | Definition | Observed Range | Missing Rows |
| --- | --- | --- | --- | --- |
| `month` | TEXT | Reference month, stored as the first day in `YYYY-MM-DD` form; unique key. | `2005-04-01` to `2026-06-01` | 0 |
| `total_cases` | INTEGER | Published provincial total, using the legacy total through March 2012 and the client-type total thereafter. | 24,205 to 62,193 | 0 |
| `bfe_cases` | INTEGER | Barriers to Full Employment. | 15,971 to 23,149 | 84 |
| `etw_working_cases` | INTEGER | Expected to Work, working. | 1,116 to 3,703 | 84 |
| `etw_available_cases` | INTEGER | Expected to Work, not working and available for work. | 5,425 to 28,102 | 84 |
| `etw_unavailable_cases` | INTEGER | Expected to Work, not working and unavailable for work. | 7,067 to 13,763 | 84 |

The four client-type series are not published in this snapshot before April
2012, so Ellis stores `NULL`, not zero, for those months. In all 171 months
with a breakdown, its four counts sum to the provincial total. In June 2026,
the database records 59,116 cases: 19,777 BFE and 39,339 across the three ETW
categories.

## Alberta Real GDP Annual

`alberta_real_gdp_annual` contains **21 rows**, one per calendar year, with
no gaps or duplicate years. The source values are already in millions.

| Column | SQLite Type | Definition | Observed Range | Missing Rows |
| --- | --- | --- | --- | --- |
| `year` | INTEGER | Calendar reference year; unique key. | 2005 to 2025 | 0 |
| `real_gdp_millions_2017_cad` | INTEGER | Expenditure-based GDP at market prices, in millions of chained 2017 Canadian dollars. | 253,330 to 381,663 | 0 |

## Alberta Population Quarterly

`alberta_population_quarterly` contains **88 rows**, one per quarter, with
no gaps or duplicate quarters. These are point-in-time estimates for all ages,
not counts of households. The latest estimate is **5,117,816** on October 1, 2026.

| Column | SQLite Type | Definition | Observed Range | Missing Rows |
| --- | --- | --- | --- | --- |
| `quarter_start` | TEXT | Reference date on the first day of a calendar quarter (`YYYY-MM-DD`); unique key. | `2005-01-01` to `2026-10-01` | 0 |
| `population_persons` | INTEGER | Estimated Alberta population, in persons. | 3,276,908 to 5,117,816 | 0 |

The two Statistics Canada tables share provenance in `alberta_context_build`.
For comparisons, aggregate the monthly caseload to the intended calendar
period before joining. Do not sum population stocks or treat annual GDP as a
monthly measure. Cases per 1,000 residents would compare households with persons;
it would not measure the share of people receiving Income Support.
