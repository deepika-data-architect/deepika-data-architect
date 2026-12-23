# Databricks Lakehouse Architecture

*Anonymised case study based on professional experience. No confidential employer or client data, code or screenshots are included. See [`../examples/pyspark_medallion_delta_example.py`](../examples/pyspark_medallion_delta_example.py) for a synthetic code example.*

## Problem

Analytics teams needed a scalable platform that could ingest data from many sources, keep it governed and trustworthy, and serve both reporting and advanced analytics — without maintaining separate copies for every use case.

## Architecture approach: medallion layers

Think of it like a kitchen: **Bronze** is raw vegetables from the market, **Silver** is cleaned and cut, **Gold** is the ready dish served to guests.

```mermaid
flowchart LR
    A[Source systems] --> B[Bronze: raw Delta tables]
    B --> C[Silver: cleaned, conformed, quality-checked]
    C --> D[Gold: business-ready models]
    D --> E[Power BI / Grafana]
    D --> F[Analytics & ML consumers]
    G[Unity Catalog: access, lineage, audit] -. governs .-> B
    G -. governs .-> C
    G -. governs .-> D
```

Design principles:

- **Bronze** keeps data as received, with ingestion metadata, so any load can be replayed or audited.
- **Silver** applies business rules, deduplication, conformed keys and data-quality checks.
- **Gold** holds dimensional models and aggregates shaped for specific business questions.
- **Delta Lake** provides ACID transactions, schema enforcement and time travel, so bad loads can be rolled back and history is preserved.
- **Unity Catalog** centralises access control, lineage and auditing across all layers.
- **Idempotent pipelines:** re-running a load never creates duplicates; incremental processing keeps costs predictable.

## Skills demonstrated

Databricks · Delta Lake · Unity Catalog · PySpark · SQL · Dimensional modelling · Data governance · Data quality

## What I learned

A lakehouse succeeds when governance is designed in from day one — cataloguing, access control and quality checks are architecture, not afterthoughts. Clear layer responsibilities also make pipelines far easier to debug and explain to stakeholders.
