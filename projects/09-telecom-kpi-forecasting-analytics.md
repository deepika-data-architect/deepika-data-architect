# Telecom KPI Framework & Forecasting Analytics

*Anonymised case study based on professional experience. No confidential employer or client data, code or screenshots are included. This project focuses on the KPI and forecasting layer; the cloud migration itself is covered in [Telecom Cloud Data Migration](05-telecom-cloud-migration.md).*

## Problem

Telecom business teams relied on KPI reporting and forecasting dashboards, but the logic behind the numbers lived inside very large legacy production queries — some over **6,000 lines**. Metrics were calculated differently in different places, queries were slow, and nobody could easily explain or change a KPI definition without risking a report.

The business needed a KPI framework: definitions agreed once, calculated consistently, fast enough to use, with forecasting built on top.

## My role

Senior Data Analyst. I analysed legacy query logic, rebuilt complex production queries, designed KPI frameworks, and built forecasting dashboards on AWS cloud analytics pipelines (S3, Glue, Lambda, API Gateway, CloudWatch).

## Architecture approach

```mermaid
flowchart LR
    A[Legacy telecom data] --> B[AWS ingestion: S3, Glue, Lambda]
    B --> C[Harmonised dimensional model]
    C --> D[KPI framework layer: definitions once]
    D --> E[Forecasting dashboards]
    D --> F[KPI reporting]
    G[CloudWatch monitoring] -. watches .-> B
    H[API Gateway] -. serves .-> E
```

How I approached it:

- **Read the legacy logic like a contract:** 6,000+ line queries encode years of business rules. I traced joins, filters and calculations to understand what each KPI truly meant before rebuilding anything.
- **Define KPIs once, in a shared layer:** each metric got one documented definition — grain, filters, numerator/denominator, owner — calculated in one place and reused by every dashboard.
- **Rebuild for performance:** better join strategies, set-based logic and partitioning awareness replaced fragile, slow query patterns.
- **Forecast on trusted history:** forecasting dashboards were built on the harmonised KPI history, so forecasts and actuals used identical definitions and could be compared fairly.
- **Monitor the pipelines:** CloudWatch visibility on AWS jobs meant failures were seen quickly instead of discovered by business users.

## Results

- Improved complex query performance by **60%**.
- Consistent KPI definitions across reporting, reducing arguments and reconciliation effort between teams.
- Forecasting dashboards the business could compare directly against actuals, because both used the same KPI layer.

## Tools & skills demonstrated

AWS (S3, Glue, Lambda, API Gateway, CloudWatch) · SQL performance tuning · Python · Dimensional modelling · KPI framework design · Forecasting dashboards · Legacy logic analysis

## Interview talking points

- **"How do you untangle a 6,000-line query?"** — Start from the output: identify the grain and each KPI's definition, trace one metric at a time, rebuild in tested layers, and reconcile old vs new results before switching over.
- **"How do you stop KPI definitions drifting?"** — One shared metrics layer with documented definitions and owners; dashboards consume it, they do not recalculate it.
- **"Where did the 60% performance gain come from?"** — Understanding the data first — grain, join keys, partitioning — then set-based rewrites instead of row-by-row patterns, verified by comparing results before and after.

## What I learned

A KPI is a business agreement expressed in SQL. The architect's job is to make that agreement explicit, calculate it once, and make it fast — then forecasting and reporting both become trustworthy.
