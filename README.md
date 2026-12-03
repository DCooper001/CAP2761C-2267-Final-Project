# Airline Flight Delays Analysis (2015)

CAP2761C – Final Project  
Miami Dade College

## Project Overview

For our final project, we analyzed airline flight data from 2015 to better understand flight delays, cancellations, and airline performance in the United States.

We used Azure SQL Database, T-SQL, Visual Studio Code, and DBCode to complete our analysis.

## Project Goals

- Compare airline performance and reliability.
- Identify airports and routes with frequent delays.
- Determine which months and days experience the most delays.
- Identify the main causes of delays and cancellations.
- Examine how flight distance affects arrival delays.
- Compare how well airlines recover from departure delays.

## Database

Our database contains seven tables.

| Table | Records |
|---|---:|
| flights | 5,819,079 |
| airlines | 14 |
| airports | 322 |
| cancellation_codes | 4 |
| months | 12 |
| days_of_week | 7 |
| airport_id_mapping | 307 |

[Download Database (BACPAC)](https://github.com/DCooper001/CAP2761C-2267-Final-Project/releases/tag/v1.0-database)

## Data Preparation

While checking our data, we noticed that flights from October used numerical airport IDs instead of three-letter airport codes.

We used official data from the Bureau of Transportation Statistics to create an airport mapping table and correct 486,165 flight records.

After making these corrections, we confirmed that all airport codes matched and no flight records were lost.

We also created two additional tables for months and days of the week to help with our analysis.

[Data Preparation SQL Files](data_preparation/)

## SQL Analysis

We created 12 analytical queries, one stored procedure, and one view.

Some of the SQL concepts used throughout the project include:

- JOINs
- GROUP BY and HAVING
- Subqueries
- CTEs
- Window functions
- CASE statements
- Stored procedures with IF/ELSE
- Views

[View SQL Queries](analysis/FlightDelayAnalysis.sql)

## Visualizations and Findings

### Average Arrival Delay by Airline

![Average Arrival Delay](visualizations/01_Average_Arrival_Delay_By_Airline.png)

Spirit had the highest average arrival delay at 14.47 minutes, while Alaska Airlines arrived ahead of schedule by an average of 0.98 minutes.

### Monthly Flight Delay Trends

![Monthly Flight Delays](visualizations/02_Monthly_Flight_Delay_Trends.png)

June had the highest percentage of delayed flights at 23.48%, while October had the lowest at 12.44%.

### Leading Causes of Flight Delays

![Flight Delay Causes](visualizations/03_Leading_Causes_of_Flight_Delays.png)

Late aircraft was the largest contributor to flight delays, followed by airline-related issues.

### Reasons for Flight Cancellations

![Flight Cancellations](visualizations/04_Reasons_for_Flight_Cancellations.png)

Weather was the most common reason for flight cancellations, accounting for 54.35% of all cancellations.

## Conclusion

Our analysis showed that flight performance varied depending on the airline, airport, time of year, and other factors.

Spirit Air Lines has a drastic reliability issue and should be avoided.

Domestic flights to and from New York are among the most delayed destinations

Delays are to be expected during the winter, but most especially June.

Flights should be planned around poor weather conditions, no matter the carrier.

Since our data is from 2015, these results may not reflect current airline performance.

## References

- [2015 Flight Delays and Cancellations Dataset](https://www.kaggle.com/datasets/usdot/flight-delays)
- [Bureau of Transportation Statistics](https://www.transtats.bts.gov/)
- [October 2015 Flight Data](https://transtats.bts.gov/PREZIP/On_Time_Reporting_Carrier_On_Time_Performance_1987_present_2015_10.zip)
