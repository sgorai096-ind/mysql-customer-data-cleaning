# Customer Database Setup & Data Cleaning (MySQL)

## Project Overview
This project demonstrates relational database setup, CSV data ingestion, and end-to-end SQL data cleaning in **MySQL Workbench**. Raw customer records containing formatting inconsistencies, whitespace issues, missing values, invalid email entries, and duplicate rows were imported, audited, and standardized into a clean production-ready table.

## Repository Files
* **`raw_customers.csv`:** Unedited source dataset containing 16 raw customer records with intentional data quality anomalies.
* **`customer_data_cleaning.sql`:** Complete, documented SQL script covering database initialization, staging table creation, profiling queries, data transformations, and final validation checks.

## Key SQL Cleaning & Validation Steps
1. **Database & Staging Setup:** Created the `customer_data` schema, imported `raw_customers.csv` with UTF-8 encoding, and cloned the records into a staging table (`cleaned_customers`) to preserve raw source data.
2. **Data Profiling (`SELECT`, `WHERE`, `GROUP BY`):** Audited row counts, detected duplicate `customer_id` records, and identified whitespace, missing fields, and malformed email addresses.
3. **Deduplication:** Removed exact duplicate customer entries using a self-join with a temporary auto-increment key (`row_id`).
4. **Whitespace & Null Standardization:** Applied `TRIM()` across text fields and converted empty strings (`''`) as well as malformed email strings into proper SQL `NULL` values.
5. **Categorical & Case Normalization:** Standardized inconsistent country labels (`ind`, `India` → `India`; `usa`, `U.S.A.`, `United States` → `USA`) using `CASE` statements, normalized emails with `LOWER()`, and formatted city names consistently.

## Tools & SQL Concepts Used
* **Tools:** MySQL Workbench, MySQL 8.0, CSV (UTF-8)
* **SQL Commands & Functions:** `CREATE DATABASE`, `CREATE TABLE AS SELECT`, `SELECT`, `WHERE`, `GROUP BY`, `HAVING`, `UPDATE`, `DELETE`, `INNER JOIN`, `CASE`, `TRIM()`, `LOWER()`, `UPPER()`, `CONCAT()`, `SUBSTRING()`
