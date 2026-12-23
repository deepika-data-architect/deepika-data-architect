# Oil & Gas Enterprise Data Platform (Sample Project)

> **Sample project with synthetic data.** This is a portfolio design exercise that shows how I would architect an oil & gas enterprise data platform. It is **not** a claim that I built this exact system at an employer, and it contains no confidential employer or client data, code or screenshots. All table names, rules and examples are invented for learning and interview discussion.

## Why this project?

Oil & gas companies run many systems at the same time: ERP for finance and materials, master-data tools for equipment and sites, and asset-management systems for maintenance. Each system describes the same equipment, site or vendor in a slightly different way.

Business teams then ask simple questions — *"Which assets cost the most to maintain?"* or *"Is production data complete for every site?"* — and get different answers from different reports.

This sample project shows one trusted platform that brings those sources together, cleans and governs the data, and serves one consistent view to reporting.

## Architecture

```mermaid
flowchart LR
    subgraph Sources["Source systems (generic)"]
        A["SAP-style ERP<br/>materials, vendors, finance"]
        B["SAP MDG-style master data<br/>equipment, site, vendor"]
        C["Infor EAM-style asset system<br/>work orders, maintenance"]
        D["Operational files / APIs<br/>production, readings"]
    end

    subgraph Ingestion["Ingestion"]
        E["Batch loads & API extracts<br/>Python / PySpark"]
        F["Landing zone<br/>raw files, load metadata"]
    end

    subgraph Lakehouse["Databricks lakehouse (Delta Lake)"]
        G["Bronze<br/>raw, as received"]
        H["Silver<br/>cleaned, typed, deduplicated"]
        I["MDM golden records<br/>one trusted equipment / site / vendor"]
        J["Gold<br/>dimensional model for reporting"]
        Q["Quarantine<br/>failed records for steward review"]
    end

    subgraph Governance["Governance"]
        K["Unity Catalog<br/>catalogue, lineage, access control"]
        L["Data quality & reconciliation<br/>checks on every load"]
        M["Source-to-target mapping<br/>field-level contract"]
    end

    subgraph Consumption["Consumption"]
        N["Power BI dashboards"]
        O["Business & analyst SQL access"]
    end

    A --> E
    B --> E
    C --> E
    D --> E
    E --> F --> G --> H
    H --> I --> J
    H --> Q
    J --> N
    J --> O
    K -. governs .-> G
    K -. governs .-> H
    K -. governs .-> J
    L -. checks .-> H
    L -. checks .-> J
    M -. documents .-> H
```

## How each layer works

### Bronze — raw and honest
- Data lands exactly as received, with load date, source system and file/batch id added.
- Nothing is deleted or "fixed" here, so any later result can be traced back and replayed.
- Delta Lake gives version history, so we can see what the data looked like on any past load.

### Silver — clean and consistent
- Types are standardised (dates, numbers, codes), duplicates removed on business keys, and codes harmonised to common values.
- Records that fail critical rules go to a **quarantine** table with a clear reason, instead of silently disappearing. Data stewards review and fix them at source.
- Every transformation is documented in a source-to-target mapping (below).

### MDM golden records — one trusted version
- The same equipment, site or vendor may exist in ERP, MDG-style master data and the EAM-style system with different ids and spellings.
- Matching rules link these records; **survivorship rules** then pick the most trusted value for each field (for example, equipment description from master data, maintenance status from the asset system).
- The result is one **golden record** per equipment / site / vendor, with a cross-reference table keeping every source id. This follows the MDM concepts I have worked with in SAP MDG and Profisee.
- See the synthetic example: [MDM golden record & reconciliation SQL](../examples/mdm_golden_record_example.sql)

### Gold — ready for business questions
- A dimensional model (facts and dimensions, below) built for fast, simple reporting.
- Aggregates are pre-built only where a dashboard truly needs them; detail stays available for drill-down.
- Power BI connects to Gold only, so every dashboard uses the same definitions.

## Source-to-target mapping (example extract)

The mapping is the contract between source and platform. Every target field is documented before it is built.

| Target (Silver/Gold) | Source system | Source field | Business rule / transformation | Owner |
|---|---|---|---|---|
| `equipment_id` (golden) | MDM | `equipment_code` | Golden id from MDM cross-reference; source ids kept in xref table | Data steward |
| `equipment_description` | SAP MDG-style | `description` | Trim, standard case; MDG value wins in survivorship | Master data team |
| `site_code` | ERP + EAM-style | `plant` / `location` | Map both to conformed `dim_site` code list | Data architecture |
| `maintenance_cost` | EAM-style | `work_order_cost` | Sum by equipment and month; exclude cancelled work orders | Maintenance |
| `production_volume` | Operational files | `daily_volume` | Convert all units to one standard unit; flag negative values | Operations |
| `load_date`, `source_system` | Platform | — | Added on every load for lineage and replay | Platform team |

## Data model notes (dimensional)

Gold uses a star-schema style model so business users can query it without deep technical knowledge.

**Fact tables (measurements, one row per event or period)**
- `fact_maintenance_cost` — grain: one row per work order; measures: labour cost, material cost, downtime hours.
- `fact_production_daily` — grain: one row per site, equipment and day; measures: production volume, operating hours.
- `fact_equipment_readings` — grain: one row per equipment reading; measures: temperature, pressure, status.

**Dimension tables (descriptions, shared/conformed)**
- `dim_equipment` — golden equipment record, type, criticality, install date.
- `dim_site` — site, region, country; one conformed list used by every fact.
- `dim_vendor` — golden vendor record for maintenance and materials spend.
- `dim_date` — calendar with fiscal periods for consistent time reporting.

Design notes:
- **Grain is declared first** for every fact table; most modelling mistakes start with an unclear grain.
- Dimensions are **conformed** — the same `dim_site` and `dim_equipment` join to all facts, so reports agree with each other.
- Slowly changing attributes (for example, equipment moved to a new site) keep history with effective-from / effective-to dates, so past reports stay correct.
- Surrogate keys in Gold, business keys kept alongside for traceability back to source.

## Data quality & reconciliation

Checks run on **every load**. A failed critical check stops promotion to Gold and alerts stewards; nothing bad reaches dashboards quietly.

| Check | Type | Rule (example) | Action on failure |
|---|---|---|---|
| Equipment code present | Completeness | `equipment_code` is never null or blank in Silver | Quarantine record |
| One golden record per equipment | Uniqueness | No duplicate golden `equipment_id` | Block Gold load, steward review |
| Production volume valid | Validity | Volume ≥ 0 and within agreed site range | Quarantine + alert operations |
| Equipment exists in master data | Consistency | Every fact `equipment_id` matches `dim_equipment` | Quarantine, fix master data |
| Data is fresh | Timeliness | Latest production date within agreed window (e.g. 24h) | Alert source team |
| Bronze reconciles to Silver + quarantine | Accuracy / reconciliation | Bronze row count = Silver + quarantine, every load | Block load, investigate |
| Cost totals match source | Reconciliation | Sum of work-order cost in Gold = source control total | Block publish, investigate |

Example checks in code: [SQL data quality checks](../examples/sql_data_quality_checks.sql) and [PySpark medallion example](../examples/pyspark_medallion_delta_example.py).

## Governance & security

- **Unity Catalog** is the single catalogue: every Bronze, Silver and Gold table is registered with an owner, description and tags, so users can discover data and understand what it means.
- **Lineage** is captured from source to dashboard, so impact analysis ("what breaks if this field changes?") takes minutes, not days.
- **Access control** is role-based and least-privilege: analysts read Gold; only the platform team writes Silver; raw Bronze access is restricted. Sensitive fields can be masked for roles that do not need them.
- **Definitions are governed, not guessed:** business terms (for example, "downtime" or "production volume") have one agreed definition, documented in the catalogue and owned by a named steward.
- **Auditability:** load metadata, Delta Lake history and quarantine reasons mean every published number can be explained and reproduced.

## Skills demonstrated

Data architecture · Dimensional modelling · Source-to-target mapping · Databricks · Delta Lake · Unity Catalog · PySpark · SQL · Python · AWS / GCP data services · SAP MDG · Profisee MDM concepts · Data governance · Data quality & reconciliation · Metadata management · Power BI

## Interview talking points

Questions this project helps me answer, with the short version of my answer:

1. **"How do you design a data platform for a new business area?"**
   Start from business questions and decisions, profile the sources, declare grain and keys, then design Bronze → Silver → Gold with quality checks and governance from day one — not added later.

2. **"Why medallion architecture?"**
   Bronze keeps raw truth for replay and audit; Silver is where cleaning and harmonisation happen once; Gold is shaped for business use. Each layer has one clear job, so problems are easy to locate.

3. **"How do you handle the same equipment existing in three systems?"**
   MDM matching and survivorship: link source records, pick the most trusted value per field, publish one golden record, and keep a cross-reference to every source id.

4. **"How do you make sure dashboards are trusted?"**
   Quality and reconciliation checks on every load, quarantine instead of silent drops, conformed dimensions, one governed definition per business term, and lineage from source to report.

5. **"What do you do when data quality fails?"**
   Stop promotion to Gold, quarantine with a clear reason, alert the steward, fix at source where possible, and replay from Bronze — never patch Gold by hand.

6. **"How do you secure and govern the platform?"**
   Unity Catalog for catalogue, lineage and role-based access; least-privilege by layer; masked sensitive fields; named owners and stewards for every dataset.

## What I would do next

- Add automated tests for transformations and quality rules in the pipeline.
- Add a data contract for each source so schema changes are caught before they break loads.
- Publish a small set of trusted Gold datasets with documented definitions for self-service Power BI.
