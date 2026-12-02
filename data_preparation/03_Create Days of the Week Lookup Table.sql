-- Create Days of the Week Lookup Table

CREATE TABLE dbo.days_of_week (
    DAY_ID TINYINT PRIMARY KEY,
    DAY_NAME VARCHAR(10) NOT NULL,
    DAY_TYPE VARCHAR(10) NOT NULL
);

INSERT INTO dbo.days_of_week
    (DAY_ID, DAY_NAME, DAY_TYPE)
VALUES
    (1, 'Monday', 'Weekday'),
    (2, 'Tuesday', 'Weekday'),
    (3, 'Wednesday', 'Weekday'),
    (4, 'Thursday', 'Weekday'),
    (5, 'Friday', 'Weekday'),
    (6, 'Saturday', 'Weekend'),
    (7, 'Sunday', 'Weekend');

SELECT *
FROM dbo.days_of_week;
