/*
 Script      : 03_Population_Load.sql
 Description : Population data profiling, cleaning, validation and loading into City table.
*/






 -- PART 1: DATA MIGRATION VALIDATION
 -- Purpose:
-- Compare total passenger counts in the source and target
-- tables to verify data consistency after migration.

SELECT (SELECT SUM(CAST(PASSENGERS AS BIGINT)) FROM meta_data) AS Source_Pax,
       (SELECT SUM(CAST(PASSENGERS AS BIGINT)) FROM FlightMetrics) AS Target_Pax;


--   Expected Result: Airports_Without_City should be 0.

SELECT COUNT(*) AS Airports_Without_City FROM Airport 
WHERE CITYID IS NULL;

-- PART 2: POPULATION DATA PROFILING
-- Purpose: Understand the quality of the population dataset before loading it into the City table.
-- Check total records, NULL population values and zero values.

SELECT COUNT(*) AS Total_Rows,                                                
       SUM(CASE WHEN TRY_CAST(Population AS FLOAT) IS NULL THEN 1 ELSE 0 END) 
       AS Null_Population,  
       SUM(CASE WHEN TRY_CAST(Population AS FLOAT) = 0 THEN 1 ELSE 0 END)
       AS Zero_Population  
FROM all_city_pop;

SELECT * FROM ALL_CITY_POP


    
-- Identify duplicate city names and compare their population values.

SELECT LTRIM(RTRIM(city_name)) AS city_name, COUNT(*) AS Times_In_File,
       MIN(TRY_CAST(Population AS FLOAT)) AS Min_Pop,
       MAX(TRY_CAST(Population AS FLOAT)) AS Max_Pop FROM all_city_pop
GROUP BY LTRIM(RTRIM(city_name))
HAVING COUNT(*) > 1
ORDER BY Times_In_File DESC, city_name;



/*
  PART 3: SAFE POPULATION DATA LOADING
  Purpose: Load reliable population values into the City table.
  Data Cleaning Rules:
  1. Ignore NULL and zero population values.
  2. Use duplicate city names only when all population values are identical.
  3. Update only city names that appear once in the City table to avoid ambiguous state-level matching.
*/


WITH pop_clean AS (
    SELECT LTRIM(RTRIM(city_name)) AS CityName, MIN(PopValue) AS MinPop, MAX(PopValue) AS MaxPop
    FROM (
        SELECT city_name,
               CAST(TRY_CAST(Population AS FLOAT) AS BIGINT) AS PopValue
        FROM all_city_pop
    ) s
    WHERE PopValue > 0
    GROUP BY LTRIM(RTRIM(city_name))
    HAVING MIN(PopValue) = MAX(PopValue)         
)
UPDATE c
SET c.POPULATION = p.MinPop
FROM City c
JOIN pop_clean p ON p.CityName = c.CITYNAME
WHERE (SELECT COUNT(*) FROM City c2 WHERE c2.CITYNAME = c.CITYNAME) = 1; 




/*
 PART 4: POPULATION MATCHING REPORT
  Purpose: Identify how many cities received population values and understand why some cities could not be matched.
  Match Categories:
  1. Matched
  2. Ambiguous name (multiple states)
  3. Not in population file
  4. In file, but NULL / 0 / conflicting
*/



SELECT Match_Status, COUNT(*) AS Cities
FROM (
    SELECT CASE
             WHEN c.POPULATION IS NOT NULL
                  THEN '1. Matched'                                                  -- 418
             WHEN (SELECT COUNT(*) FROM City c2 WHERE c2.CITYNAME = c.CITYNAME) > 1
                  THEN '2. Ambiguous name (multiple states)'                         -- 43
             WHEN NOT EXISTS (SELECT 1 FROM all_city_pop p
                              WHERE LTRIM(RTRIM(p.city_name)) = c.CITYNAME)
                  THEN '3. Not in population file'                                   -- 69
             ELSE '4. In file, but NULL / 0 / conflicting'                           -- 222
           END AS Match_Status
    FROM City c
) x
GROUP BY Match_Status
ORDER BY Match_Status;



/*
  PART 5: MANUAL REVIEW OF UNMATCHED CITIES
  Purpose: Identify cities with NULL population values that have high passenger traffic.
  Note:
  Do not fill population values using assumptions.
  Verify them using an official source such as Census data
  and document the source before updating.
   */


SELECT CAST(100.0 * SUM(CASE WHEN c.POPULATION IS NOT NULL THEN fm.PASSENGERS ELSE 0 END)
            / SUM(fm.PASSENGERS) AS DECIMAL(5,1)) AS Pct_Origin_Passengers_Covered   -- lagbhag 84.2
FROM Flight f
JOIN FlightMetrics fm ON fm.FLIGHT_ID = f.FLIGHT_ID
JOIN Airport a ON a.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
JOIN City c ON c.CITYID = a.CITYID;



-- Find the top 15 origin cities whose population is still NULL.
-- These cities can be reviewed manually using official sources.

SELECT TOP 15
       c.CITYNAME, c.STATE_ABR, SUM(fm.PASSENGERS) AS Origin_Passengers
FROM City c
JOIN Airport a ON a.CITYID = c.CITYID
JOIN Flight f ON f.ORIGIN_AIRPORT_ID = a.AIRPORT_ID
JOIN FlightMetrics fm ON fm.FLIGHT_ID = f.FLIGHT_ID
WHERE c.POPULATION IS NULL
GROUP BY c.CITYID, c.CITYNAME, c.STATE_ABR
ORDER BY Origin_Passengers DESC;


/*
  PART 6: POPULATION VS PASSENGER RATIO PREVIEW
  Purpose: Calculate passengers per 1,000 city residents.
  Key Functions:
  NULLIF() prevents division by zero.
  CAST() controls the output decimal precision.

*/


SELECT TOP 10
       c.CITYNAME, c.STATE_ABR, c.POPULATION,
       SUM(fm.PASSENGERS) AS Origin_Passengers,
       CAST(1000.0 * SUM(fm.PASSENGERS) / NULLIF(c.POPULATION, 0) AS DECIMAL(18,2)) AS Pax_Per_1000_Residents
FROM City c
JOIN Airport a ON a.CITYID = c.CITYID
JOIN Flight f ON f.ORIGIN_AIRPORT_ID = a.AIRPORT_ID
JOIN FlightMetrics fm ON fm.FLIGHT_ID = f.FLIGHT_ID
WHERE c.POPULATION IS NOT NULL
GROUP BY c.CITYID, c.CITYNAME, c.STATE_ABR, c.POPULATION
ORDER BY Pax_Per_1000_Residents DESC;



