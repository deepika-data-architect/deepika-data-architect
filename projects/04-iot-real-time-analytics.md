# IoT Real-Time Analytics

*Anonymised case study based on professional experience. No confidential employer or client data, code or screenshots are included.*

## Problem

Smart-workplace buildings generated continuous sensor data — occupancy, utilisation and environmental signals at **1–5 Hz** (one to five readings per second). The data was high-volume and noisy, but it held the answers to expensive questions: which spaces are actually used, and where is energy being wasted?

## Architecture approach

```mermaid
flowchart LR
    A[Building sensors 1-5 Hz] --> B[Ingestion & validation]
    B --> C[Cleaning & aggregation]
    C --> D[Python analytics & predictive models]
    D --> E[Grafana dashboards]
    D --> F[Utilisation & energy insights]
```

Design considerations:

- **Validate at ingestion:** drop or quarantine impossible readings before they pollute aggregates.
- **Aggregate smartly:** raw high-frequency data is summarised into minute/hour/day views for reporting, keeping storage and query costs sane.
- **Model for decisions:** Python predictive models estimated utilisation and energy patterns so facilities teams could act ahead of demand, not after the bill arrived.
- **Visualise for operators:** Grafana dashboards showed live utilisation and anomalies in a form non-technical teams could use.

## Results

- Reduced **energy cost variance by 15%** through better forecasting and visibility.
- Gave workplace teams evidence-based utilisation insights for space planning.
- Mentored junior analysts on the team.

## Skills demonstrated

Python · SQL · Real-time/high-frequency data handling · Predictive modelling · Grafana · GCP / BigQuery concepts · Stakeholder communication

## What I learned

With streaming-scale data, architecture decisions — what to keep raw, what to aggregate, what to alert on — decide whether the platform is useful or just expensive. Start from the decision the data must support.
