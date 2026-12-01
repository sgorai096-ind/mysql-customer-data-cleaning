-- ============================================================
-- Project: Customer Database Setup & Data Cleaning (MySQL)
-- Author: Subhajit Gorai
-- Description: Importing raw customer records, inspecting data
--              quality issues, standardizing text/country fields,
--              handling NULLs, and removing duplicate entries.
-- ============================================================

-- 1. Select Database & Create Staging Copy (Preserve Raw Data)
USE customer_data;

DROP TABLE IF EXISTS cleaned_customers;
CREATE TABLE cleaned_customers AS
SELECT * FROM raw_customers;

-- 2. Initial Data Inspection & Profiling
SELECT COUNT(*) AS raw_row_count FROM cleaned_customers;
SELECT * FROM cleaned_customers;

-- Check for duplicate customer_id records
SELECT customer_id, full_name, COUNT(*) AS duplicate_count
FROM cleaned_customers
GROUP BY customer_id, full_name
HAVING COUNT(*) > 1;

-- Check for leading/trailing whitespace & inconsistent country labels
SELECT DISTINCT country FROM cleaned_customers;
SELECT customer_id, full_name, email
FROM cleaned_customers
WHERE full_name != TRIM(full_name)
   OR email = ''
   OR email NOT LIKE '%_@_%._%';

-- 3. Disable Safe Updates for Data Cleaning Operations
SET SQL_SAFE_UPDATES = 0;

-- 4. Remove Exact Duplicate Records Using Temporary Row Identifier
ALTER TABLE cleaned_customers ADD COLUMN row_id INT AUTO_INCREMENT PRIMARY KEY FIRST;

DELETE c1 FROM cleaned_customers c1
INNER JOIN cleaned_customers c2
WHERE c1.row_id > c2.row_id
  AND c1.customer_id = c2.customer_id
  AND c1.full_name = c2.full_name;

ALTER TABLE cleaned_customers DROP COLUMN row_id;

-- 5. Trim Leading & Trailing Whitespace Across Text Columns
UPDATE cleaned_customers
SET full_name = TRIM(full_name),
    email     = TRIM(email),
    city      = TRIM(city),
    country   = TRIM(country);

-- 6. Convert Blank Strings to Proper NULL Values & Validate Emails
UPDATE cleaned_customers
SET email = NULL
WHERE email = '' OR email NOT LIKE '%_@_%._%';

UPDATE cleaned_customers
SET city = NULL
WHERE city = '';

-- 7. Standardize Country Names & Email Lowercase Formatting
UPDATE cleaned_customers
SET email = LOWER(email);

UPDATE cleaned_customers
SET country = CASE
    WHEN LOWER(country) IN ('india', 'ind') THEN 'India'
    WHEN LOWER(country) IN ('usa', 'u.s.a.', 'united states') THEN 'USA'
    ELSE country
END;

-- 8. Standardize City Casing
UPDATE cleaned_customers
SET city = CASE
    WHEN LOWER(city) = 'new delhi' THEN 'New Delhi'
    WHEN city IS NOT NULL THEN CONCAT(UPPER(LEFT(city, 1)), LOWER(SUBSTRING(city, 2)))
    ELSE NULL
END;

-- Re-enable Safe Updates
SET SQL_SAFE_UPDATES = 1;

-- 9. Final Verification & Summary Queries
SELECT COUNT(*) AS clean_row_count FROM cleaned_customers;
SELECT * FROM cleaned_customers ORDER BY customer_id;

SELECT country, COUNT(*) AS total_customers
FROM cleaned_customers
GROUP BY country
ORDER BY total_customers DESC;