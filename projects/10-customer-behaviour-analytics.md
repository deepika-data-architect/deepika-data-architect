# Customer Behaviour Analytics

*Anonymised case study based on professional experience at a smart-workplace product company (2017–2019). No confidential employer or client data, code or screenshots are included. See [`../examples/customer_segmentation.sql`](../examples/customer_segmentation.sql) for a synthetic code example. Related: [Smart Workplace API Analytics](08-smart-workplace-api-analytics.md).*

## Problem

Product teams knew how many people signed up, but not how customers actually behaved: who came back, who quietly stopped using the platform, which features created habits, and where new users dropped off. Without behaviour analysis, every product decision was a guess.

## My role

Data Analyst. I cleaned and transformed user-behaviour and engagement data, built foundational data models (users, events, spaces, dates), and produced behaviour and engagement metrics for product and business stakeholders using SQL, Python and dashboard reporting.

## Architecture approach

```mermaid
flowchart LR
    A[Apps & API events] --> B[Raw event data]
    B --> C[Cleaning: IDs, event names, duplicates]
    C --> D[Model: dim_user, dim_date, fact_events]
    D --> E[Behaviour layer: segments, funnels, retention]
    E --> F[Power BI / reports]
    E --> G[Product decisions]
```

Design decisions:

- **One event model:** every meaningful action (sign-up, first booking, repeat use) became a standard event with user, time and context — so behaviour questions were answered the same way every time.
- **Segments by behaviour, not labels:** group users by what they do — new, active, power users, at-risk, lapsed — using recency, frequency and feature breadth. Segments must be explainable in one sentence.
- **Funnel thinking:** track the steps from sign-up → first meaningful action → repeat use, and measure drop-off at each step before blaming "low engagement".
- **Retention thinking:** cohort users by start week/month and watch how many are still active later; this separates a product problem from a marketing problem.
- **Definitions first:** "active", "retained" and "lapsed" were defined once and documented, so teams did not argue about numbers.

## Example behaviour metrics (definitions, not client data)

| Metric | Definition idea | Decision it supports |
|---|---|---|
| Activation rate | New users who do a first meaningful action | Is onboarding working? |
| Retention by cohort | Share of a cohort still active after N weeks | Does the product keep value? |
| At-risk users | Previously active, now inactive for a defined window | Who needs re-engagement? |
| Feature breadth | Distinct features used per active user | Are habits forming? |
| Funnel drop-off | Users lost between two funnel steps | Where should UX improve first? |

## Tools & skills demonstrated

SQL · Python · Power BI · User-behaviour analytics · Engagement metrics · Foundational dimensional modelling · Data cleaning & transformation · Stakeholder reporting

## Results

- Consistent customer-behaviour and engagement reporting for product and business teams.
- A reusable modelled event layer that new behaviour questions could be answered from quickly.
- The segmentation, funnel and retention habits I still use when designing metrics layers today.

## Interview talking points

- **"How do you analyse customer behaviour?"** — Model events cleanly first, then segment by recency/frequency/breadth, check the funnel for drop-off, and use cohorts for retention. Never start with a chart; start with definitions.
- **"How do you avoid misleading metrics?"** — Document every definition, keep raw events for traceability, and show cohort views instead of only averages that hide churn.
- **"How is this relevant to Data Architect roles?"** — Behaviour analytics is a metrics-layer design problem: conformed user/date dimensions, a trusted event fact, and governed definitions — the same architecture thinking as an enterprise hub.

## What I learned

Customers tell you the truth through behaviour, not surveys. If the event model and definitions are clean, even simple SQL can reveal who is happy, who is leaving, and why.
