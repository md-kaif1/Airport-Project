create database Flight_Analysis;
use Flight_Analysis;
select * from meta_data;

CREATE TABLE Airline (
    AIRLINE_ID INT PRIMARY KEY,
    UNIQUE_CARRIER VARCHAR(10),
    UNIQUE_CARRIER_NAME VARCHAR(100),
    UNIQUE_CARRIER_ENTITY VARCHAR(10)
);

CREATE TABLE Airport (
    AIRPORT_ID INT PRIMARY KEY,
    AIRPORT_SEQ_ID INT,
    CITY_MARKET_ID INT,
    AIRPORT_CODE VARCHAR(10),
    CITY_NAME VARCHAR(100),
    STATE_ABR CHAR(2),
    STATE_FIPS INT,
    STATE_NM VARCHAR(100),
    WAC INT
);

CREATE TABLE Flight (
    FLIGHT_ID INT AUTO_INCREMENT PRIMARY KEY,
    AIRLINE_ID INT,
    ORIGIN_AIRPORT_ID INT,
    DEST_AIRPORT_ID INT,
    DISTANCE FLOAT,
    DISTANCE_GROUP INT,
    YEAR INT,
    QUARTER INT,
    MONTH INT,
    CLASS CHAR(1),
    FOREIGN KEY (AIRLINE_ID) REFERENCES Airline(AIRLINE_ID),
    FOREIGN KEY (ORIGIN_AIRPORT_ID) REFERENCES Airport(AIRPORT_ID),
    FOREIGN KEY (DEST_AIRPORT_ID) REFERENCES Airport(AIRPORT_ID)
);

CREATE TABLE FlightMetrics (
    FLIGHT_ID INT,
    PASSENGERS FLOAT,
    FREIGHT FLOAT,
    MAIL FLOAT,
    FOREIGN KEY (FLIGHT_ID) REFERENCES Flight(FLIGHT_ID)
);

CREATE TABLE City (
	City_id INT AUTO_INCREMENT PRIMARY KEY,
    CityName VARCHAR(100),
    STATE_ABR CHAR(2),
    State_NM varchar(100) 
    );
    
    
INSERT INTO Airline (AIRLINE_ID, UNIQUE_CARRIER, UNIQUE_CARRIER_NAME, UNIQUE_CARRIER_ENTITY)
SELECT DISTINCT
    AIRLINE_ID,
    UNIQUE_CARRIER,
    UNIQUE_CARRIER_NAME,
    UNIQUE_CARRIER_ENTITY
FROM Meta_Data m
WHERE NOT EXISTS (
    SELECT 1
    FROM Airline a
    WHERE a.AIRLINE_ID = m.AIRLINE_ID
);


select * from airport;

INSERT INTO Airport (
    AIRPORT_ID, AIRPORT_SEQ_ID, CITY_MARKET_ID, AIRPORT_CODE,
    CITY_NAME, STATE_ABR, STATE_FIPS, STATE_NM, WAC
)
SELECT
    ORIGIN_AIRPORT_ID,
    ORIGIN_AIRPORT_SEQ_ID,
    ORIGIN_CITY_MARKET_ID,
    ORIGIN,
    ORIGIN_CITY_NAME,
    ORIGIN_STATE_ABR,
    ORIGIN_STATE_FIPS,
    ORIGIN_STATE_NM,
    ORIGIN_WAC
FROM Meta_Data m
WHERE NOT EXISTS (
    SELECT 1 FROM Airport a
    WHERE a.AIRPORT_ID = m.ORIGIN_AIRPORT_ID
)

UNION

SELECT
    DEST_AIRPORT_ID,
    DEST_AIRPORT_SEQ_ID,
    DEST_CITY_MARKET_ID,
    DEST,
    DEST_CITY_NAME,
    DEST_STATE_ABR,
    DEST_STATE_FIPS,
    DEST_STATE_NM,
    DEST_WAC
FROM Meta_Data m
WHERE NOT EXISTS (
    SELECT 1 FROM Airport a
    WHERE a.AIRPORT_ID = m.DEST_AIRPORT_ID
);



INSERT INTO Flight (
    AIRLINE_ID, ORIGIN_AIRPORT_ID, DEST_AIRPORT_ID,
    DISTANCE, DISTANCE_GROUP,
    YEAR, QUARTER, MONTH, CLASS
)
SELECT DISTINCT
    AIRLINE_ID,
    ORIGIN_AIRPORT_ID,
    DEST_AIRPORT_ID,
    DISTANCE,
    DISTANCE_GROUP,
    YEAR,
    QUARTER,
    MONTH,
    CLASS
FROM Meta_Data m
WHERE NOT EXISTS (
    SELECT 1
    FROM Flight f
    WHERE f.AIRLINE_ID = m.AIRLINE_ID
      AND f.ORIGIN_AIRPORT_ID = m.ORIGIN_AIRPORT_ID
      AND f.DEST_AIRPORT_ID = m.DEST_AIRPORT_ID
      AND f.YEAR = m.YEAR
      AND f.MONTH = m.MONTH
      AND f.QUARTER = m.QUARTER
      AND f.CLASS = m.CLASS
);


select * from flight;




select * from flight;


INSERT INTO City (CityName, STATE_ABR, State_NM)
SELECT DISTINCT
    CITY_NAME,
    STATE_ABR,
    STATE_NM
FROM Airport a
WHERE NOT EXISTS (
    SELECT 1
    FROM City c
    WHERE c.CityName = a.CITY_NAME
      AND c.STATE_ABR = a.STATE_ABR
);

INSERT INTO FlightMetrics (FLIGHT_ID, PASSENGERS, FREIGHT, MAIL)
SELECT
    f.FLIGHT_ID,
    CAST(NULLIF(m.PASSENGERS, '') AS UNSIGNED),
    CAST(NULLIF(m.FREIGHT, '') AS DECIMAL(12,2)),
    CAST(NULLIF(m.MAIL, '') AS DECIMAL(12,2))
FROM Meta_Data m
JOIN Flight f
  ON f.AIRLINE_ID = m.AIRLINE_ID
 AND f.ORIGIN_AIRPORT_ID = m.ORIGIN_AIRPORT_ID
 AND f.DEST_AIRPORT_ID = m.DEST_AIRPORT_ID
 AND f.YEAR = m.YEAR
 AND f.MONTH = m.MONTH
 AND f.QUARTER = m.QUARTER
 AND f.DISTANCE = m.DISTANCE
 AND f.CLASS = m.CLASS
WHERE NOT EXISTS (
    SELECT 1
    FROM FlightMetrics fm
    WHERE fm.FLIGHT_ID = f.FLIGHT_ID
);



### Data Analysis

### Route wise Flight analysis

SELECT 
    f.ORIGIN_AIRPORT_ID,
    f.DEST_AIRPORT_ID,
    a1.CITY_NAME AS ORIGIN_CITY,
    a2.CITY_NAME AS DEST_CITY,
    SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS
FROM Flight f
JOIN Flightmetrics fm ON f.FLIGHT_ID = fm.FLIGHT_ID
JOIN Airport a1 ON f.ORIGIN_AIRPORT_ID = a1.AIRPORT_ID
JOIN Airport a2 ON f.DEST_AIRPORT_ID = a2.AIRPORT_ID
GROUP BY f.ORIGIN_AIRPORT_ID, f.DEST_AIRPORT_ID
ORDER BY TOTAL_PASSENGERS DESC
limit 10;

## Total Passengers Served in the duration.

SELECT 
    f.YEAR,
    f.MONTH,
    round(SUM(fm.PASSENGERS)/1000000,2) AS TOTAL_PASSENGERS
FROM Flight f
JOIN Flightmetrics fm ON f.FLIGHT_ID = fm.FLIGHT_ID
GROUP BY f.YEAR, f.MONTH
ORDER BY f.YEAR, f.MONTH;

select * from flight;

##Average Passenger per origin city

SELECT
    f.ORIGIN_AIRPORT_ID,
    a.CITY_NAME AS ORIGIN_CITY,
	COUNT(f.fLIGHT_ID) AS TOTAL_FLIGHTS,
    SUM(fm.PASSENGERS) AS TOTAL_PASSANGERS,
	ROUND(AVG(fm.PASSENGERS),2) AS AVG_PASSENGER_PER_FLIGHT
FROM Flight f
JOIN Flightmetrics fm ON f.Flight_ID=fm.FLIGHT_ID
JOIN Airport a ON f.ORIGIN_AIRPORT_ID=a.AIRPORT_ID
GROUP BY f.ORIGIN_AIRPORT_ID
ORDER BY AVG_PASSENGER_PER_FLIGHT DESC;

##Average Passenger Per Destination city

SELECT
    f.DEST_AIRPORT_ID,
    a.CITY_NAME AS ORIGIN_CITY,
	COUNT(f.fLIGHT_ID) AS TOTAL_FLIGHTS,
    SUM(fm.PASSENGERS) AS TOTAL_PASSANGERS,
	ROUND(AVG(fm.PASSENGERS),2) AS AVG_PASSENGER_PER_FLIGHT
FROM Flight f
JOIN Flightmetrics fm ON f.Flight_ID=fm.FLIGHT_ID
JOIN Airport a ON f.DEST_AIRPORT_ID=a.AIRPORT_ID
GROUP BY f.DEST_AIRPORT_ID
ORDER BY AVG_PASSENGER_PER_FLIGHT DESC
LIMIT 7;


### Assess flight frequency and identify high-traffic corridors.
# To assess flight frequency and identify high-traffic corridors, we will:
# 1.Count how often each route (origin → destination) appears — that’s flight frequency.
# 2.Identify routes with the highest number of flights — these are high-traffic corridors.

SELECT 
    f.ORIGIN_AIRPORT_ID,
    f.DEST_AIRPORT_ID,
    a1.CITY_NAME AS ORIGIN_CITY,
    a2.CITY_NAME AS DEST_CITY,
    COUNT(*) AS FLIGHT_COUNT
FROM Flight f
JOIN Airport a1 ON f.ORIGIN_AIRPORT_ID = a1.AIRPORT_ID
JOIN Airport a2 ON f.DEST_AIRPORT_ID = a2.AIRPORT_ID
GROUP BY f.ORIGIN_AIRPORT_ID, f.DEST_AIRPORT_ID
ORDER BY FLIGHT_COUNT DESC
limit 10;

## Los Angels is a part of The top 10 busiest air routes.

select * from flight;
select * from airport;


### Compare passenger numbers across origin cities to identify top-performing airports.
## Total Passengers and Total No. of Flights

SELECT 
    a.CITY_NAME AS ORIGIN_CITY,
    SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,
    COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHTS
FROM Flight f
JOIN Flightmetrics fm ON f.FLIGHT_ID = fm.FLIGHT_ID
JOIN Airport a ON f.ORIGIN_AIRPORT_ID = a.AIRPORT_ID
GROUP BY a.CITY_NAME
ORDER BY Total_Flights DESC;

## Destination City

SELECT 
    a.CITY_NAME AS ORIGIN_CITY,
    SUM(fm.PASSENGERS) AS TOTAL_PASSENGERS,
    COUNT(f.FLIGHT_ID) AS TOTAL_FLIGHTS
FROM Flight f
JOIN Flightmetrics fm ON f.FLIGHT_ID = fm.FLIGHT_ID
JOIN Airport a ON f.Dest_AIRPORT_ID = a.AIRPORT_ID
GROUP BY a.CITY_NAME
ORDER BY Total_Flights DESC;

## Corelation Between Population and Air Traffic.

select * from city;
select * from all_city_pop;

select substring_index(CityName,',',1) as City_Name,State_ABR,
State_NM, Population
from city c
left join all_city_pop as a
on a.city_name = c.Cityname;

update city
set CityName = SUBSTRING_INDEX(cityname,',',1);

SET SQL_Safe_Updates = 0;

select * from city;

create table City_New
(select City_id,substring_index(CityName,',',1) as City_Name,State_ABR,
State_NM, Population
from city c
left join all_city_pop as a
on a.city_name = c.Cityname);

select * from city_new;

use flight_analysis;

select * from airport;
Alter table city_new rename city;
select * from city;

update airport
set City_Name = SUBSTRING_INDEX(city_name,',',1);

SET SQL_Safe_Updates = 0;

use flight_analysis;

select * from airport;
Alter table city_new rename city;
select * from city;

update airport
set City_Name = SUBSTRING_INDEX(city_name,',',1);

SET SQL_Safe_Updates = 0;




### Analyse the relation between city population and airport traffic. 

## Cities as Origin
 
SELECT 
    c.city_name,
    c.population,
    SUM(fm.passengers) AS total_passengers
FROM all_city_pop c
JOIN airport a
    ON a.city_name = c.city_name
JOIN flight f
    ON f.origin_airport_id = a.airport_id
JOIN flightmetrics fm
    ON f.flight_id = fm.flight_id
GROUP BY c.city_name, c.population
ORDER BY total_passengers DESC;


SELECT 
    c.city_name,
    c.population,
    SUM(fm.passengers) AS total_passengers,
    ROUND(SUM(fm.passengers) / NULLIF(c.population, 0), 2) AS pass_pop_ratio
FROM all_city_pop c
JOIN airport a
    ON a.city_name = c.city_name
JOIN flight f
    ON f.origin_airport_id = a.airport_id
JOIN flightmetrics fm
    ON f.flight_id = fm.flight_id
GROUP BY c.city_name, c.population
ORDER BY pass_pop_ratio DESC;


## Cities as Destination
 
SELECT 
    c.city_name,
    c.population,
    SUM(fm.passengers) AS total_passengers,
    COUNT(DISTINCT f.flight_id) AS total_flights,
    ROUND(SUM(fm.passengers) / NULLIF(c.population, 0), 2) AS pass_pop_ratio
FROM all_city_pop c
JOIN airport a
    ON a.city_name = c.city_name
JOIN flight f
    ON f.dest_airport_id = a.airport_id
JOIN flightmetrics fm
    ON f.flight_id = fm.flight_id
GROUP BY c.city_name, c.population
ORDER BY pass_pop_ratio DESC;

