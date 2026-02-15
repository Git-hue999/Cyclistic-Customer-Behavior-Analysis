Create Database Cyclistic_CaseStudy2026

USE Cyclistic_CaseStudy2026

--->> PROCESS:

--> Creating Table:

SELECT * FROM DivvyTrips_2019

SELECT * FROM DivvyTrips_2020

--> Standardize and Merge Datasets:

SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'DivvyTrips_2019';

SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'DivvyTrips_2020';
--*****

-- Merging both tables:

SELECT
    ride_id,
    started_at,
    ended_at,
    start_station_name,
    end_station_name,
    member_casual
INTO DivvyTrips_all
FROM DivvyTrips_2020

UNION ALL

SELECT
    CAST(trip_id AS VARCHAR(50)) AS ride_id,
    start_time AS started_at,
    end_time AS ended_at,
    from_station_name AS start_station_name,
    to_station_name AS end_station_name,
    usertype AS member_casual
FROM DivvyTrips_2019;
--*****

-- This table contian both according to the need and the matching columns in both the table.
SELECT * FROM DivvyTrips_all
--*****

-->Creaeting and Exploring Data:

-- Calculating the ride_length.
ALTER TABLE DivvyTrips_all
ADD ride_length INTEGER;

UPDATE DivvyTrips_all
SET ride_length = DATEDIFF(MINUTE, started_at, ended_at);
--*****

--> This for Day_of_week:
ALTER TABLE DivvyTrips_all
ADD day_of_week INTEGER;

UPDATE DivvyTrips_all
SET day_of_week = DATEPART(WEEKDAY, started_at);

SELECT * FROM DivvyTrips_all
--*****

-- Removing Bad Data:

DELETE FROM DivvyTrips_all
WHERE ride_length <= 0
   OR ride_length IS NULL
   OR member_casual IS NULL;
--*****

-- Validating Data Integrity: 

SELECT member_casual, 
COUNT(*) AS Member_Data
FROM DivvyTrips_all
GROUP BY member_casual;

SELECT MIN(ride_length) AS MinRide_Length, MAX(ride_length) AS MaxRide_Length
FROM DivvyTrips_all;

SELECT * FROM DivvyTrips_all
--*****

---**********************************************

--->> ANALYZE:

--> Importing Data:(This Data is already merged):

SELECT * FROM DivvyTrips_all
--*****

--> Exploring Data:(Total Rides, Distinct Values, MIN, MAX, AVG)

SELECT COUNT(*) AS total_rides
FROM DivvyTrips_all;
--*****

SELECT DISTINCT member_casual
FROM DivvyTrips_all;
--*****

SELECT 
   MIN(ride_length) AS shortest_ride,
   MAX(ride_length) AS longest_ride
FROM DivvyTrips_all;
--*****

-- Mean ride length:
SELECT
   AVG(ride_length) AS mean_ride_length
FROM DivvyTrips_all;
--*****

-- Mean ride length by rider type:
SELECT member_casual,
   AVG(ride_length) AS mean_ride_length
FROM DivvyTrips_all
GROUP BY member_casual;
--*****

-- Mean ride length by day of week:
SELECT day_of_week,
   AVG(ride_length) AS mean_ride_length
FROM DivvyTrips_all
GROUP BY day_of_week
ORDER BY day_of_week;
--*****

-- Mean ride length by day of week and rider type:
SELECT day_of_week, member_casual,
   AVG(ride_length) AS mean_ride_length
FROM DivvyTrips_all
GROUP BY day_of_week, member_casual
ORDER BY day_of_week;
--*****

--> Merging Tables: Done Already

--> Creating Summary Statistics:

-- Total rides by user type:
SELECT member_casual,
   COUNT(*) AS total_rides
FROM DivvyTrips_all
GROUP BY member_casual;
--*****

-- Average rides length by user type:
SELECT member_casual,
   AVG(ride_length) AS avg_ride_length
FROM DivvyTrips_all
GROUP BY member_casual;
--*****

--> Investigating Trends:

-- Ride by Day of week:
SELECT day_of_week,
   COUNT(*) AS total_rides
FROM divvyTrips_all
GROUP BY day_of_week
ORDER BY day_of_week;
--*****

-- Rides by day of weeks and user type:
SELECT day_of_week, member_casual,
   COUNT(*) AS total_rides
FROM DivvyTrips_all
GROUP BY day_of_week, member_casual
ORDER BY day_of_week;
--*****

-- Updating New Columns:
SELECT
    ride_id,
    member_casual,
    started_at,
    ended_at,

    -- Ride length in minutes
    DATEDIFF(MINUTE, started_at, ended_at) AS ride_length,

    -- Day name
    DATENAME(WEEKDAY, started_at) AS day_of_week,

    -- Weekday vs Weekend
    CASE 
        WHEN DATENAME(WEEKDAY, started_at) IN ('Saturday', 'Sunday') 
        THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type

FROM DivvyTrips_all
WHERE started_at IS NOT NULL
  AND ended_at IS NOT NULL
  AND DATEDIFF(MINUTE, started_at, ended_at) > 0;
--*****

---**********************************************





























