-- Synthetic example only: IoT device health and anomaly checks (no real device data)
-- Flags silent, flatlined and out-of-range sensors from aggregated readings.

WITH device_summary AS (
    SELECT
        device_id,
        zone_id,
        MAX(reading_ts) AS last_seen_ts,
        COUNT(*) AS readings_last_day,
        COUNT(DISTINCT reading_value) AS distinct_values,
        MIN(reading_value) AS min_value,
        MAX(reading_value) AS max_value
    FROM iot_readings_hourly
    WHERE reading_ts >= CURRENT_TIMESTAMP - INTERVAL '1' DAY
    GROUP BY device_id, zone_id
)
SELECT
    device_id,
    zone_id,
    last_seen_ts,
    CASE
        WHEN last_seen_ts < CURRENT_TIMESTAMP - INTERVAL '2' HOUR THEN 'silent_device'
        WHEN distinct_values = 1 AND readings_last_day > 12 THEN 'possible_flatline'
        WHEN min_value < 0 OR max_value > 100 THEN 'out_of_range'
        ELSE 'healthy'
    END AS device_health_status
FROM device_summary
ORDER BY device_health_status, zone_id, device_id;
