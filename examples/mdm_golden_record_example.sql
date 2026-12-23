-- Synthetic example only — no real employer or client data.
--
-- MDM golden-record survivorship + reconciliation, in the style of the
-- sample project in ../projects/06-oil-gas-enterprise-data-platform.md.
--
-- Scenario: the same equipment exists in an ERP-style system, an
-- SAP MDG-style master-data system and an EAM-style asset system.
-- Survivorship rules pick the most trusted value per field, and a
-- cross-reference (xref) keeps every source id for traceability.

-- 1) Golden record: one trusted row per equipment.
--    Survivorship: description & site from master data (MDG-style),
--    maintenance status from the asset system (EAM-style),
--    vendor from ERP-style data. COALESCE = first trusted value wins.
CREATE OR REPLACE TABLE silver_equipment_golden AS
SELECT
    m.equipment_code                              AS equipment_id,  -- golden id
    COALESCE(m.description, e.description)        AS equipment_description,
    COALESCE(m.site_code,   e.site_code)          AS site_code,
    a.maintenance_status,
    e.vendor_code,
    CURRENT_TIMESTAMP                             AS golden_created_at
FROM mdg_equipment m                              -- master data (most trusted)
LEFT JOIN erp_equipment e
       ON e.equipment_code = m.equipment_code
LEFT JOIN eam_equipment a
       ON a.equipment_code = m.equipment_code;

-- 2) Cross-reference: every source id that maps to the golden record.
CREATE OR REPLACE TABLE silver_equipment_xref AS
SELECT equipment_code AS equipment_id, 'MDG' AS source_system,
       equipment_code AS source_equipment_id FROM mdg_equipment
UNION ALL
SELECT equipment_code, 'ERP', equipment_code FROM erp_equipment
UNION ALL
SELECT equipment_code, 'EAM', equipment_code FROM eam_equipment;

-- 3) Reconciliation: source records with no golden record must be zero.
--    Anything returned here goes to quarantine for steward review.
SELECT
    x.source_system,
    x.source_equipment_id,
    'no_golden_record' AS issue
FROM silver_equipment_xref x
LEFT JOIN silver_equipment_golden g
       ON g.equipment_id = x.equipment_id
WHERE g.equipment_id IS NULL;

-- 4) Uniqueness guard: exactly one golden record per equipment.
SELECT equipment_id, COUNT(*) AS golden_rows
FROM silver_equipment_golden
GROUP BY equipment_id
HAVING COUNT(*) > 1;
