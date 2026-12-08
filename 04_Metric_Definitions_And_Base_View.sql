
/*
 Script      : 04_Metric_Definitions_And_Base_View.sql
 Description : Population corrections, flight metrics analysis and creation of a base reporting view.
*/

/*
 PART 1: MANUAL POPULATION OVERRIDE
  Purpose: Update population values for selected cities where manual verification and state-level matching have been performed.
  Note: Albany and other ambiguous city values are not updated using assumptions.
*/


UPDATE City SET POPULATION = 646794 WHERE CITYNAME = 'Las Vegas' AND STATE_ABR = 'NV';
UPDATE City SET POPULATION = 653344 WHERE CITYNAME = 'Portland'  AND STATE_ABR = 'OR';
UPDATE City SET POPULATION = 906418 WHERE CITYNAME = 'Columbus'  AND STATE_ABR = 'OH';

/*
   PART 2: FLIGHT CLASS-WISE DATA PROFILING
  Purpose: Analyze flight records based on their class.
  Metrics:
  - Total route records
  - Total passengers
  - Total freight
  - Records with zero passengers
   */


SELECT f.CLASS,
       COUNT(*) AS Route_Records,
       SUM(CAST(fm.PASSENGERS AS BIGINT)) AS Passengers,
       SUM(CAST(fm.FREIGHT    AS BIGINT)) AS Freight,
       SUM(CASE WHEN fm.PASSENGERS = 0 THEN 1 ELSE 0 END) AS Zero_Passenger_Records
FROM Flight f
JOIN FlightMetrics fm ON fm.FLIGHT_ID = f.FLIGHT_ID
GROUP BY f.CLASS
ORDER BY f.CLASS;





/*
 PART 3: ZERO PASSENGER RECORD ANALYSIS
  Purpose: Calculate the total number and percentage of flight
  records having zero passengers.
   */



SELECT COUNT(*) AS Total_Records,
       SUM(CASE WHEN PASSENGERS = 0 THEN 1 ELSE 0 END) AS Zero_Passenger_Records,   -- 3,344
       CAST(100.0 * SUM(CASE WHEN PASSENGERS = 0 THEN 1 ELSE 0 END) / COUNT(*)
            AS DECIMAL(5,1)) AS Zero_Passenger_Pct                                  -- 16.8
FROM FlightMetrics;



/*
 PART 4: CREATE BASE REPORTING VIEW
  Purpose:
  Combine flight, airline, airport, city and flight
  metrics data into one reusable reporting view.

  View Name:
  vw_Route_Traffic
  Benefit:  Instead of writing the same JOIN operations repeatedly, future analysis can use this view directly.
  Note: One row represents one Flight record.
*/

DROP VIEW IF EXISTS vw_Route_Traffic;


-- Create the base reporting view.
CREATE VIEW vw_Route_Traffic AS
SELECT f.FLIGHT_ID,
       al.UNIQUE_CARRIER_NAME AS AIRLINE,
       f.ORIGIN_AIRPORT_ID,
       ao.AIRPORT_CODE AS ORIGIN_CODE,
       co.CITYNAME AS ORIGIN_CITY,
       ao.STATE_ABR AS ORIGIN_STATE,
       co.POPULATION AS ORIGIN_CITY_POP,
       f.DEST_AIRPORT_ID,
       ad.AIRPORT_CODE AS DEST_CODE,
       cd.CITYNAME AS DEST_CITY,
       ad.STATE_ABR AS DEST_STATE,
       cd.POPULATION AS DEST_CITY_POP,
       f.DISTANCE,
       f.DISTANCE_GROUP,
       f.YEAR,
       f.MONTH,
       f.CLASS,
       CASE WHEN f.CLASS IN ('F', 'L') THEN 'Passenger service'
            ELSE 'All-cargo service' END AS SERVICE_TYPE,
       fm.PASSENGERS,
       fm.FREIGHT,
       fm.MAIL
FROM Flight f
JOIN FlightMetrics fm ON fm.FLIGHT_ID = f.FLIGHT_ID
JOIN Airline al ON al.AIRLINE_ID = f.AIRLINE_ID
JOIN Airport ao ON ao.AIRPORT_ID = f.ORIGIN_AIRPORT_ID
JOIN Airport ad ON ad.AIRPORT_ID = f.DEST_AIRPORT_ID
LEFT JOIN City co ON co.CITYID = ao.CITYID
LEFT JOIN City cd ON cd.CITYID = ad.CITYID;


  -- PART 5: REPORTING VIEW VALIDATION
  -- Purpose: Verify the total number of rows and total passengers  available in the newly created reporting view.

SELECT COUNT(*) AS View_Rows,                                      -- 19,926
       SUM(CAST(PASSENGERS AS BIGINT)) AS View_Passengers          -- 60,603,391
FROM vw_Route_Traffic;


/*PART 6: AIRPORT-LEVEL VS CITY-LEVEL ANALYSIS
  Purpose: Analyze passenger traffic across individual airports located within the same city.
  Example:
  Chicago has multiple airports, so this query displays
  passenger traffic separately for each airport.
   */



SELECT ORIGIN_CODE,ORIGIN_CITY, SUM(PASSENGERS) AS Origin_Passengers FROM vw_Route_Traffic
WHERE ORIGIN_CITY = 'Chicago' AND ORIGIN_STATE = 'IL'
GROUP BY ORIGIN_CODE,ORIGIN_CITY
ORDER BY Origin_Passengers DESC;


/*
  PART 7: TOP 10 BUSIEST ORIGIN AIRPORTS
  Purpose: Identify the top 10 origin airports based on total passenger traffic.
  Conditions:
  - Only Passenger service records
  - Exclude records having zero passengers
*/

SELECT TOP 10
       ORIGIN_CODE,ORIGIN_CITY,ORIGIN_STATE,
       SUM(PASSENGERS) AS Origin_Passengers,
       COUNT(*) AS Route_Records
FROM vw_Route_Traffic
WHERE SERVICE_TYPE = 'Passenger service' AND PASSENGERS > 0
GROUP BY ORIGIN_CODE, ORIGIN_CITY, ORIGIN_STATE
ORDER BY Origin_Passengers DESC;

