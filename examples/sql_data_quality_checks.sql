-- Synthetic example only — no real employer or client data.
--
-- Reusable data-quality checks in the style of the framework described in
-- ../projects/03-mdm-governance-framework.md.
-- Each check returns one row: check name, dimension, failed rows, status.
-- Run after every load; fail the pipeline or alert stewards on FAIL.

WITH checks AS (

    -- Completeness: mandatory fields must be populated
    SELECT
        'equipment_code_not_null' AS check_name,
        'completeness'            AS dq_dimension,
        COUNT(*)                  AS failed_rows
    FROM silver_equipment_readings
    WHERE equipment_code IS NULL OR TRIM(equipment_code) = ''

    UNION ALL

    -- Uniqueness: one row per business key
    SELECT
        'reading_id_unique',
        'uniqueness',
        COUNT(*)
    FROM (
        SELECT reading_id
        FROM silver_equipment_readings
        GROUP BY reading_id
        HAVING COUNT(*) > 1
    ) duplicates

    UNION ALL

    -- Validity: readings inside a plausible range
    SELECT
        'temperature_in_range',
        'validity',
        COUNT(*)
    FROM silver_equipment_readings
    WHERE temperature_c NOT BETWEEN -50 AND 300

    UNION ALL

    -- Consistency: every equipment code exists in master data
    SELECT
        'equipment_in_master_data',
        'consistency',
        COUNT(*)
    FROM silver_equipment_readings r
    LEFT JOIN master_equipment m
        ON r.equipment_code = m.equipment_code
    WHERE m.equipment_code IS NULL

    UNION ALL

    -- Timeliness: data is fresh (latest reading within 24 hours)
    SELECT
        'data_freshness_24h',
        'timeliness',
        CASE WHEN MAX(event_ts) < CURRENT_TIMESTAMP - INTERVAL 24 HOURS
             THEN 1 ELSE 0 END
    FROM silver_equipment_readings

    UNION ALL

    -- Reconciliation: Silver + quarantine must equal Bronze row count
    SELECT
        'bronze_reconciles_to_silver_plus_quarantine',
        'accuracy',
        ABS(
            (SELECT COUNT(*) FROM bronze_equipment_readings)
            - (SELECT COUNT(*) FROM silver_equipment_readings)
            - (SELECT COUNT(*) FROM quarantine_equipment_readings)
        )
)
SELECT
    check_name,
    dq_dimension,
    failed_rows,
    CASE WHEN failed_rows = 0 THEN 'PASS' ELSE 'FAIL' END AS status,
    CURRENT_TIMESTAMP AS checked_at
FROM checks
ORDER BY status DESC, check_name;
