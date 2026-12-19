# Cleaning diabetes risk data in SQL Server

The script profiles a patient dataset, checks for duplicate records and fills gaps in fields such as height, weight and blood glucose. It uses common table expressions to calculate replacement values for groups of records.

[T-SQL script](diabates%20dataset%20cleaning.sql) · [Source CSV](diabetes_risk_prediction_dataset.csv)

## Before running the updates

**Review the final rounding statement.** The script assigns `ROUND(LDL, 2)` to `Triglycerides`. That expression would overwrite triglyceride measurements with LDL values. To round the original measurement, use `Triglycerides = ROUND(Triglycerides, 2)` in your working copy.

1. Import the CSV into a working table named `diabetes`. Keep an untouched copy for comparison.
2. Run the profiling queries first and record null counts by field.
3. Review each update separately. Compare the affected rows by `Patient_ID` and confirm that populated values remain intact.

Group averages are estimates. Keep track of which values were filled before using the cleaned data for further analysis.
