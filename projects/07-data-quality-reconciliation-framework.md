# Reusable Data Quality & Reconciliation Framework

*Anonymised case study based on professional experience. No confidential employer or client data, code or screenshots are included. See [`../examples/reconciliation_control_totals.sql`](../examples/reconciliation_control_totals.sql) for a synthetic code example.*

## Problem

Data arrived from several enterprise systems — SAP, SAP MDG master data and an Infor EAM asset system. Each load could look successful while still being wrong: missing records, duplicate keys, changed codes, or totals that did not match the source.

Checking every table by hand does not scale. The team needed one reusable framework: the same checks, run the same way, on every load, with clear evidence when something failed.

## My role

Senior Data Analyst working in an architecture-focused capacity. I designed reusable data-quality, MDM and reconciliation frameworks, source-to-target mappings, metadata analysis and data harmonisation rules for enterprise data-hub work.

## Architecture approach

```mermaid
flowchart LR
    A[SAP sources] --> D[Staging loads]
    B[SAP MDG master data] --> D
    C[Infor EAM asset data] --> D
    D --> E[Profiling: keys, grain, duplicates]
    E --> F[Rule engine: quality checks]
    F --> G[Reconciliation: counts & control totals]
    G -->|pass| H[Curated hub tables]
    G -->|fail| I[Quarantine + exception report]
    I --> J[Steward review & source fix]
    J --> D
    H --> K[Power BI & business consumers]
    F -. results .-> L[Quality scorecard]
    G -. results .-> L
```

How the framework works:

- **Profile before you load:** check keys, grain, null rates, duplicates and code values in each source, so rules are based on real data, not assumptions.
- **Rules as data, not scattered code:** each check has a name, table, rule, severity and owner. New tables reuse the same check types instead of new one-off scripts.
- **Quality dimensions:** completeness (required fields present), uniqueness (no duplicate business keys), validity (codes in an agreed list), consistency (same entity, same values across systems) and timeliness (data arrived when expected).
- **Reconciliation on every load:** compare source and target record counts and control totals, and check that every source key is accounted for — loaded, quarantined, or explained.
- **Quarantine, never silent drops:** failed records are kept with a clear failure reason, so stewards can fix them at source and replay the load.
- **Scorecard, not surprises:** pass/fail results are published per load, so business users can see whether today's data can be trusted before they use it.

## Example checks

| Check | What it proves | Action on failure |
|---|---|---|
| Row-count reconciliation | No records lost or duplicated between source and hub | Stop publish, investigate load |
| Control-total match | Key numeric totals agree source vs target | Quarantine batch, notify owner |
| Business-key uniqueness | One row per asset / site / equipment key | Quarantine duplicates for steward review |
| Referential integrity | Every asset points to a valid site / master record | Hold record until master data arrives |
| Code validity | Status and type codes use agreed values | Map or quarantine, update mapping |

## Tools & skills demonstrated

SQL · Python · Data profiling · Source-to-target mapping · SAP MDG · Profisee MDM concepts · Metadata management · Data harmonisation · Data governance & quality · Power BI scorecards

## Results

- One reusable pattern for quality and reconciliation instead of separate manual checks per table.
- Failed records became visible and fixable, instead of silently missing from reports.
- Business users gained evidence — counts, totals and scorecards — that hub data matched its sources.

## Interview talking points

- **"How do you know a load is correct?"** — Reconciliation: source vs target counts, control totals and key-level accounting on every load, with quarantine for anything unexplained.
- **"How do you make quality checks reusable?"** — Parameterised rule types (completeness, uniqueness, validity, referential) stored as configuration with severity and owner, so onboarding a new table is configuration, not new code.
- **"What do you do with bad records?"** — Never drop them silently. Quarantine with a reason, route to a steward, fix at source, replay.

## What I learned

Trust is a feature you design. When quality results are visible on every load, business teams stop building private copies of the data — and architects spend their time improving models instead of arguing about whose number is right.
