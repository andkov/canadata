# `manipulation/` Directory

This directory is the project-local implementation layer for the data pipeline. It is where the project-specific rules, lane inventory, transformation logic, and validation bindings live.

The design intent is simple:

- `.github/` stays project-agnostic and stable across projects.
- `manipulation/` holds the project-specific pipeline logic, lane sequencing, diagrams, and validator references.
- `data-public/metadata/` holds the project-specific documentation for inputs and outputs.
- `manipulation/README.md` should remain generic and not become a project diary or a project-specific specification.

The project-specific specification belongs in the actual project files, especially the numbered lane scripts and the manifest/validation documents, not in this template-level README.

This folder is meant to be adapted when a repository is cloned and customized for a new project, but the README itself should remain a stable, reusable template. The project-specific detail should live in the local lane scripts, manifests, and project contract files rather than being baked into this generic README.

In other words, the generic template gives you the operating model; the project files in this directory and in `data-public/metadata/` tell you what this project actually does.

## Why this folder exists

Files in this directory manipulate, groom, and transform project data. They typically intake raw data from `./data-public/raw` and/or `./data-private/raw` and prepare tidy, analysis-ready objects for downstream scripts and reports.

The most useful mental model is: a project does not need a monolithic script; it needs a small set of clearly named lanes that make the data movement and transformation steps explicit and reviewable.

For a simple project, a single Ferry and Ellis stage may be enough. For a larger project, you usually add multiple numbered lanes that correspond to different data sources, intermediate products, or analytic tables.

## Typical project flow

For a simple project, the logic is often:

- raw data enters from a file or data source
- a Ferry lane minimally transports and stages it
- an Ellis lane standardizes, recodes, derives, and validates analysis-ready data
- a literate script or report consumes the resulting rectangle

This is the same pattern illustrated by the classic skeleton examples below.

![](images/flow-skeleton-car.png)

The script `./manipulation/car-ellis.R` digests a raw `.csv` file from `./data-public/raw` and creates a clean data object, so-called *analysis-ready rectangle*. This object becomes the starting point for a literate script or report that renders the project deliverable. The [ellis and scribe patterns](https://ouhscbbmc.github.io/data-science-practices-1/patterns.html) are often combined in the same workflow.

A more realistic project usually involves multiple data sources or multiple analytic views, such as person-level and county-level data. In that case, the project-specific folder often branches into separate rectangles optimized for different tasks.

![](images/flow-skeleton-02.png)

![](images/flow-skeleton.png)

The point is not the exact naming, but the discipline: centralize pipeline logic, document the lineage, and keep analysis scripts cleaner and more reproducible.

---

# Project-agnostic vs project-specific

When adapting this repository to a new project, the boundary is important:

## Project-agnostic layer

Files under `.github/` should remain generic and reusable. They define the operational model, instructions, and system-level patterns, but do not lock the project to any one data source, taxonomy, or domain.

This README is intentionally part of that stable, generic layer.

## Project-specific layer

Files under `manipulation/` and `data-public/metadata/` should define the actual implementation for this project.

This project-local layer should answer questions such as:

- Which source systems are being imported?
- What datasets are staged?
- Which transformations are analytical versus technical?
- What is the canonical analysis-ready output?
- How is validation documented and enforced?

This distinction is the core of the Pipeline Engineer workflow: the project-agnostic harness guides the method, while the local project folder describes the actual operational decisions.

---

# Required local artifacts

The Pipeline Engineer should treat these files as the local contract for the project:

- `manipulation/pipeline-project-spec.md`
- `manipulation/pipeline-validation.dcf`
- `manipulation/pipeline.md`
- `data-public/metadata/INPUT-manifest.md`
- `data-public/metadata/CACHE-manifest.md`

This README is intentionally not included in that project-specific contract list, because its purpose is generic and stable. The project-specific details should be carried by the lane scripts and the manifest/validation documents, which vary from project to project.

These files should be maintained together. If a lane changes, the project contract may need updating too.

---

# Stable implementation principles

Every implementation cycle should maintain the following:

1. At least one numbered Ferry lane in `manipulation/`.
2. At least one numbered Ellis lane in `manipulation/`.
3. A canonical architecture diagram in `manipulation/pipeline.md`.
4. A human-validated `INPUT-manifest.md`.
5. A `CACHE-manifest.md` tied to a real canonical output target.
6. A working validation binding in `manipulation/pipeline-validation.dcf`.

These are the minimum conditions for a trustworthy pipeline.

---

# Ferry and Ellis patterns

This directory contains two core data manipulation patterns that form the backbone of reproducible research data pipelines: **Ferry** and **Ellis**. These patterns provide a disciplined way to separate transport from transformation.

## Ferry Pattern

The Ferry Pattern transports source data into project staging with minimal semantic change.

This is the appropriate place for:

- database extraction
- source-side scope filters
- technical normalization such as encoding fixes
- column cleaning and safe coercions
- durable staging writes

This is not the place for:

- taxonomy or factor recoding
- analytical variable derivation
- outcome construction
- semantic filtering based on business rules

A good Ferry lane is faithful, documented, and boring: it moves data without changing its meaning.

## Ellis Pattern

The Ellis Pattern transforms staged data into analysis-ready outputs.

This is the appropriate place for:

- joins across staged tables
- variable derivation
- recoding and factor creation
- missing-data handling
- validation checks and diagnostics
- assembly of final analytic rectangles

The Ellis layer is where project-specific meaning is applied.

---

# How to customize this folder for a new project

When cloning or adapting this repository, use the following sequence.

## 1. Define the project boundary

Decide:

- what source systems are in scope
- what the canonical staging tables are
- what the final analysis-ready objects are
- which reports or models they feed

This usually becomes the first version of `manipulation/pipeline-project-spec.md`.

## 2. Create numbered lanes

Use a numbered naming convention such as:

- `1-ferry-source-a.R`
- `2-ferry-source-b.R`
- `3-ellis-combined.R`
- `4-ellis-analytic-table.R`

The ordering should reflect execution flow, not arbitrary file creation order.

## 3. Separate technical and analytical work

A reliable project structure makes the handoff explicit:

- Ferry lanes: transport and stage
- Ellis lanes: recode, derive, validate, and prepare

If a transformation changes meaning, it belongs in Ellis. If it only prepares data for compatibility or movement, it belongs in Ferry.

## 4. Keep the local project contract in sync

As lanes evolve, update the companion documents:

- `manipulation/pipeline-project-spec.md` for lane and artifact contracts
- `manipulation/pipeline-validation.dcf` for validation binding
- `manipulation/pipeline.md` for diagram and execution overview
- `data-public/metadata/INPUT-manifest.md` for incoming data definition
- `data-public/metadata/CACHE-manifest.md` for the canonical output contract

The docs should explain what the pipeline does, not just what files exist.

## 5. Validate before claiming the pipeline is ready

Every stage should answer a simple set of questions:

- Do the expected inputs exist?
- Was the row count or record-level behavior as expected?
- Were all required columns present?
- Did any values silently change meaning?
- Does the output match the documented manifest?

If the answer is uncertain, the stage is not done.

---

# Operational guidance for a Pipeline Engineer

The Pipeline Engineer is responsible for making the project locally intelligible and reproducible. The job is not to produce a single magical script; it is to build a durable, explainable data flow.

## Good local practice

- make lane responsibilities explicit
- keep project-specific logic local to this directory
- preserve source fidelity in Ferry lanes
- apply domain meaning intentionally in Ellis lanes
- document assumptions, exclusions, and output contracts
- keep a minimal but reliable architecture diagram

## Typical lane pattern

```r
# Example pattern only
# 1. load source data
# 2. validate required columns
# 3. apply technical cleaning
# 4. write staged output
# 5. record lineage or metadata
```

A well-structured project will usually grow into a set of reusable patterns rather than a collection of undifferentiated scripts.

---

# Example workflows

## Simple project

```text
Source data → Ferry lane → staged rectangle → Ellis lane → analysis-ready output
```

## Multi-source project

```text
Source A → ferry → staging → ellis → clean_a
Source B → ferry → staging → ellis → clean_b
Source C → ferry → staging → ellis → clean_c
        ↓
      combined analysis-ready dataset
```

This is the generic template for adapting the repo to a new project: start small, separate transport from transformation, and add structure as the project grows.

---

# Quick reference

| Aspect | Ferry | Ellis |
|--------|-------|-------|
| Purpose | Transport raw data | Transform to analysis-ready data |
| Input | WAREHOUSE, APIs, files | Staging outputs, raw files |
| Output | Staging tables or files | Project schema, analytic tables, manifests |
| Transformations | Technical only | Semantic + analytical |
| Documentation | transport log and lineage | complete data dictionary |
| Quality focus | integrity and movement | content quality and validity |
| Naming | `{n}-ferry-{domain}.R` | `{n}-ellis-{domain}.R` |

---

# Final objective

The goal of this directory is not to hardcode the structure of one project; it is to provide a practical, reusable local framework for any project that needs a disciplined data pipeline.

When this folder is customized well, a new analyst can answer, without guesswork:

- where the inputs come from,
- what each lane is doing,
- which outputs are canonical,
- how the project is validated,
- and how to extend the pipeline without breaking the project contract.

That is the standard this directory should meet.
