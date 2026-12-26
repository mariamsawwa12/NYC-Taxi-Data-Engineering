-- April 2024 evaluation (SQLite)
-- fact_trips must contain April evaluation data only.

--Q1
SELECT COUNT(*) AS total_trips
FROM fact_trips;

--Q2
SELECT
    COUNT(*) AS total_trips,
    SUM(CASE
        WHEN trip_distance <= 0 THEN 1
        ELSE 0
    END) AS invalid_distance,
    SUM(CASE
        WHEN PULocationID IS NULL THEN 1
        ELSE 0
    END) AS missing_pickup_location,
    SUM(CASE
        WHEN total_amount <= 0 THEN 1
        ELSE 0
    END) AS invalid_total_amount
FROM fact_trips;

--Q3
SELECT
    strftime(
        '%H',
        tpep_pickup_datetime / 1000,
        'unixepoch'
    ) AS pickup_hour,
    COUNT(*) AS trips_count
FROM fact_trips
GROUP BY pickup_hour
ORDER BY trips_count DESC, pickup_hour
LIMIT 1;