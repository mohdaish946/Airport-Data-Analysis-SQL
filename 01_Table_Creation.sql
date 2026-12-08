/*
PROJECT: Airline Data Analysis
SCRIPT: 01_Table_Creation.sql
DATABASE: Flight_Analysis
PURPOSE:
Create database tables and establish relationships
using Primary Keys, Foreign Keys and Check Constraints.
*/


-- 1. Create Airline Table
-- Stores airline identification and carrier details.

CREATE TABLE Airline (
AIRLINE_ID INT PRIMARY KEY,
UNIQUE_CARRIER VARCHAR(10) NOT NULL,
UNIQUE_CARRIER_NAME VARCHAR(100) NOT NULL
);


-- 2. Create City Table
-- Stores city details, state information and population.
-- CITYID is an automatically generated primary key.
-- Unique constraint prevents duplicate city-state combinations.

CREATE TABLE City (
CITYID INT IDENTITY(1,1) PRIMARY KEY,
CITYNAME VARCHAR(100) NOT NULL,
STATE_ABR CHAR(2) NOT NULL,
STATE_NM VARCHAR(100),
POPULATION INT NULL,                                 
CONSTRAINT UQ_City UNIQUE (CITYNAME, STATE_ABR)
);



-- 3. Create Airport Table
-- Stores airport details and links airports with cities.
-- CITYID is a foreign key referencing the City table.

CREATE TABLE Airport (
AIRPORT_ID INT PRIMARY KEY,
AIRPORT_SEQ_ID INT,
CITY_MARKET_ID INT,
AIRPORT_CODE VARCHAR(10) NOT NULL UNIQUE, 
CITY_NAME VARCHAR(100),
STATE_ABR CHAR(2),
STATE_FIPS INT,
STATE_NM VARCHAR(100),
WAC INT,
CITYID INT NULL,
CONSTRAINT FK_Airport_City FOREIGN KEY (CITYID) REFERENCES City(CITYID)
);





-- 4. Create Flight Table
-- Stores flight information, airline details,
-- origin and destination airports, distance and time period.
-- Foreign keys establish relationships with Airline and Airport.
-- Check constraints validate month and quarter values.

CREATE TABLE Flight (
    FLIGHT_ID INT IDENTITY(1,1) PRIMARY KEY,
    AIRLINE_ID INT NOT NULL,
    ORIGIN_AIRPORT_ID INT NOT NULL,
    DEST_AIRPORT_ID INT NOT NULL,
    DISTANCE INT,
    DISTANCE_GROUP INT,
    YEAR INT NOT NULL,
    QUARTER INT NOT NULL,
    MONTH INT NOT NULL,
    CLASS CHAR(1) NOT NULL,
    UNIQUE_CARRIER_ENTITY VARCHAR(10),
    CONSTRAINT FK_Flight_Airline FOREIGN KEY (AIRLINE_ID) REFERENCES Airline(AIRLINE_ID),
    CONSTRAINT FK_Flight_Origin FOREIGN KEY (ORIGIN_AIRPORT_ID) REFERENCES Airport(AIRPORT_ID),
    CONSTRAINT FK_Flight_Dest FOREIGN KEY (DEST_AIRPORT_ID) REFERENCES Airport(AIRPORT_ID),
    CONSTRAINT CK_Flight_Month CHECK (MONTH BETWEEN 1 AND 12),
    CONSTRAINT CK_Flight_Quarter CHECK (QUARTER BETWEEN 1 AND 4)
    );







-- 5. Create FlightMetrics Table
-- Stores passenger, freight and mail information for each flight.
-- FLIGHT_ID acts as both Primary Key and Foreign Key.
-- Check constraint prevents negative metric values.

    CREATE TABLE FlightMetrics (
    FLIGHT_ID INT PRIMARY KEY,
    PASSENGERS INT NOT NULL,
    FREIGHT BIGINT NOT NULL,
    MAIL BIGINT NOT NULL,
    CONSTRAINT FK_Metrics_Flight FOREIGN KEY (FLIGHT_ID) REFERENCES Flight(FLIGHT_ID),
    CONSTRAINT CK_Metrics_NonNegative CHECK (PASSENGERS >= 0 AND FREIGHT >= 0 AND MAIL >= 0)
    );




-- Display records from all tables to check table availability.
select * from Airline
select * from City 
select * from Airport 
select * from Flight 
select * from FlightMetrics 



