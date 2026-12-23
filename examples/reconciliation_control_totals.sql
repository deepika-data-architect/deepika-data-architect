-- Synthetic example only: reconciliation control totals.
-- Invented table names and data. No employer or client code/data.
-- Idea: every load must prove source and target agree before publishing.

-- 1) Row-count and control-total reconciliation per load batch
SELECT
    s.batch_id,
    s.source_rows,
    t.target_rows,
    s.source_rows - t.target_rows        AS row_difference,
    s.source_total,
    t.target_total,
    s.source_total - t.target_total      AS total_difference,
    CASE
        WHEN s.source_rows = t.target_rows
         AND s.source_total = t.target_total THEN 'PASS'
        ELSE 'FAIL - quarantine batch and notify owner'
    END AS reconciliation_status
FROM (
    SELECT batch_id, COUNT(*) AS source_rows, SUM(amount) AS source_total
    FROM staging_source_records
    GROUP BY batch_id
) s
JOIN (
    SELECT batch_id, COUNT(*) AS target_rows, SUM(amount) AS target_total
    FROM curated_hub_records
    GROUP BY batch_id
) t ON t.batch_id = s.batch_id;

-- 2) Key-level accounting: every source key is loaded or quarantined
SELECT s.business_key, 'MISSING FROM TARGET AND QUARANTINE' AS issue
FROM staging_source_records s
LEFT JOIN curated_hub_records t
       ON t.business_key = s.business_key
LEFT JOIN quarantine_records q
       ON q.business_key = s.business_key
WHERE t.business_key IS NULL
  AND q.business_key IS NULL;

-- 3) Business-key uniqueness in the curated hub
SELECT business_key, COUNT(*) AS row_count
FROM curated_hub_records
GROUP BY business_key
HAVING COUNT(*) > 1;
