
-- Script      : 05_SQL_Analysis.sql
 -- Description : Business analysis of flight routes, passenger traffic, flight frequency and airport performance.


/*
  PART 1: ROUTE-WISE PASSENGER ANALYSIS
  Business Question: Which flight routes have the highest passenger traffic?
  Purpose: Identify the top 10 busiest routes based on total passenger count.
*/


SELECT TOP 10
    f.ORIGIN_AIRPORT_ID,
    f.DEST_AIRPORT_ID,
    a1.CITY_NAME AS ORIGIN_CITY,
    a2.CITY_NAME AS DEST_CITY,
    SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS
FROM Flight f
JOIN Flightmetrics fm
ON f.FLIGHT_ID = fm.FLIGHT_ID
JOIN Airport a1 
ON f.ORIGIN_AIRPORT_ID = a1.AIRPORT_ID
JOIN Airport a2 
ON f.DEST_AIRPORT_ID = a2.AIRPORT_ID
GROUP BY
    f.ORIGIN_AIRPORT_ID,
    f.DEST_AIRPORT_ID,
    a1.CITY_NAME,
    a2.CITY_NAME
ORDER BY TOTAL_PASSENGERS DESC;


/*
  PART 2: MONTHLY PASSENGER ANALYSIS
  Business Question: How many passengers were served in each month?
  Purpose: Analyze passenger traffic trends across different years and months.
*/

SELECT 
    f.YEAR,
    f.MONTH,
    round(SUM(fm.PASSENGERS)/1000000.0,2) AS TOTAL_PASSENGERS
FROM Flight f
JOIN Flightmetrics fm ON f.FLIGHT_ID = fm.FLIGHT_ID
GROUP BY f.YEAR, f.MONTH
ORDER BY f.YEAR, f.MONTH;




/*
  PART 3: AVERAGE PASSENGERS PER ORIGIN CITY
  Business Question: Which origin airports handle the highest average number of passengers per flight?
  Metrics:
  - Total flights
  - Total passengers
  - Average passengers per flight
*/


-- 3.1 Average passengers across all origin airports.

SELECT
    f.ORIGIN_AIRPORT_ID,
    a.CITY_NAME AS ORIGIN_CITY,
    COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHTS,
    SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,
    ROUND(AVG(fm.PASSENGERS), 2) AS AVG_PASSENGERS_PER_FLIGHT
FROM Flight f
JOIN FlightMetrics fm ON f.FLIGHT_ID = fm.FLIGHT_ID
JOIN Airport a ON f.ORIGIN_AIRPORT_ID = a.AIRPORT_ID
GROUP BY
    f.ORIGIN_AIRPORT_ID,
    a.CITY_NAME
ORDER BY AVG_PASSENGERS_PER_FLIGHT DESC;

-- 3.2 Top 7 origin airports by average passengers per flight.

SELECT TOP 7
    f.ORIGIN_AIRPORT_ID,
    a.CITY_NAME AS ORIGIN_CITY,
    COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHTS,
    SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,
    ROUND(AVG(fm.PASSENGERS), 2) AS AVG_PASSENGERS_PER_FLIGHT
FROM Flight f
JOIN FlightMetrics fm ON f.FLIGHT_ID = fm.FLIGHT_ID
JOIN Airport a ON f.ORIGIN_AIRPORT_ID = a.AIRPORT_ID
GROUP BY
    f.ORIGIN_AIRPORT_ID,
    a.CITY_NAME
ORDER BY AVG_PASSENGERS_PER_FLIGHT DESC;


/*
  PART 4: AVERAGE PASSENGERS PER DESTINATION CITY
  Business Question: Which destination airports receive the highest average number of passengers per flight?
*/


-- 4.1 Average passengers across all destination airports.

SELECT
    f.DEST_AIRPORT_ID,
    a.CITY_NAME AS DEST_CITY,
    COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHTS,
    SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,
    ROUND(AVG(fm.PASSENGERS), 2) AS AVG_PASSENGERS_PER_FLIGHT
FROM Flight f
JOIN FlightMetrics fm ON f.FLIGHT_ID = fm.FLIGHT_ID
JOIN Airport a ON f.DEST_AIRPORT_ID = a.AIRPORT_ID
GROUP BY
    f.DEST_AIRPORT_ID,
    a.CITY_NAME
ORDER BY
    AVG_PASSENGERS_PER_FLIGHT DESC;

-- 4.2 Top 7 destination airports by average passengers per flight.

SELECT TOP 7
    f.DEST_AIRPORT_ID,
    a.CITY_NAME AS DEST_CITY,
    COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHTS,
    SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,
    ROUND(AVG(fm.PASSENGERS), 2) AS AVG_PASSENGERS_PER_FLIGHT
FROM Flight f
JOIN FlightMetrics fm ON f.FLIGHT_ID = fm.FLIGHT_ID
JOIN Airport a ON f.DEST_AIRPORT_ID = a.AIRPORT_ID
GROUP BY
    f.DEST_AIRPORT_ID,
    a.CITY_NAME
ORDER BY
    AVG_PASSENGERS_PER_FLIGHT DESC;




/*
  PART 5: FLIGHT FREQUENCY AND BUSIEST ROUTES
  Business Question: Which routes have the highest number of flight records?

  Purpose: Count how frequently each origin-destination route appears in the dataset.
*/



-- 5.1 Flight frequency for all routes.

SELECT 
    f.ORIGIN_AIRPORT_ID,
    f.DEST_AIRPORT_ID,
    a1.CITY_NAME AS ORIGIN_CITY,
    a2.CITY_NAME AS DEST_CITY,
    COUNT(*) AS FLIGHT_COUNT
FROM Flight f
JOIN Airport a1 ON f.ORIGIN_AIRPORT_ID = a1.AIRPORT_ID
JOIN Airport a2 ON f.DEST_AIRPORT_ID = a2.AIRPORT_ID
GROUP BY f.ORIGIN_AIRPORT_ID,f.DEST_AIRPORT_ID,a1.CITY_NAME,a2.CITY_NAME
ORDER BY FLIGHT_COUNT DESC;


-- 5.2 Top 10 busiest routes by flight frequency.

SELECT TOP 10
    f.ORIGIN_AIRPORT_ID,
    f.DEST_AIRPORT_ID,
    a1.CITY_NAME AS ORIGIN_CITY,
    a2.CITY_NAME AS DEST_CITY,
    COUNT(*) AS FLIGHT_COUNT
FROM Flight f
JOIN Airport a1 ON f.ORIGIN_AIRPORT_ID = a1.AIRPORT_ID
JOIN Airport a2 ON f.DEST_AIRPORT_ID = a2.AIRPORT_ID
GROUP BY f.ORIGIN_AIRPORT_ID,f.DEST_AIRPORT_ID,a1.CITY_NAME,a2.CITY_NAME
ORDER BY FLIGHT_COUNT DESC;


/*
  PART 6: TOP-PERFORMING ORIGIN CITIES
  Business Question: Which origin cities generate the highest passenger traffic and flight activity?
*/


SELECT 
    a.CITY_NAME AS ORIGIN_CITY,
    SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,
    COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHTS
FROM Flight f
JOIN Flightmetrics fm ON f.FLIGHT_ID = fm.FLIGHT_ID
JOIN Airport a ON f.ORIGIN_AIRPORT_ID = a.AIRPORT_ID
GROUP BY a.CITY_NAME
ORDER BY Total_Flights DESC;

/*
  PART 7: TOP-PERFORMING DESTINATION CITIES
  Business Question: Which destination cities receive the highest passenger traffic and flight activity?
*/

SELECT
    a.CITY_NAME AS DEST_CITY,
    SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,
    COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHTS
FROM Flight f
JOIN FlightMetrics fm ON f.FLIGHT_ID = fm.FLIGHT_ID
JOIN Airport a ON f.DEST_AIRPORT_ID = a.AIRPORT_ID
GROUP BY a.CITY_NAME
ORDER BY TOTAL_FLIGHTS DESC;


UPDATE CITY
SET CITYNAME = LEFT(CITYNAME, CHARINDEX(',', CITYNAME + ',') - 1);

