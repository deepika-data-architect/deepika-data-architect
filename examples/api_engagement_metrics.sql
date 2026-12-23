-- Synthetic example only: smart-workplace engagement metrics.
-- Invented table names and data. No employer or client code/data.
-- Idea: define engagement metrics once, in one layer, for every report.

-- Assumed cleaned model: fact_events(user_id, space_id, event_name, event_date)
-- Dimensions: dim_user, dim_space, dim_date.

-- 1) Weekly active users: distinct users with a meaningful event
SELECT
    DATE_TRUNC('week', event_date) AS week_start,
    COUNT(DISTINCT user_id)        AS weekly_active_users
FROM fact_events
WHERE event_name IN ('desk_booked', 'room_booked', 'check_in', 'service_request')
GROUP BY DATE_TRUNC('week', event_date)
ORDER BY week_start;

-- 2) Feature adoption: share of active users who used each feature
SELECT
    event_name,
    COUNT(DISTINCT user_id) AS users_of_feature,
    ROUND(
        100.0 * COUNT(DISTINCT user_id)
        / NULLIF((SELECT COUNT(DISTINCT user_id) FROM fact_events), 0),
        1
    ) AS pct_of_active_users
FROM fact_events
GROUP BY event_name
ORDER BY pct_of_active_users DESC;

-- 3) Repeat usage: users active in two consecutive weeks
WITH weekly_users AS (
    SELECT DISTINCT DATE_TRUNC('week', event_date) AS week_start, user_id
    FROM fact_events
)
SELECT
    a.week_start,
    COUNT(*) AS returning_users
FROM weekly_users a
JOIN weekly_users b
  ON b.user_id = a.user_id
 AND b.week_start = a.week_start + INTERVAL '7' DAY
GROUP BY a.week_start
ORDER BY a.week_start;
