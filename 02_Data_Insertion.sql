/*
PURPOSE:
Load data from the source meta_data table into
the respective target tables using a staging table.

STEPS:
1. Clear existing target table records.
2. Create a staging table with unique row IDs.
3. Insert data into Airline, City and Airport tables.
4. Load Flight and FlightMetrics data.
5. Validate record counts across target tables.
*/


-- 1. Create Staging Table
-- Remove the staging table if it already exists.
-- Generate a unique row ID for each source record
-- using the ROW_NUMBER() window function.


DROP TABLE IF EXISTS meta_data_stage;
 
SELECT m.*,
ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS STAGE_ROW_ID INTO meta_data_stage
FROM meta_data m;

select * from meta_data_stage;


-- 2. Insert Data into Airline Table
-- DISTINCT removes duplicate airline records.
-- NULL AIRLINE_ID values are excluded because
-- AIRLINE_ID is the Primary Key.

INSERT INTO Airline (AIRLINE_ID, UNIQUE_CARRIER, UNIQUE_CARRIER_NAME)
SELECT DISTINCT AIRLINE_ID, UNIQUE_CARRIER, UNIQUE_CARRIER_NAME FROM meta_data
WHERE AIRLINE_ID IS NOT NULL;                                                       --Because is primary key our table


select * from airline


-- 3. Insert Data into City Table
-- Combine origin and destination city information.
-- UNION removes duplicate city records.
-- Extract the city name by removing the state portion
-- after the comma.
    
INSERT INTO City (CITYNAME, STATE_ABR, STATE_NM)
SELECT DISTINCT LEFT(x.CityFull, LEN(x.CityFull) - CHARINDEX(',', REVERSE(x.CityFull))),x.StateAbr,x.StateNm
FROM (
SELECT ORIGIN_CITY_NAME AS CityFull, ORIGIN_STATE_ABR AS StateAbr, ORIGIN_STATE_NM AS StateNm FROM meta_data
    UNION
    SELECT DEST_CITY_NAME,DEST_STATE_ABR,DEST_STATE_NM FROM meta_data
) x;


select * from city

    

-- 4. Insert Data into Airport Table
-- Combine origin and destination airport records.
-- LEFT JOIN maps each airport to its corresponding
-- CITYID from the City table using city and state.
-- UNION removes duplicate airport records.
    
INSERT INTO Airport
    (AIRPORT_ID, AIRPORT_SEQ_ID, CITY_MARKET_ID, AIRPORT_CODE,
     CITY_NAME, STATE_ABR, STATE_FIPS, STATE_NM, WAC, CITYID)
SELECT a.AIRPORT_ID, a.AIRPORT_SEQ_ID, a.CITY_MARKET_ID, a.AIRPORT_CODE,
       a.CITY_NAME, a.STATE_ABR, a.STATE_FIPS, a.STATE_NM, a.WAC, c.CITYID
FROM (
    SELECT ORIGIN_AIRPORT_ID AS AIRPORT_ID, ORIGIN_AIRPORT_SEQ_ID AS AIRPORT_SEQ_ID,
           ORIGIN_CITY_MARKET_ID AS CITY_MARKET_ID, ORIGIN AS AIRPORT_CODE,
           ORIGIN_CITY_NAME AS CITY_NAME, ORIGIN_STATE_ABR AS STATE_ABR,
           ORIGIN_STATE_FIPS AS STATE_FIPS, ORIGIN_STATE_NM AS STATE_NM, ORIGIN_WAC AS WAC
    FROM meta_data
    UNION
    SELECT DEST_AIRPORT_ID, DEST_AIRPORT_SEQ_ID, DEST_CITY_MARKET_ID, DEST,
           DEST_CITY_NAME, DEST_STATE_ABR, DEST_STATE_FIPS, DEST_STATE_NM, DEST_WAC
    FROM meta_data
) a
LEFT JOIN City c
       ON c.CITYNAME  = LEFT(a.CITY_NAME, LEN(a.CITY_NAME) - CHARINDEX(',', REVERSE(a.CITY_NAME)))
      AND c.STATE_ABR = a.STATE_ABR;

select * from airport




-- 5. Insert Data into Flight Table
-- Enable IDENTITY_INSERT to manually insert STAGE_ROW_ID
-- into the identity column FLIGHT_ID.
-- This maintains the same flight ID for corresponding
-- records in Flight and FlightMetrics.
    
SET IDENTITY_INSERT Flight ON;

INSERT INTO Flight
    (FLIGHT_ID, AIRLINE_ID, ORIGIN_AIRPORT_ID, DEST_AIRPORT_ID, DISTANCE,
     DISTANCE_GROUP, YEAR, QUARTER, MONTH, CLASS, UNIQUE_CARRIER_ENTITY)
SELECT STAGE_ROW_ID, AIRLINE_ID, ORIGIN_AIRPORT_ID, DEST_AIRPORT_ID, DISTANCE,
       DISTANCE_GROUP, YEAR, QUARTER, MONTH, CLASS, UNIQUE_CARRIER_ENTITY
FROM meta_data_stage;


select * from flight

SET IDENTITY_INSERT Flight OFF;




-- 6. Insert Data into FlightMetrics Table
-- Load passenger, freight and mail information.
-- STAGE_ROW_ID links each metric record with its
-- corresponding FLIGHT_ID in the Flight table.


INSERT INTO FlightMetrics (FLIGHT_ID, PASSENGERS, FREIGHT, MAIL)
SELECT STAGE_ROW_ID, PASSENGERS, FREIGHT, MAIL
FROM meta_data_stage;

SELECT * FROM FLIGHTMETRICS

DROP TABLE IF EXISTS meta_data_stage;



-- 9. Data Validation
-- Compare record counts across all target tables
-- to verify that data has been inserted.

SELECT 'Flight' AS T, COUNT(*) AS Total FROM Flight
UNION ALL 
SELECT 'FlightMetrics', COUNT(*) FROM FlightMetrics
UNION ALL 
SELECT 'City', COUNT(*) FROM City
UNION ALL 
SELECT 'Airport', COUNT(*) FROM Airport
UNION ALL 
SELECT 'Airline', COUNT(*) FROM Airline;
