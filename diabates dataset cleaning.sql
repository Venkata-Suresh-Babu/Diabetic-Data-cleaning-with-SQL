--- DATA PRE-PROCESSING

SELECT * FROM diabetes

-- No. Of Rows
SELECT COUNT(*) AS total_rows
FROM diabetes

-- No. Of Columns
SELECT COUNT(*) AS total_columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME ='diabetes'

SELECT TOP 5 * 
FROM diabetes

-- Null Values from all columns
DECLARE @SQL NVARCHAR(MAX) = '';
SELECT @SQL = @SQL +
N'
SELECT ''' + COLUMN_NAME + N''' AS COLUMN_NAME,
COUNT(*) AS total_rows,
COUNT(['+COLUMN_NAME+N']) AS Non_Null,
COUNT(*) - COUNT(['+COLUMN_NAME+']) AS Null_Count
FROM diabetes
UNION ALL'
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'diabetes';

SET @SQL = LEFT(@SQL, LEN(@SQL) - LEN(N'UNION_ALL'));
EXEC sys.sp_executesql @SQL;

-- Duplicates in dataset
SELECT Patient_ID, COUNT(*) AS duplicate_count
FROM diabetes
GROUP BY Patient_ID
HAVING COUNT(*) > 1

-- Fill the age coulumn null values
UPDATE diabetes
SET Age = CEILING(AGE)

-- Avgerage age
SELECT AVG(Age) as avg_age
FROM diabetes

-- Handling Null values
UPDATE diabetes
SET Age = (
		SELECT AVG(Age)
		FROM diabetes
)
WHERE Age IS NULL

-- Average Height
SELECT CEILING(AVG(Height_cm)) AS avg_height
FROM diabetes

UPDATE diabetes
SET Height_cm = (
	SELECT CEILING(AVG(Height_cm))
	FROM diabetes
)
WHERE Height_cm IS NULL

SELECT Height_cm FROM diabetes WHERE Height_cm IS NULL


SELECT Physical_Activity_Level, COUNT(Physical_Activity_Level) AS Physical_count
FROM diabetes
GROUP BY Physical_Activity_Level
ORDER BY Physical_count DESC

UPDATE diabetes
SET Physical_Activity_Level = 'No Activity'
WHERE Physical_Activity_Level IS NULL

SELECT Exercise_Hours_Per_Week, COUNT(Exercise_Hours_Per_Week) AS Exercise_count
FROM diabetes
GROUP BY Exercise_Hours_Per_Week
ORDER BY Exercise_count DESC


SELECT Country, CEILING(AVG(Weight_kg)) AS avg_weight
FROM diabetes
GROUP BY Country
ORDER BY avg_weight DESC;


-- Fill Avg weight in null values according to country
-- CTE Table
WITH CountryAverageWeight AS (
	SELECT Country, CEILING(AVG(Weight_kg)) AS Avg_Weight
	FROM diabetes
	WHERE Weight_kg IS NOT NULL
	GROUP BY Country
)
-- Fill null values in Weight_kg
UPDATE d
SET d.Weight_kg  = c.Avg_Weight
FROM diabetes d
JOIN CountryAverageWeight c
	ON d.Country = c.Country
WHERE d.Weight_kg is NULL

-- Medication_Adherence null values
SELECT Medication_Adherence, COUNT(Medication_Adherence) AS Medication_count
FROM diabetes
GROUP BY Medication_Adherence
ORDER BY Medication_count DESC

UPDATE diabetes
SET Medication_Adherence = 'Good'
WHERE Medication_Adherence IS NULL

-- Fill null values in Blood_Glucose, HbA1c, Total_Cholesterol, HDL, LDL, Exercise_Hours_Per_Week, 
--Daily_Walking_Minutes, Sleep_Hours

-- Creating a CTE Table for age grouping
WITH AgeGroupAvg AS (
	SELECT
		CASE
			WHEN Age BETWEEN 18 AND 29 THEN '18-29'
			WHEN Age BETWEEN 30 AND 39 THEN '30-39'
			WHEN Age BETWEEN 40 AND 49 THEN '40-49'
			WHEN Age BETWEEN 50 AND 59 THEN '50-59'
			WHEN Age >= 60 THEN '60+'
		END AS Age_Group,
		ROUND(AVG(Blood_Glucose),2) AS Avg_Blood_Glucose,
		ROUND(AVG(HbA1c),2) AS Avg_HbA1c,
		ROUND(AVG(Total_Cholesterol),2) AS Avg_Total_Cholesterol,
		ROUND(AVG(HDL),2) AS Avg_HDL,
		ROUND(AVG(LDL),2) AS Avg_LDL,
		ROUND(AVG(Triglycerides),2) AS Avg_Triglycerides,
		ROUND(AVG(Exercise_Hours_Per_Week),2) AS Avg_Exercise_Hours_Per_Week,
		ROUND(AVG(Daily_Walking_Minutes),2) AS Avg_Daily_Walking_Minutes,
		ROUND(AVG(Sleep_Hours),2) AS Avg_Sleep_Hours
		
		FROM diabetes
		WHERE Age IS NOT NULL
		GROUP BY 
			CASE
				WHEN Age BETWEEN 18 AND 29 THEN '18-29'
				WHEN Age BETWEEN 30 AND 39 THEN '30-39'
				WHEN Age BETWEEN 40 AND 49 THEN '40-49'
				WHEN Age BETWEEN 50 AND 59 THEN '50-59'
				WHEN Age >= 60 THEN '60+'
			END
)
-- Fill these avg values in the null values
UPDATE d
SET 
	d.Blood_Glucose = COALESCE(d.Blood_Glucose, a.Avg_Blood_Glucose),
	d.HbA1c = COALESCE(d.HbA1c, a.Avg_HbA1c),
	d.Total_Cholesterol = COALESCE(d.Total_Cholesterol, a.Avg_Total_Cholesterol),
	d.HDL = COALESCE(d.HDL, a.Avg_HDL),
	d.LDL = COALESCE(d.LDL, a.Avg_LDL),
	d.Triglycerides = COALESCE(d.Triglycerides, a.Avg_Triglycerides),
	d.Exercise_Hours_Per_Week = COALESCE(d.Exercise_Hours_Per_Week, a.Avg_Exercise_Hours_Per_Week),
	d.Daily_Walking_Minutes = COALESCE(d.Daily_Walking_Minutes, a.Avg_Daily_Walking_Minutes),
	d.Sleep_Hours = COALESCE(d.Sleep_Hours, a.Avg_Sleep_Hours)
FROM diabetes d
JOIN AgeGroupAvg a 
		ON a.Age_Group = 
					CASE
						WHEN Age BETWEEN 18 AND 29 THEN '18-29'
						WHEN Age BETWEEN 30 AND 39 THEN '30-39'
						WHEN Age BETWEEN 40 AND 49 THEN '40-49'
						WHEN Age BETWEEN 50 AND 59 THEN '50-59'
						WHEN Age >= 60 THEN '60+'
					END
WHERE d.Blood_Glucose IS NULL
OR d.HbA1c IS NULL
OR d.Total_Cholesterol IS NULL
OR d.HDL IS NULL
OR d.LDL IS NULL
OR d.Triglycerides IS NULL
OR d.Exercise_Hours_Per_Week IS NULL
OR d.Daily_Walking_Minutes IS NULL
OR d.Sleep_Hours IS NULL


UPDATE diabetes
SET 
	HbA1c = ROUND(HbA1c,2),
	Total_Cholesterol = ROUND(Total_Cholesterol,2),
	HDL = ROUND(HDL ,2),
	LDL = ROUND(LDL ,2),
	Triglycerides = ROUND(LDL,2),
	Exercise_Hours_Per_Week = ROUND(Exercise_Hours_Per_Week,2),
	Daily_Walking_Minutes = ROUND(Daily_Walking_Minutes,2),
	Sleep_Hours = ROUND(Sleep_Hours,2),
	Height_cm = ROUND(Height_cm, 1),
	Weight_kg = ROUND(Weight_kg, 2),
	Blood_Glucose = ROUND(Blood_Glucose, 2),
	Insulin_Level = ROUND(Insulin_Level, 2),
	BMI = ROUND(BMI, 1),
	Waist_Circumference_cm = ROUND(Waist_Circumference_cm, 1),
	Fasting_Blood_Sugar = ROUND(Fasting_Blood_Sugar, 1),
	Blood_Pressure_Systolic = ROUND(Blood_Pressure_Systolic, 1),
	Daily_Water_Intake_L = ROUND(Daily_Water_Intake_L, 1)

-- Data cleaning end