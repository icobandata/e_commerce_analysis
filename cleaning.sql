-- As we have detected on Excel; we have about 4K customer_id values as null. 
-- As per the information coming from the stakeholders, they are the "guest customers" that ordered without signing up.
-- We'll not include them to our cohort and churn analysis since this analysis is for customer loyalty.
SELECT COUNT(*)
FROM fact_sales
WHERE customer_id IS NULL;


-- First thing that is clearly observed is the order_state column in customer_table. 
-- Luckily, we have state_mapping table ready for us so we can correctly replace the values. 
-- But first we need to fix state_mapping table as well.
-- Below query shows the problematic values. 
SELECT * 
FROM state_region_mapping
WHERE state IN ( 'AE', 'TN', 'AR')
-- AE is not a state in US and we'll replace it with AR.
-- TN is considered mostly central. So, we'll set its region as Central to avoid duplication. 


BEGIN;

UPDATE state_region_mapping
SET state = 'AR', region = 'Central'
WHERE state = 'AE';

UPDATE state_region_mapping
SET region = 'Central'
WHERE state = 'TN';

COMMIT;


-- Now, we'll update the customers table with correct values. 
-- Using transaction as a safety net. 
-- We've cross-checked the values with SELECT statement before getting into UPDATE statement.

BEGIN;

UPDATE dim_customers c
SET  order_state = m.state
FROM state_region_mapping m 
WHERE LOWER(TRIM(c.order_state)) = LOWER(TRIM(m.order_state));

COMMIT;


-- Not every value is fixed as we can see in this query. 
-- We'll update them manually since they are few. 
SELECT DISTINCT order_state
FROM dim_customers;


BEGIN; 

UPDATE dim_customers
SET order_state = (
CASE WHEN order_state = 'IL.' THEN 'IL'
    WHEN order_state = 'Mississippi' THEN 'MS'
    WHEN  order_state = 'Az.' THEN 'AZ'
    WHEN order_state = 'VERMONT' THEN 'VT'
    ELSE TRIM(order_state) END );

COMMIT;

-- All fixed.
SELECT DISTINCT order_state
FROM dim_customers
ORDER BY 1

-- Another problematic string column is the order_city but it is an easier fix.
-- It needs capitalization fixes.
SELECT DISTINCT order_city
FROM dim_customers
ORDER BY 1

BEGIN;

UPDATE dim_customers
SET order_city = INITCAP(TRIM(order_city));

COMMIT;

-- All fixed.
SELECT DISTINCT order_city
FROM dim_customers;

-- There are still null values in latitude and longitude but we'll leave them as it is since they are not critical for our analysis. 


-- We'll drop the state_region_mapping as it finished its service and no longer needed. 
-- We'll conduct state-wise analysis with order_state column in dim_customer.
-- We'll not need to do regional analysis anymore.

DROP TABLE state_region_mapping;


-- We have some values that is causing duplication in the fact table. And we have a value that has an unnecessary special character in the product table. 


UPDATE dim_products
SET description = 'Sheba Perfect Portions Pat Wet Cat Food'
WHERE stock_code = '22197';

UPDATE fact_sales
SET description = 'Indoor Pet Camera'
WHERE description = 'Indoor Pet Camera (Wi-Fi)';

-- All fixed. 

-- We're checking if there are any NULL values in any column in the fact table, other than customer_id. 
-- There are some null values on invoice no, but we'll leave them as it is since it does not affect our analysis.
SELECT *
FROM fact_sales
WHERE transaction_date IS NULL 
OR description IS NULL
OR stock_code IS NULL
OR invoice_no IS NULL
OR quantity IS NULL
OR sales IS NULL
OR unit_price IS NULL;

-- We'll now sanity-check on sales, price and quantity column to see if they match.
-- It does match, there is no problem in these columns as well.
SELECT *
FROM (
SELECT 
sales,
quantity,
unit_price,
(quantity * unit_price) AS calc_sales
FROM fact_sales
) AS sub
WHERE sales != calc_sales;


-- Basic sanity-check on numeric columns.
-- We have some minus values in quantity and sales columns.
SELECT 
MIN(transaction_date) AS min_date,
MAX(transaction_date) AS max_date,
MIN(sales) AS min_sales,
MAX(sales) AS max_sales,
AVG(sales) AS avg_sales,
MIN(quantity) AS min_qtty,
MAX(quantity) AS max_qtty,
AVG(quantity) AS avg_qtty,
MIN(unit_price) AS min_price,
MAX(unit_price) AS max_price,
AVG(unit_price) AS avg_price
FROM fact_sales;

-- Checing with below query, it seems like minus values in sales and quantity correlates with each other.
-- Getting the absolute values of each column will fix it.

UPDATE fact_sales
SET sales = ABS(sales), quantity = ABS(quantity);

-- It is all fixed now except for "zero quantity" values.
-- Checking it again with below query, we've detected that "zero quantity" values are correlating with "null invoice no" almost perfectly. 
-- We have about 500 rows where both occurs. 
-- We're not going to delete them.
-- But we'll note that they will be kept out of our analysis to prevent misleading results. 

SELECT * 
FROM fact_sales
WHERE quantity = 0 AND invoice_no IS NULL;

-- Now that we've completed initial cleaning of the data, 
-- we'll pass the data to Python for EDA and feature engineering for our prediction model. 
-- We could connect this database to Python via SQLAlchemy etc, 
-- but since we have relatively small data in terms of size, we'll export them as CSV
-- and load and work on them with Python on Google Colab. 


