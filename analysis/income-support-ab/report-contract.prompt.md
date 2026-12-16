# Report Contract: Income Support in Alberta

## Type

Report

## Date

2026-12-16

## Status

Draft for review; database inputs are provisional.

## Mission

Explain where Alberta's published Income Support caseload comes from, show
how it has changed, and place the changes alongside real GDP, population,
and selected breakdowns of the caseload.

The report also serves as a hands-on test of
[maplestats-mcp](https://github.com/dsanchezp18/maplestats-mcp) by `dsanchezp18`.

## Audience

General readers comfortable with data and policymakers who study and monitor
Income Support programs. Explain measures in plain language and distinguish
caseload monitoring from evaluation of program effectiveness.

## Data Sources

- Provisional local SQLite tables: `alberta_income_support_monthly`,
  `alberta_real_gdp_annual`, and `alberta_population_quarterly`. The configured
  manifest validation report is absent, so current output identity is unverified.
- Pinned Alberta Open Government CSV, September 3, 2026 release: directly
  read the published age, client gender, and family-composition detail for
  June 2026. Do not change the pipeline or infer missing group denominators.
- [Data primer](../data-primer-1/data-primer-1.qmd),
  [INPUT manifest](../../data-public/metadata/INPUT-manifest.md), and
  [CACHE manifest](../../data-public/metadata/CACHE-manifest.md).

## Research Questions

1. How has the monthly provincial caseload changed, overall and by client type?
2. How have real GDP and the annual average caseload moved over complete,
   comparable years?
3. How does accounting for population growth change that comparison, and
   what does the latest caseload show by age group, gender, and family composition?

## Target Graph Families

- `g1`: Monthly caseload and client-type trends.
- `g2`: Annual GDP comparisons, population-adjusted context, and descriptive
  caseload composition.

## Artifact Inventory

| ID | Type | Title |
| --- | --- | --- |
| out1 | Output | Data sources and period keys |
| out2 | Output | One reference period at each frequency |
| out3 | Output | Range of observed values |
| g1 | Graph | Alberta Income Support caseload |
| g11 | Graph | Caseload by client type |
| g2 | Graph | Income Support and real GDP |
| g21 | Graph | Income Support and real GDP relative to population |
| g22 | Graph | Who is represented in the June 2026 caseload? |

## Output Format

HTML for review.

## Scope Boundaries

Alberta only; descriptive comparisons only. No pipeline changes,
demographic population denominator estimates, individual-level linkage,
causal claims, or program effectiveness estimates. The three demographic
breakdowns are separate views, not intersections.

## Revision History

- **2026-12-16, analytical (consumed):** Restored both series in `g2` and
  `g21` and named the existing SQLite source in the provisional-data note.
  Verified two drawable series per chart for 2006–2025; Quarto rendered
  successfully. Content outside this revision was preserved.

| File | Matched Baseline SHA-256 | Resulting SHA-256 |
| --- | --- | --- |
| `income-support-ab.qmd` | `f264b5de46133b4c961978783fa2c8165f2c1c0b2dee18325b223d926cac0daa` | `ad2f4c9c6fa6683db981fab874fb04937383d228e1dcff1349babe1a61782615` |
| `income-support-ab.R` | `11069452f2bb137ed9d1f376fbcbe6d1571de780903fa2e226b0316c2dd1a00f` | `27e9e5984054adfbd4956f97d2f8890c1a26565249b95487844177cf4349a7eb` |

### g11 Line Styling

**2026-12-16, analytical presentation (consumed):** Gave each of the four
`g11` client types a distinct color and increased line width from 0.7 to
1.2. Verified four colors and the shared vertical scale; Quarto rendered
successfully. The QMD and content outside this revision were preserved.

| File | Matched Baseline SHA-256 | Resulting SHA-256 |
| --- | --- | --- |
| `income-support-ab.qmd` | `ad2f4c9c6fa6683db981fab874fb04937383d228e1dcff1349babe1a61782615` | Unchanged |
| `income-support-ab.R` | `27e9e5984054adfbd4956f97d2f8890c1a26565249b95487844177cf4349a7eb` | `c2ba4e25f475f3c14d746d6fcabd7a1903eccd9faf85e6db48f818b054edbfa6` |

### Author and MapleStats Credit

**2026-12-16, narrative-only (consumed):** Credited Andriy Koval as author
and added the hands-on test of `maplestats-mcp` by `dsanchezp18` to Mission.
Quarto rendered successfully and both credits were verified in the HTML.
Content outside the revision was preserved.

| File | Matched Baseline SHA-256 | Resulting SHA-256 |
| --- | --- | --- |
| `income-support-ab.qmd` | `ad2f4c9c6fa6683db981fab874fb04937383d228e1dcff1349babe1a61782615` | `f94d1fb1ac7e31d213a1eb0ca15ab1c6284cb6965e64f3ea59ac02f03c168a49` |
| `income-support-ab.R` | `c2ba4e25f475f3c14d746d6fcabd7a1903eccd9faf85e6db48f818b054edbfa6` | Unchanged |
