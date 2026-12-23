# Metadata Harmonisation & Source-to-Target Mapping

*Anonymised case study based on professional experience on an oil & gas enterprise data programme. No confidential employer or client data, code or screenshots are included. Related: [Oil & Gas Enterprise Data Hub](01-oil-gas-enterprise-data-hub.md), [MDM & Data Governance Framework](03-mdm-governance-framework.md), [Oil & Gas Enterprise Data Platform (Sample)](06-oil-gas-enterprise-data-platform.md) and [Data Quality & Reconciliation Framework](07-data-quality-reconciliation-framework.md).*

## Problem

Enterprise data lived across systems such as SAP, SAP MDG and Infor EAM-style asset/maintenance platforms. The same business concept had different names, codes and definitions in each system. Without metadata harmonisation and clear source-to-target mapping, every integration became a fresh argument and every report carried hidden assumptions.

## My role

Senior Data Analyst working towards Data Architect responsibilities. I analysed metadata, harmonised definitions across source systems, designed scalable data schemas, wrote source-to-target mappings and integration logic, and translated business needs into architectural requirements with stakeholders.

## Architecture approach

```mermaid
flowchart LR
    A[SAP] --> D[Metadata analysis & profiling]
    B[SAP MDG] --> D
    C[Infor EAM-style systems] --> D
    D --> E[Harmonised definitions & code lists]
    E --> F[Source-to-target mappings]
    F --> G[Enterprise data hub schemas]
    G --> H[MDM / quality / reconciliation]
    G --> I[Reporting & analytics]
```

Design decisions:

- **Profile before mapping:** inspect real values, nulls, code lists and duplicates in each source before writing a single mapping rule — metadata on paper often disagrees with data in practice.
- **Harmonise meaning, not just names:** agree one business definition per concept, map each source's codes to it, and document where sources genuinely differ instead of forcing a false match.
- **Mappings as a contract:** every target field records source system, source field, transformation rule, default/null handling and owner — so engineers build once and auditors can trace lineage.
- **Design schemas for reuse:** scalable, dimensionally-modelled hub schemas with conformed dimensions, so new sources and reports plug in without redesign.
- **Govern the vocabulary:** metadata, definitions and mappings are versioned and reviewed with data stewards, not left in personal spreadsheets.

## Example mapping structure (illustrative, not client data)

| Target concept | Source examples | Harmonisation rule | Owner |
|---|---|---|---|
| Asset identifier | SAP equipment no. / EAM asset ID | Cross-reference to one hub key; keep source keys for lineage | Data steward |
| Asset status | Different status codes per system | Map code lists to one agreed status set; flag unmapped codes | Business + analyst |
| Location hierarchy | Plant/site codes in multiple formats | Conform to one hierarchy; validate parent-child integrity | Data steward |
| Master record | MDG-governed attributes | MDG is system of record; hub consumes, does not overwrite | MDM team |

## Tools & skills demonstrated

Data Architecture · Dimensional Modelling · ERD · Source-to-Target Mapping · Metadata Management · Data Harmonisation · SAP MDG · Profisee MDM · SQL · Python · Data Governance & Quality · Confluence / Jira · Stakeholder workshops

## Results

- Clear, traceable mappings and harmonised definitions across SAP, MDG and EAM-style sources for enterprise data hub integration.
- Reusable schema and mapping patterns that reduced rework when new sources or attributes were added.
- Stronger trust in reporting because definitions, lineage and ownership were documented, not assumed.

## Interview talking points

- **"How do you harmonise data across systems?"** — Profile the real data, agree business definitions with stewards, map code lists explicitly, flag unmapped values, and document every rule in the source-to-target mapping.
- **"What makes a good source-to-target mapping?"** — Source, target, transformation, null/default handling, data-quality checks and owner for every field — it is a contract between business, architecture and engineering.
- **"How do you handle conflicting definitions?"** — Surface the conflict with evidence from profiling, let the business owner decide, then record the decision in metadata so it is made once.

## What I learned

Architecture is mostly agreeing what things mean. Tools move data; harmonised metadata and honest mappings are what make the moved data trustworthy.
