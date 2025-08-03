CREATE DATABASE IF NOT EXISTS week31;
USE week31;

SHOW TABLES;

USE week31;
SHOW TABLES;

# Q1. How many States were represented in the race
SELECT Count(Distinct State) as distinct_count 
FROM ff_race_50_updated

# Q2. What was the average time of Men vs Women
SELECT Gender, AVG(Total_minutes) as avg_time 
FROM ff_race_50_updated
GROUP BY Gender

# Q3. What were the Youngest and Oldest Ages in the race
SELECT Gender, Min(age) as youngest, Max(age) as oldest
FROM ff_race_50_updated
GROUP BY Gender

# Q4. What was the average time for each age group
WITH age_buckets AS (
SELECT total_minutes,
	case when age < 30 then 'age_20-29'
		 when age < 40 then 'age_30-39'
         when age < 50 then 'age_40-49'
         when age < 60 then 'age_50-59'
	else 'age_60+' end as age_group
FROM ff_race_50_updated
)

SELECT age_group, AVG(total_minutes) avg_race_time
FROM age_buckets
GROUP BY age_group

# Q5. Top 3 Males and Females
WITH gender_rank AS (
SELECT RANK() OVER (PARTITION BY Gender ORDER BY total_minutes ASC) as gender_rank,
fullname,
gender,
total_minutes
FROM ff_race_50_updated
)

SELECT *
FROM gender_rank
WHERE gender_rank < 4
ORDER BY total_minutes

# Making View
CREATE VIEW `view_ff_race_50` AS
SELECT 
	FullName,
    Place,
    Time,
    Total_Minutes,
    City,
    State,
    Age,
    Gender,
    latlong
FROM
    ff_race_50_updated