-- Create Months Lookup Table

CREATE TABLE dbo.months (
    MONTH_ID TINYINT PRIMARY KEY,
    MONTH_NAME VARCHAR(10) NOT NULL,
    SEASON VARCHAR(10) NOT NULL
);

INSERT INTO dbo.months
    (MONTH_ID, MONTH_NAME, SEASON)
VALUES
    (1, 'January', 'Winter'),
    (2, 'February', 'Winter'),
    (3, 'March', 'Spring'),
    (4, 'April', 'Spring'),
    (5, 'May', 'Spring'),
    (6, 'June', 'Summer'),
    (7, 'July', 'Summer'),
    (8, 'August', 'Summer'),
    (9, 'September', 'Fall'),
    (10, 'October', 'Fall'),
    (11, 'November', 'Fall'),
    (12, 'December', 'Winter');

SELECT *
FROM dbo.months;
