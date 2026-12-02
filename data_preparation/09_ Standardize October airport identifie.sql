-- Standardize October airport identifiers
-- Preserve original numeric identifiers

UPDATE f
SET
    f.ORIGINAL_ORIGIN_AIRPORT_ID = f.ORIGIN_AIRPORT,
    f.ORIGINAL_DESTINATION_AIRPORT_ID = f.DESTINATION_AIRPORT,
    f.ORIGIN_AIRPORT = o.IATA_CODE,
    f.DESTINATION_AIRPORT = d.IATA_CODE
FROM dbo.flights AS f
INNER JOIN dbo.airport_id_mapping AS o
    ON f.ORIGIN_AIRPORT = o.AIRPORT_ID
INNER JOIN dbo.airport_id_mapping AS d
    ON f.DESTINATION_AIRPORT = d.AIRPORT_ID
WHERE f.MONTH = 10;
