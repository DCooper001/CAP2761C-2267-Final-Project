-- Query 1: Which airlines experienced the highest average arrival delays in 2015?
-- AvgArrivalDelay in minutes
SELECT
    a.AIRLINE AS AirlineName,
    COUNT(*) AS TotalFlights,
    CAST(ROUND(AVG(CAST(f.ARRIVAL_DELAY AS DECIMAL(10,2))), 2) AS FLOAT)
        AS AvgArrivalDelay
FROM dbo.flights AS f
INNER JOIN dbo.airlines AS a
    ON f.AIRLINE = a.IATA_CODE
WHERE f.CANCELLED = 0
    AND f.DIVERTED = 0
    AND f.ARRIVAL_DELAY IS NOT NULL
GROUP BY a.AIRLINE
ORDER BY AvgArrivalDelay DESC;

-- Query 2: Which months experienced the highest percentage of delayed flights?
SELECT
    m.MONTH_NAME AS MonthName,
    COUNT(*) AS TotalFlights,
    SUM(CASE
        WHEN f.ARRIVAL_DELAY >= 15 THEN 1
        ELSE 0
    END) AS DelayedFlights,
    CAST(
        SUM(CASE
            WHEN f.ARRIVAL_DELAY >= 15 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS DelayPercentage
FROM dbo.flights AS f
INNER JOIN dbo.months AS m
    ON f.MONTH = m.MONTH_ID
WHERE f.CANCELLED = 0
    AND f.DIVERTED = 0
    AND f.ARRIVAL_DELAY IS NOT NULL
GROUP BY m.MONTH_ID, m.MONTH_NAME, m.SEASON
ORDER BY m.MONTH_ID ASC;

-- Query 3: Which airports experienced the highest average departure delays among airports with at least 10,000 eligible departures?
SELECT TOP 10
    a.IATA_CODE AS AirportCode,
    a.AIRPORT AS AirportName,
    a.CITY AS City,
    a.STATE AS State,
    COUNT(*) AS TotalDepartures,
    CAST(ROUND(AVG(CAST(f.ARRIVAL_DELAY AS DECIMAL(10,2))), 2) AS FLOAT)
        AS AvgDepartureDelay
FROM dbo.flights AS f
INNER JOIN dbo.airports AS a
    ON f.ORIGIN_AIRPORT = a.IATA_CODE
WHERE f.CANCELLED = 0
    AND f.DEPARTURE_DELAY IS NOT NULL
GROUP BY
    a.IATA_CODE,
    a.AIRPORT,
    a.CITY,
    a.STATE
HAVING COUNT(*) >= 10000
ORDER BY AvgDepartureDelay DESC;

-- Query 4: What were the most common reasons for flight cancellations in 2015?
SELECT
    c.CANCELLATION_DESCRIPTION AS CancellationReason,
    COUNT(*) AS TotalCancellations,
    CAST(
        COUNT(*) * 100.0 /
        (
            SELECT COUNT(*)
            FROM dbo.flights
            WHERE CANCELLED = 1
        )
        AS DECIMAL(10,2)
    ) AS CancellationPercentage
FROM dbo.flights AS f
INNER JOIN dbo.cancellation_codes AS c
    ON f.CANCELLATION_REASON = c.CANCELLATION_REASON
WHERE f.CANCELLED = 1
GROUP BY c.CANCELLATION_DESCRIPTION
ORDER BY TotalCancellations DESC;

-- Query 5: Which days of the week experienced the highest percentage of delayed flights?
;WITH DailyFlightStats AS
(
    SELECT
        DAY_OF_WEEK,
        COUNT(*) AS TotalFlights,
        SUM(CASE
            WHEN ARRIVAL_DELAY >= 15 THEN 1
            ELSE 0
        END) AS DelayedFlights
    FROM dbo.flights
    WHERE CANCELLED = 0
        AND DIVERTED = 0
        AND ARRIVAL_DELAY IS NOT NULL
    GROUP BY DAY_OF_WEEK
)
SELECT
    d.DAY_NAME AS DayName,
    s.TotalFlights,
    s.DelayedFlights,
    CAST(
        s.DelayedFlights * 100.0 / s.TotalFlights
        AS DECIMAL(10,2)
    ) AS DelayPercentage
FROM DailyFlightStats AS s
INNER JOIN dbo.days_of_week AS d
    ON s.DAY_OF_WEEK = d.DAY_ID
ORDER BY DelayPercentage DESC;

-- Query 6: How do airlines rank based on the percentage of flights delayed by 15 minutes or more?
;WITH AirlineStats AS
(
    SELECT
        a.AIRLINE AS AirlineName,
        COUNT(*) AS TotalFlights,
        --Count number of delayed flights where the flight delay is over 15 minutes.
        SUM(CASE
            WHEN f.ARRIVAL_DELAY >= 15 THEN 1
            ELSE 0
        END) AS DelayedFlights,
        CAST(
            SUM(CASE
                WHEN f.ARRIVAL_DELAY >= 15 THEN 1
                ELSE 0
            END) / COUNT(*) * 100
            AS DECIMAL(10,2)
        ) AS DelayPercentage
    FROM dbo.flights AS f
    INNER JOIN dbo.airlines AS a
        ON f.AIRLINE = a.IATA_CODE
    WHERE f.CANCELLED = 0
        AND f.DIVERTED = 0
        AND f.ARRIVAL_DELAY IS NOT NULL
    GROUP BY a.AIRLINE
)
SELECT
    RANK() OVER (ORDER BY DelayPercentage DESC) AS DelayRank,
    AirlineName,
    TotalFlights,
    DelayedFlights,
    DelayPercentage
FROM AirlineStats
ORDER BY DelayRank;

-- Query 7: Which flight routes experienced the highest percentage of delayed flights among routes with at least 1,000 eligible flights?
SELECT TOP 10
    o.IATA_CODE AS OriginCode,
    o.CITY AS OriginCity,
    d.IATA_CODE AS DestinationCode,
    d.CITY AS DestinationCity,
    COUNT(*) AS TotalFlights,
    SUM(CASE
        WHEN f.ARRIVAL_DELAY >= 15 THEN 1
        ELSE 0
    END) AS DelayedFlights,
    CAST(
        SUM(CASE
            WHEN f.ARRIVAL_DELAY >= 15 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS DelayPercentage
FROM dbo.flights AS f
INNER JOIN dbo.airports AS o
    ON f.ORIGIN_AIRPORT = o.IATA_CODE
INNER JOIN dbo.airports AS d
    ON f.DESTINATION_AIRPORT = d.IATA_CODE
WHERE f.CANCELLED = 0
    AND f.DIVERTED = 0
    AND f.ARRIVAL_DELAY IS NOT NULL
GROUP BY
    o.IATA_CODE,
    o.CITY,
    d.IATA_CODE,
    d.CITY
HAVING COUNT(*) >= 1000
ORDER BY DelayPercentage DESC;

-- Query 8: Which contributing factors accounted for the greatest number of flight delay minutes?
SELECT
--Used Format() fucntion to make BIGINTs easily readable
    FORMAT(SUM(CAST(AIR_SYSTEM_DELAY AS BIGINT)),'N0') AS TotalAirSystemDelay,
    FORMAT(SUM(CAST(SECURITY_DELAY AS BIGINT)),'N0') AS TotalSecurityDelay,
    FORMAT(SUM(CAST(AIRLINE_DELAY AS BIGINT)),'N0') AS TotalAirlineDelay,
    FORMAT(SUM(CAST(LATE_AIRCRAFT_DELAY AS BIGINT)),'N0') AS TotalLateAircraftDelay,
    FORMAT(SUM(CAST(WEATHER_DELAY AS BIGINT)),'N0') AS TotalWeatherDelay
FROM dbo.flights
WHERE CANCELLED = 0 AND DIVERTED = 0
    AND ARRIVAL_DELAY >= 15;

-- Query 9: Which airlines experienced the highest percentage of cancelled flights?
SELECT
    a.AIRLINE AS AirlineName,
    COUNT(*) AS TotalFlights,
    SUM(CASE
        WHEN f.CANCELLED = 1 THEN 1
        ELSE 0
    END) AS CancelledFlights,
    CAST(
        SUM(CASE
            WHEN f.CANCELLED = 1 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    )  AS CancellationRate
FROM dbo.flights AS f
INNER JOIN dbo.airlines AS a
    ON f.AIRLINE = a.IATA_CODE
GROUP BY a.AIRLINE
ORDER BY CancellationRate DESC;

-- Query 10: How does flight distance relate to arrival delay frequency and average delay?
;WITH FlightDistanceGroups AS
(
    SELECT
        DISTANCE,
        ARRIVAL_DELAY,
        CASE
            WHEN DISTANCE < 500 THEN 'Short Distance'
            WHEN DISTANCE < 1000 THEN 'Medium Distance'
            WHEN DISTANCE < 2000 THEN 'Long Distance'
            ELSE 'Extended Distance'
        END AS DistanceCategory
    FROM dbo.flights
    WHERE CANCELLED = 0
        AND DIVERTED = 0
        AND ARRIVAL_DELAY IS NOT NULL
        AND DISTANCE IS NOT NULL
)
SELECT
    DistanceCategory,
    FORMAT(COUNT(*),'N0') AS TotalFlights,
    SUM(CASE
        WHEN ARRIVAL_DELAY >= 15 THEN 1
        ELSE 0
    END) AS DelayedFlights,
    CAST(
        SUM(CASE
            WHEN ARRIVAL_DELAY >= 15 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS DelayPercentage,
    CAST(ROUND(AVG(CAST(ARRIVAL_DELAY AS DECIMAL(10,2))), 2) AS FLOAT)
        AS AvgArrivalDelay
FROM FlightDistanceGroups
GROUP BY DistanceCategory
ORDER BY MIN(DISTANCE);

-- Query 11: How does flight delay frequency differ between weekdays and weekends across seasons?
SELECT
    m.SEASON AS Season,
    d.DAY_TYPE AS DayType,
    COUNT(*) AS TotalFlights,
    SUM(CASE
        WHEN f.ARRIVAL_DELAY >= 15 THEN 1
        ELSE 0
    END) AS DelayedFlights,
    CAST(
        SUM(CASE
            WHEN f.ARRIVAL_DELAY >= 15 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS DelayPercentage,
    ROUND(AVG(CAST(f.ARRIVAL_DELAY AS DECIMAL(10,2))), 2)
        AS AvgArrivalDelay
FROM dbo.flights AS f
INNER JOIN dbo.months AS m
    ON f.MONTH = m.MONTH_ID
INNER JOIN dbo.days_of_week AS d
    ON f.DAY_OF_WEEK = d.DAY_ID
WHERE f.CANCELLED = 0
    AND f.DIVERTED = 0
    AND f.ARRIVAL_DELAY IS NOT NULL
GROUP BY
    m.SEASON,
    d.DAY_TYPE
ORDER BY DelayPercentage DESC;

-- Query 12: Which airlines were most successful at recovering from significant departure delays?
SELECT
    a.AIRLINE AS AirlineName,
    COUNT(*) AS DelayedDepartures,
    SUM(CASE
        WHEN f.ARRIVAL_DELAY < 15 THEN 1
        ELSE 0
    END) AS RecoveredFlights,
    CAST(SUM(CASE
            WHEN f.ARRIVAL_DELAY < 15 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS RecoveryPercentage,
    CAST(ROUND(AVG(CAST(
            f.DEPARTURE_DELAY - f.ARRIVAL_DELAY
            AS DECIMAL(10,2))), 2) AS FLOAT
    ) AS AvgMinutesRecovered
FROM dbo.flights AS f
INNER JOIN dbo.airlines AS a
    ON f.AIRLINE = a.IATA_CODE
WHERE f.CANCELLED = 0
    AND f.DIVERTED = 0
    AND f.DEPARTURE_DELAY >= 15
    AND f.ARRIVAL_DELAY IS NOT NULL
GROUP BY a.AIRLINE
ORDER BY RecoveryPercentage DESC;

-- Stored Procedure: Retrieve performance statistics for a specified airline.
DROP PROCEDURE IF EXISTS dbo.usp_AirlinePerformance

GO
CREATE PROCEDURE dbo.usp_AirlinePerformance
    @AirlineCode NVARCHAR(50)
AS
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM dbo.airlines
        WHERE IATA_CODE = @AirlineCode
    )
    BEGIN
        SELECT
            a.AIRLINE AS AirlineName,
            COUNT(*) AS TotalFlights,
            SUM(CASE
                WHEN f.ARRIVAL_DELAY >= 15 THEN 1
                ELSE 0
            END) AS DelayedFlights,
            CAST(
                SUM(CASE
                    WHEN f.ARRIVAL_DELAY >= 15 THEN 1
                    ELSE 0
                END) * 100.0 / COUNT(*)
                AS DECIMAL(10,2)
            ) AS DelayPercentage,
            ROUND(
                AVG(CAST(f.ARRIVAL_DELAY AS DECIMAL(10,2))),
                2
            ) AS AvgArrivalDelay
        FROM dbo.flights AS f
        INNER JOIN dbo.airlines AS a
            ON f.AIRLINE = a.IATA_CODE
        WHERE f.AIRLINE = @AirlineCode
            AND f.CANCELLED = 0
            AND f.DIVERTED = 0
            AND f.ARRIVAL_DELAY IS NOT NULL
        GROUP BY a.AIRLINE;
    END
    ELSE
    BEGIN
        PRINT 'Invalid airline code. Please enter a valid IATA code.';
    END
END;
GO

-- Test stored procedure: valid code.
EXEC dbo.usp_AirlinePerformance @AirlineCode = 'UA';

-- Test stored procedure: invalid code (message expected).
EXEC dbo.usp_AirlinePerformance @AirlineCode = 'XX';

-- View: Summarize airline arrival performance for eligible flights.
DROP VIEW IF EXISTS dbo.vAirlinePerformance

GO
CREATE VIEW dbo.vAirlinePerformance
AS
SELECT
    a.IATA_CODE AS AirlineCode,
    a.AIRLINE AS AirlineName,
    COUNT(*) AS TotalFlights,
    SUM(CASE
        WHEN f.ARRIVAL_DELAY >= 15 THEN 1
        ELSE 0
    END) AS DelayedFlights,
    SUM(CASE
        WHEN f.ARRIVAL_DELAY < 15 THEN 1
        ELSE 0
    END) AS OnTimeFlights,
    CAST(
        SUM(CASE
            WHEN f.ARRIVAL_DELAY >= 15 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS DelayPercentage,
    ROUND(
        AVG(CAST(f.ARRIVAL_DELAY AS DECIMAL(10,2))),
        2
    ) AS AvgArrivalDelay
FROM dbo.flights AS f
INNER JOIN dbo.airlines AS a
    ON f.AIRLINE = a.IATA_CODE
WHERE f.CANCELLED = 0
    AND f.DIVERTED = 0
    AND f.ARRIVAL_DELAY IS NOT NULL
GROUP BY
    a.IATA_CODE,
    a.AIRLINE;
GO

-- Test the airline performance view.
SELECT *
FROM dbo.vAirlinePerformance
ORDER BY DelayPercentage DESC;
