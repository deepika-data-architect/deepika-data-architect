# Telecom Cloud Data Migration

*Anonymised case study based on professional experience. No confidential employer or client data, code or screenshots are included.*

## Problem

Legacy telecom reporting ran on ageing on-premise processes with very large, complex production queries — some over **6,000 lines** — that were slow, fragile and hard to change. The business needed cloud analytics pipelines with KPI frameworks and forecasting dashboards it could trust.

## Architecture approach

```mermaid
flowchart LR
    A[Legacy telecom sources] --> B[Cloud ingestion AWS]
    B --> C[Transformation & modelling]
    C --> D[KPI framework layer]
    D --> E[Forecasting dashboards]
    D --> F[Business reporting]
```

What I did:

- Analysed legacy logic and re-expressed it as maintainable cloud pipelines on AWS.
- Rebuilt complex production queries with better join strategies, partitioning awareness and set-based logic.
- Designed KPI definitions once, in a shared layer, so every dashboard calculated metrics the same way.
- Built forecasting dashboards on top of the harmonised KPI layer.

## Results

- Improved query performance by **60%**.
- Consistent KPI definitions across reporting, reducing reconciliation effort between teams.
- A migration pattern the team could reuse for further legacy workloads.

## Skills demonstrated

AWS (S3, Glue, Lambda) · SQL performance tuning · Python · Dimensional modelling · KPI framework design · Power BI · Legacy modernisation

## What I learned

Migration is not lift-and-shift. The value comes from understanding the business logic buried in legacy queries, simplifying it, and defining metrics once — performance and trust both follow from that.
