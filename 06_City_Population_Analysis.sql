/*
 Script      : 06_City_Population_Analysis.sql
 Description : Explore and clean city population data, match city names and create a new table containing city population information.
*/




/*
  PART 1: POPULATION DATASET EXPLORATION
  Purpose: Inspect the population dataset before performing data cleaning and matching operations.
*/


select * from all_city_pop;


SELECT TOP 5 * FROM all_city_pop;

/*
  PART 2: CITY NAME MATCHING
  Purpose: Compare city names in the City table with city names in the population dataset.
  LEFT JOIN: Keeps all records from City and returns matching population information wherever available.
*/



SELECT
    LEFT(c.CITYNAME, CHARINDEX(',', c.CITYNAME + ',') - 1) AS CITY_NAME,
    c.STATE_ABR,
    c.STATE_NM,
    a.POPULATION
FROM city c
LEFT JOIN all_city_pop as a
ON a.CITY_NAME = c.CITYNAME;

/*
  PART 3: CITY NAME CLEANING
  Purpose: Remove the additional text appearing after a comma in the CITYNAME column.
  Example:
  Before: City Name, Additional Information
  After : City Name
  Note:
  This UPDATE modifies the existing City table.
*/


UPDATE CITY
SET CITYNAME = LEFT(CITYNAME, CHARINDEX(',', CITYNAME + ',') - 1);


select * from city

/*
  PART 4: CREATE CITY_NEW TABLE
  Purpose: Combine cleaned city information with population
  data and store the result in a new physical table.
  SELECT INTO:
  Creates a new table and inserts the query results
  into that table.
*/
    
SELECT
    c.CITYID,
    LEFT(c.CITYNAME, CHARINDEX(',', c.CITYNAME + ',') - 1) AS CITY_NAME,
    c.STATE_ABR,
    c.STATE_NM,
    a.POPULATION
INTO City_New
FROM City c
LEFT JOIN all_city_pop a
ON a.City_Name = c.CityName;

select * from City_New;




