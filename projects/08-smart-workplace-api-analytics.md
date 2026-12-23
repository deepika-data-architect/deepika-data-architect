# Smart Workplace API Integrations & Engagement Analytics

*Anonymised case study based on professional experience at a smart-workplace product company (2017–2019). No confidential employer or client data, code or screenshots are included. See [`../examples/api_engagement_metrics.sql`](../examples/api_engagement_metrics.sql) for a synthetic code example.*

## Problem

A smart-workplace platform connected employees to desks, rooms and workplace services through apps and integrations. Product and business teams needed to answer simple questions — *Are people actually using the platform? Which features do they use? Where do they drop off?* — but the answers were scattered across API responses and raw event data with no consistent definitions.

## My role

Data Analyst. I built API-driven integrations, cleaned and transformed usage data, created foundational data models, and produced user-behaviour and engagement metrics for product and business stakeholders. This was my first data-modelling work, and it taught me why definitions matter.

## Architecture approach

```mermaid
flowchart LR
    A[Workplace apps & services] --> B[API-driven integrations]
    B --> C[Raw usage & event data]
    C --> D[Cleaning & transformation]
    D --> E[Foundational data model: users, spaces, events]
    E --> F[Engagement metrics layer]
    F --> G[Dashboards & reports]
    F --> H[Product decisions]
```

Design decisions:

- **Integrate through APIs, not manual extracts:** repeatable API-driven ingestion replaced ad-hoc file sharing, so data arrived in a consistent shape.
- **Clean once, centrally:** deduplication, consistent user/space identifiers and standardised event names happened in one transformation layer, not in every report.
- **Model the basics well:** foundational dimensional thinking — who (user), what (event/feature), where (space/site) and when (date/time) — made new questions easy to answer without rebuilding everything.
- **Define engagement once:** metrics such as active users, feature adoption and repeat usage were defined in one place, so product and business teams quoted the same numbers.

## Example metrics (definitions, not client data)

| Metric | Definition idea | Why it matters |
|---|---|---|
| Active users | Distinct users with at least one meaningful event in the period | Is the platform part of people's routine? |
| Feature adoption | Share of active users who used a given feature | Which features earn their place? |
| Repeat usage | Users active in consecutive periods | Is engagement sticking or fading? |
| Space utilisation signals | Bookings/check-ins per space over time | Are spaces sized and located well? |

## Tools & skills demonstrated

SQL · Python · API-driven integrations · Data cleaning & transformation · Foundational data modelling · User-behaviour analytics · Engagement metrics · Stakeholder reporting

## Results

- Consistent engagement and user-behaviour reporting for product and business teams.
- A reusable cleaned data layer and foundational model that new reports could build on.
- The modelling and metric-definition habits I still use today in enterprise data architecture.

## Interview talking points

- **"Where did your architecture thinking start?"** — Here: integrating APIs, modelling users/spaces/events cleanly, and defining metrics once so everyone trusted the same number.
- **"How do you handle messy product data?"** — Standardise identifiers and event names centrally, document definitions, and keep raw data so any metric can be traced back.
- **"How is this relevant to Data Architect roles?"** — The scale changed; the principles did not. Conformed dimensions, documented definitions and a trusted metrics layer are the same ideas I now apply to enterprise hubs.

## What I learned

Good architecture starts with good definitions. If "active user" means three things in three reports, no platform can fix the argument. Agree the meaning first, then build the pipeline.
