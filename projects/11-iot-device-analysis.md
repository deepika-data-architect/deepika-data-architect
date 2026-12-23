# IoT Device Analysis: Health, Anomalies & Utilisation

*Anonymised case study based on professional experience with IoT building-sensor analytics (2020–2024). No confidential employer or client data, code or screenshots are included. See [`../examples/iot_device_anomaly_checks.sql`](../examples/iot_device_anomaly_checks.sql) for a synthetic code example. Related: [IoT Real-Time Analytics](04-iot-real-time-analytics.md) — that project covers the real-time platform; this one covers analysing the devices themselves.*

## Problem

Buildings had large numbers of sensors sending readings at **1–5 Hz**. Facilities teams faced device-level questions: Which sensors are silent or faulty? Which readings are impossible? Which spaces are truly utilised, and where is energy being wasted because a device or zone behaves abnormally? Bad device data quietly destroys trust in every dashboard built on it.

## My role

Senior Data Analyst. I analysed high-frequency IoT sensor and building-utilisation data, built Python predictive models for utilisation/energy patterns, created Grafana monitoring views, and mentored junior analysts. This work helped reduce **energy cost variance by 15%**.

## Architecture approach

```mermaid
flowchart LR
    A[Sensors / devices 1-5 Hz] --> B[Ingestion & validation]
    B --> C[Device health checks]
    C --> D[Clean readings + quarantine]
    D --> E[Aggregation: minute / hour / day]
    E --> F[Python models: utilisation & energy]
    E --> G[Grafana: device & zone views]
    F --> H[Energy & space decisions]
```

Design decisions:

- **Device health first:** track last-seen time, reading gaps, flatlined values and out-of-range readings per device, so faulty sensors are fixed instead of silently skewing averages.
- **Anomaly rules with context:** a reading is only "wrong" against expectations for that device, zone and time of day — simple thresholds plus rolling baselines catch spikes, drops and stuck values.
- **Quarantine, don't delete:** suspicious readings are separated with a reason code, keeping aggregates clean while preserving evidence for investigation.
- **Aggregate by purpose:** raw 1–5 Hz data is summarised to minute/hour/day device and zone views for reporting, keeping queries fast and storage sane.
- **Utilisation linked to energy:** joining occupancy/utilisation signals with energy patterns shows where conditioning empty spaces wastes money.

## Example device-analysis checks (definitions, not client data)

| Check | Idea | Action |
|---|---|---|
| Silent device | No readings beyond expected interval | Alert / maintenance ticket |
| Flatline | Same value repeated beyond a threshold | Flag sensor as stuck |
| Out of range | Reading outside physical limits | Quarantine reading |
| Spike vs baseline | Value far from rolling device baseline | Investigate device or zone |
| Utilisation vs energy | Low occupancy but high energy use | Review schedules/setpoints |

## Tools & skills demonstrated

Python · SQL · PySpark concepts · High-frequency IoT data analysis · Predictive modelling · Grafana · GCP / BigQuery · Data quality & anomaly detection · Mentoring

## Results

- Reduced **energy cost variance by 15%** through better utilisation/energy visibility and forecasting.
- More trustworthy utilisation reporting because faulty/silent devices were identified instead of averaged in.
- Grafana views that let non-technical facilities teams spot device and zone problems quickly.

## Interview talking points

- **"How do you analyse IoT device data?"** — Start with device health: last-seen, gaps, flatlines and range checks. Clean and quarantine with reason codes, aggregate to the right grain, then model utilisation and energy.
- **"How do you detect anomalies without over-alerting?"** — Compare each device to its own rolling baseline and time-of-day pattern, tune thresholds with operators, and separate "device fault" from "real event".
- **"How is this relevant to Data Architect roles?"** — High-frequency data forces architecture choices: what to keep raw, what to aggregate, how to govern quality at the edge of the platform, and how to design for trust.

## What I learned

In IoT, the device is part of the data pipeline. If you do not monitor the sensors, you are analysing faults and calling them insights.
