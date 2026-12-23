# Oil & Gas Enterprise Data Hub

*Anonymised case study based on professional experience. No confidential employer or client data, code or screenshots are included.*

## Problem

Operational and asset data lived across multiple enterprise systems, including SAP, master-data tooling and enterprise asset management (EAM). Business teams needed one trusted, consistent view for reporting and decision-making — without each team building its own conflicting version of the truth.

## My role

Senior Data Analyst working in an architecture-focused capacity: data modelling, source-to-target mapping, integration logic, data-quality and reconciliation design, and metadata analysis.

## Architecture approach

```mermaid
flowchart LR
    A[SAP systems] --> D[Staging & profiling]
    B[SAP MDG master data] --> D
    C[Infor EAM asset data] --> D
    D --> E[Harmonised data model]
    E --> F[Data quality & reconciliation]
    F --> G[Curated data hub]
    G --> H[Power BI reporting]
    G --> I[Business consumers]
```

Key design decisions:

- **Profile first:** understand each source's keys, grain, duplicates and data-quality issues before modelling.
- **Source-to-target mapping as a contract:** every target field documented with source, business rule, transformation and owner.
- **Harmonised model:** common entities and conformed dimensions so data from different systems can be joined consistently.
- **Reconciliation built in:** record counts and control totals checked between source and hub on every load.
- **Metadata and lineage:** definitions documented so business users know what each field means and where it came from.

## Skills demonstrated

Dimensional modelling · Source-to-target mapping · SAP MDG · Profisee MDM concepts · Data harmonisation · Data quality & reconciliation · Metadata management · SQL · Power BI

## What I learned

Enterprise architecture is mostly about trust: clear definitions, documented rules and visible quality checks matter as much as the technology. The hardest problems are usually semantic — the same asset or site described differently in different systems — not technical.
