# Diabetic Data Cleaning with SQL

A comprehensive T-SQL script designed to inspect, clean, and standardize a dataset of diabetic patient records. This repository details the step-by-step data preprocessing pipeline, addressing missing values, data type inconsistencies, and feature rounding to prepare the dataset for downstream analytical or machine learning workflows.

---

## 📌 Project Overview

Raw healthcare datasets often contain missing values, inconsistent categorical entries, and unrounded continuous variables. This project uses T-SQL (T-SQL / MS SQL Server) to transform raw diabetic patient records into a clean, structured, and reliable dataset.

### Key Cleaning Highlights
- **Dynamic Inspection**: Automated null count analysis across all dataset columns using dynamic SQL.
- **Categorical Imputation**: Filled missing categorical flags (e.g., `Physical_Activity_Level`, `Medication_Adherence`) using logical defaults based on population distributions.
- **Demographic Imputation**: Handled missing weight metrics by imputing country-level averages via Common Table Expressions (CTEs).
- **Age-Segmented Lab Imputation**: Derived missing clinical metrics (e.g., Blood Glucose, HbA1c, Cholesterol levels) by calculating averages grouped by age brackets (`18-29`, `30-39`, `40-49`, `50-59`, `60+`).
- **Data Standardization**: Standardized numerical precision across lab values, vitals, and lifestyle metrics.

---

## 🛠️ Data Preprocessing & Cleaning Workflow

### 1. Initial Exploration & Quality Audit
Before applying updates, the script profiles the dataset by checking total row/column counts, previewing sample records, and dynamically calculating missing values across all fields.

```sql
-- Count overall dataset rows and columns
SELECT COUNT(*) AS total_rows FROM diabetes;
SELECT COUNT(*) AS total_columns FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'diabetes';

-- Check for duplicate patient records
SELECT Patient_ID, COUNT(*) AS duplicate_count
FROM diabetes
GROUP BY Patient_ID
HAVING COUNT(*) > 1;
```

---

### 2. Demographic & Basic Imputation

- **Age & Height Imputation**: Missing values for patient age and height are replaced using population averages.
- **Country-based Weight Imputation**: Imputed missing weights based on the average weight per country using a CTE.

```sql
-- Fill null values in Weight_kg based on country average
WITH CountryAverageWeight AS (
    SELECT Country, CEILING(AVG(Weight_kg)) AS Avg_Weight
    FROM diabetes
    WHERE Weight_kg IS NOT NULL
    GROUP BY Country
)
UPDATE d
SET d.Weight_kg = c.Avg_Weight
FROM diabetes d
JOIN CountryAverageWeight c ON d.Country = c.Country
WHERE d.Weight_kg IS NULL;
```

---

### 3. Categorical Metric Normalization

Missing values in lifestyle and adherence indicators are assigned baseline values derived from class frequencies:
- `Physical_Activity_Level`: Defaults to `'No Activity'` when missing.
- `Medication_Adherence`: Defaults to `'Good'` when missing.

```sql
UPDATE diabetes
SET Physical_Activity_Level = 'No Activity'
WHERE Physical_Activity_Level IS NULL;

UPDATE diabetes
SET Medication_Adherence = 'Good'
WHERE Medication_Adherence IS NULL;
```

---

### 4. Age-Bracketed Lab & Lifestyle Imputation

To preserve demographic nuances in clinical results, missing lab metrics (such as `Blood_Glucose`, `HbA1c`, `HDL`, `LDL`, and `Triglycerides`) and daily habits (`Exercise_Hours_Per_Week`, `Sleep_Hours`, `Daily_Walking_Minutes`) are imputed using average values calculated within specific age groups.

```sql
WITH AgeGroupAvg AS (
    SELECT
        CASE
            WHEN Age BETWEEN 18 AND 29 THEN '18-29'
            WHEN Age BETWEEN 30 AND 39 THEN '30-39'
            WHEN Age BETWEEN 40 AND 49 THEN '40-49'
            WHEN Age BETWEEN 50 AND 59 THEN '50-59'
            WHEN Age >= 60 THEN '60+'
        END AS Age_Group,
        ROUND(AVG(Blood_Glucose), 2) AS Avg_Blood_Glucose,
        ROUND(AVG(HbA1c), 2) AS Avg_HbA1c,
        ROUND(AVG(Total_Cholesterol), 2) AS Avg_Total_Cholesterol,
        ROUND(AVG(HDL), 2) AS Avg_HDL,
        ROUND(AVG(LDL), 2) AS Avg_LDL,
        ROUND(AVG(Triglycerides), 2) AS Avg_Triglycerides,
        ROUND(AVG(Exercise_Hours_Per_Week), 2) AS Avg_Exercise_Hours_Per_Week,
        ROUND(AVG(Daily_Walking_Minutes), 2) AS Avg_Daily_Walking_Minutes,
        ROUND(AVG(Sleep_Hours), 2) AS Avg_Sleep_Hours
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
JOIN AgeGroupAvg a ON a.Age_Group = 
    CASE
        WHEN d.Age BETWEEN 18 AND 29 THEN '18-29'
        WHEN d.Age BETWEEN 30 AND 39 THEN '30-39'
        WHEN d.Age BETWEEN 40 AND 49 THEN '40-49'
        WHEN d.Age BETWEEN 50 AND 59 THEN '50-59'
        WHEN d.Age >= 60 THEN '60+'
    END;
```

---

### 5. Final Precision Standardization

All float and continuous columns are rounded to appropriate decimal precisions (1 or 2 places) to maintain uniform formatting across the database.

```sql
UPDATE diabetes
SET 
    HbA1c = ROUND(HbA1c, 2),
    Total_Cholesterol = ROUND(Total_Cholesterol, 2),
    HDL = ROUND(HDL, 2),
    LDL = ROUND(LDL, 2),
    Exercise_Hours_Per_Week = ROUND(Exercise_Hours_Per_Week, 2),
    Daily_Walking_Minutes = ROUND(Daily_Walking_Minutes, 2),
    Sleep_Hours = ROUND(Sleep_Hours, 2),
    Height_cm = ROUND(Height_cm, 1),
    Weight_kg = ROUND(Weight_kg, 2),
    Blood_Glucose = ROUND(Blood_Glucose, 2),
    Insulin_Level = ROUND(Insulin_Level, 2),
    BMI = ROUND(BMI, 1),
    Waist_Circumference_cm = ROUND(Waist_Circumference_cm, 1),
    Fasting_Blood_Sugar = ROUND(Fasting_Blood_Sugar, 1),
    Blood_Pressure_Systolic = ROUND(Blood_Pressure_Systolic, 1),
    Daily_Water_Intake_L = ROUND(Daily_Water_Intake_L, 1);
```

---

## 📊 Summary of Cleaned Features

| Category | Features Included | Cleaning Action |
| :--- | :--- | :--- |
| **Demographics** | `Age`, `Height_cm`, `Weight_kg`, `Country` | Mean imputation & CTE matching by country |
| **Clinical Measures** | `Blood_Glucose`, `HbA1c`, `Total_Cholesterol`, `HDL`, `LDL`, `Triglycerides`, `Insulin_Level`, `BMI` | Age-grouped mean imputation & precision rounding |
| **Lifestyle & Habits** | `Physical_Activity_Level`, `Exercise_Hours_Per_Week`, `Daily_Walking_Minutes`, `Sleep_Hours`, `Medication_Adherence` | Frequency defaults & age-grouped mean updates |

---

## 🚀 How to Run

1. Connect to your Microsoft SQL Server database.
2. Ensure the `diabetes` table is imported into your working schema.
3. Execute the SQL cleaning script in sequential order to update missing values and apply rounding rules.
