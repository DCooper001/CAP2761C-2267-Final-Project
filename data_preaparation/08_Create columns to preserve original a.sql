-- Create columns to preserve original airport identifiers

ALTER TABLE dbo.flights
ADD ORIGINAL_ORIGIN_AIRPORT_ID NVARCHAR(50) NULL,
    ORIGINAL_DESTINATION_AIRPORT_ID NVARCHAR(50) NULL;
