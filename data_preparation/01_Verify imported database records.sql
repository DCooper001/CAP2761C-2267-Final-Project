-- Verify imported database records

SELECT COUNT(*) AS TotalAirlines
FROM dbo.airlines;

SELECT COUNT(*) AS TotalAirports
FROM dbo.airports;

SELECT COUNT(*) AS TotalCancellationCodes
FROM dbo.cancellation_codes;

SELECT COUNT(*) AS TotalFlights
FROM dbo.flights;
