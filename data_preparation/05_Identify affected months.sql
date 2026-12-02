-- Data validation: Identify affected months

SELECT
    f.MONTH,
    COUNT(*) AS UnmatchedFlights
FROM dbo.flights AS f
LEFT JOIN dbo.airports AS a
    ON f.ORIGIN_AIRPORT = a.IATA_CODE
WHERE a.IATA_CODE IS NULL
GROUP BY f.MONTH
ORDER BY f.MONTH;
