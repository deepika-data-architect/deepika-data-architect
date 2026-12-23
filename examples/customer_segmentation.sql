-- Synthetic example only: customer behaviour segmentation (no real customer data)
-- Segments users by recency, frequency and feature breadth.

WITH user_activity AS (
    SELECT
        user_id,
        MIN(event_date) AS first_seen_date,
        MAX(event_date) AS last_active_date,
        COUNT(DISTINCT event_date) AS active_days,
        COUNT(DISTINCT feature_name) AS features_used
    FROM fact_events
    GROUP BY user_id
),
segmented AS (
    SELECT
        user_id,
        first_seen_date,
        last_active_date,
        active_days,
        features_used,
        CASE
            WHEN last_active_date >= CURRENT_DATE - INTERVAL '7' DAY
                 AND active_days >= 10 AND features_used >= 3 THEN 'power_user'
            WHEN last_active_date >= CURRENT_DATE - INTERVAL '7' DAY THEN 'active'
            WHEN last_active_date >= CURRENT_DATE - INTERVAL '30' DAY THEN 'at_risk'
            ELSE 'lapsed'
        END AS behaviour_segment
    FROM user_activity
)
SELECT
    behaviour_segment,
    COUNT(*) AS users,
    ROUND(AVG(active_days), 1) AS avg_active_days,
    ROUND(AVG(features_used), 1) AS avg_features_used
FROM segmented
GROUP BY behaviour_segment
ORDER BY users DESC;
