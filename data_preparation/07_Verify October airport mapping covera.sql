-- Verify October airport mapping coverage

SELECT
    COUNT(*) AS TotalOctoberFlights,
    SUM(CASE WHEN o.AIRPORT_ID IS NULL
        THEN 1 ELSE 0 END) AS UnmappedOrigins,
    SUM(CASE WHEN d.AIRPORT_ID IS NULL
        THEN 1 ELSE 0 END) AS UnmappedDestinations
FROM dbo.flights AS f
LEFT JOIN dbo.airport_id_mapping AS o
    ON f.ORIGIN_AIRPORT = o.AIRPORT_ID
LEFT JOIN dbo.airport_id_mapping AS d
    ON f.DESTINATION_AIRPORT = d.AIRPORT_ID
WHERE f.MONTH = 10;
