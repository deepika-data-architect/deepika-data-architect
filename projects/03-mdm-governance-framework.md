# MDM & Data Governance Framework

*Anonymised case study based on professional experience. No confidential employer or client data, code or screenshots are included. See [`../examples/sql_data_quality_checks.sql`](../examples/sql_data_quality_checks.sql) for synthetic example checks.*

## Problem

The same business entities — assets, sites, equipment, organisations — were described differently across systems. Reports disagreed, joins failed, and nobody could say which record was correct. Master data needed a single trusted version: a **golden record**.

## Architecture approach

```mermaid
flowchart LR
    A[Source system A] --> D[Matching & deduplication]
    B[Source system B] --> D
    C[Source system C] --> D
    D --> E[Survivorship rules]
    E --> F[Golden record]
    F --> G[Data hub & reporting]
    H[Stewardship workflow] -. reviews exceptions .-> D
    I[Quality rules & scorecards] -. monitors .-> F
```

Framework elements:

- **Master vs reference data:** agree which entities are mastered centrally and which are shared reference lists.
- **Matching:** deterministic keys first, then rule-based matching on names, codes and attributes.
- **Survivorship:** documented rules for which source wins for each attribute, so the golden record is explainable.
- **Stewardship:** named data owners and stewards review exceptions; governance is a human process supported by tooling such as SAP MDG and Profisee.
- **Data-quality dimensions:** completeness, accuracy, consistency, uniqueness, validity and timeliness, measured with reusable checks and scorecards.
- **Metadata and glossary:** business definitions published alongside the data so consumers can trust and correctly use it.

## Skills demonstrated

SAP MDG · Profisee MDM · Data governance · Data quality frameworks · Metadata management · Reconciliation · SQL

## What I learned

MDM is 20% tooling and 80% agreement: ownership, definitions and survivorship rules. When business stewards are involved early, adoption is high and the golden record stays trusted.
