-- Data validation: Check for unmatched airport identifiers

SELECT
    COUNT(*) AS TotalFlights,
    SUM(CASE WHEN o.IATA_CODE IS NULL
        THEN 1 ELSE 0 END) AS UnmatchedOrigins,
    SUM(CASE WHEN d.IATA_CODE IS NULL
        THEN 1 ELSE 0 END) AS UnmatchedDestinations
FROM dbo.flights AS f
LEFT JOIN dbo.airports AS o
    ON f.ORIGIN_AIRPORT = o.IATA_CODE
LEFT JOIN dbo.airports AS d
    ON f.DESTINATION_AIRPORT = d.IATA_CODE;
