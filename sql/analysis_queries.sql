
--Q1 : Top 5 Pickup Zones

SELECT
    Zone,
    COUNT(*) AS trips_count
FROM fact_trips
GROUP BY Zone
ORDER BY trips_count DESC
LIMIT 5;

-- Q2 : Average Trip Duration by Pickup Zone

SELECT
    Zone,
    ROUND(AVG(duration_seconds) / 60.0, 2)
        AS avg_duration_minutes
FROM fact_trips
GROUP BY Zone
ORDER BY avg_duration_minutes DESC
LIMIT 10;

-- Q3: Most Frequent Pickup and Dropoff Pairs

SELECT
    Zone,
    dropoff_zone,
    COUNT(*) AS trips_count
FROM fact_trips
GROUP BY Zone, dropoff_zone
ORDER BY trips_count DESC
LIMIT 10;

-- Q4 : Monthly Trip Demand

SELECT
    strftime(
        '%Y-%m',
        tpep_pickup_datetime / 1000,
        'unixepoch'
    ) AS pickup_month,
    COUNT(*) AS trips_count
FROM fact_trips
WHERE strftime(
    '%Y-%m',
    tpep_pickup_datetime / 1000,
    'unixepoch'
) IN ('2024-01', '2024-02', '2024-03')
GROUP BY pickup_month
ORDER BY pickup_month;

-- Q5: Data Quality Validation

SELECT
    COUNT(*) AS total_trips,

    SUM(CASE
        WHEN duration_seconds > 0 THEN 1
        ELSE 0
    END) AS duration_ok,

    SUM(CASE
        WHEN tpep_dropoff_datetime > tpep_pickup_datetime
        THEN 1
        ELSE 0
    END) AS timestamp_order_ok,

    SUM(CASE
        WHEN trip_distance > 0 THEN 1
        ELSE 0
    END) AS distance_ok,

    SUM(CASE
        WHEN fare_amount >= 0 THEN 1
        ELSE 0
    END) AS fare_ok

FROM fact_trips;

-- Q6 : Peak Pickup Hour

SELECT
    strftime(
        '%H',
        tpep_pickup_datetime / 1000,
        'unixepoch'
    ) AS pickup_hour,
    COUNT(*) AS trips_count
FROM fact_trips
WHERE strftime(
    '%Y-%m',
    tpep_pickup_datetime / 1000,
    'unixepoch'
) IN ('2024-01', '2024-02', '2024-03')
GROUP BY pickup_hour
ORDER BY trips_count DESC, pickup_hour
LIMIT 1;