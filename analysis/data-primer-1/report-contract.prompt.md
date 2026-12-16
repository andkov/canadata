# Report Contract: data-primer-1

## Type
Data Primer

## Date
2026-12-16 | Last updated: 2026-12-16

## Status
draft

## Mission
Document the provenance, structure, grain, coverage, variables, and limitations of the Alberta Income Support caseload and its GDP and population context tables. Explain how published source data moves through the Ferry and Ellis lanes into the project database, while keeping unverified output clearly distinguished from analysis-ready data.

## Audience

The primary audience is general readers with an interest in data and analysis.
The primer also serves policymakers who study how Income Support programs
operate and monitor their effectiveness.

Lead with what the published counts measure and how to interpret them. Keep
database fields and pipeline details in the technical reference sections.
Distinguish changes in caseload, which the series can describe, from program
effectiveness, which these data alone cannot establish.

## Data Sources

### Primary
- `alberta_income_support_monthly` — province-wide monthly Income Support household caseload and published client-type counts.
- `alberta_real_gdp_annual` — Alberta annual expenditure-based real GDP.
- `alberta_population_quarterly` — Alberta quarterly population estimates for all ages.

### Supporting
- `data-public/metadata/INPUT-manifest.md` — source publishers, releases, pinned snapshots, licenses, and selected source series.
- `data-public/metadata/CACHE-manifest.md` — documented output tables, columns, coverage, and caveats.
- `manipulation/pipeline-project-spec.md` — intended scope, transformations, and data grains.
- `manipulation/pipeline-validation.dcf` — configured output and validation-report bindings.
- `ai/project/glossary.md` — project and pipeline terminology.

## Research Questions
1. What are the publishers, source releases, and transformations behind the three analysis tables?
2. What does each row represent, and what periods, units, variables, and gaps are documented?
3. What can and cannot be inferred when comparing household caseloads with annual GDP and quarterly population?
4. What evidence is needed before these database outputs can be treated as current and analysis-ready?

## Target Graph Families

No graphs are planned for this data primer.

## Artifact Inventory

No graph, table, figure, or output artifacts have been assigned yet.

## Output Format
HTML

## Scope Boundaries

### Included
- Alberta's provincial Income Support monthly caseload, annual real GDP, and quarterly total population.
- Source provenance, pipeline stages, documented grains, variable definitions, coverage, and comparison caveats.

### Excluded
- AISH as a separate caseload series, regional breakdowns, other provinces, and person-level demographics.
- Inferential or causal claims about relationships between Income Support, GDP, and population.

## Notes
- The configured validation report at `data-private/derived/manifest-validation/validation-report.md` was not present when this draft was started. Output identity and manifest fingerprint therefore remain unverified; manifest facts are documentation, not proof that the current database is analysis-ready.
- The Income Support data counts households, while population counts persons. Any rate using these different units must be labeled as a descriptive comparison, not the share of people receiving Income Support.
- The author identified age groups, gender, and family composition as priority lenses for the report. The pinned Alberta source snapshot includes these breakdowns, but the current Ellis output retains only the total and four client-type counts. The current population table is an all-ages total and does not provide matched group denominators.
