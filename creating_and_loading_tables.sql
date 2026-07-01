
-- Before loading to the PostgreSQL, skimmed through the data with Excel, so we have prior knowledge.
CREATE TABLE dim_customers (
    customer_id INT PRIMARY KEY,
    order_city VARCHAR(100),
    order_postal VARCHAR(20),
    order_state VARCHAR(50), -- Left loose to accommodate messy strings like 'IN.' or 'KENTUCKY'
    latitude NUMERIC(8, 4),
    longitude NUMERIC(9, 4)
);


CREATE TABLE dim_products (
    stock_code VARCHAR(20) PRIMARY KEY,
    weight NUMERIC(10, 2),
    landed_cost NUMERIC(10, 2),
    shipping_cost_1000_mile NUMERIC(10, 2),
    description TEXT,
    category VARCHAR(50)
);


CREATE TABLE state_region_mapping (
    order_state VARCHAR(50), 
    state CHAR(2),           
    region VARCHAR(20)
);


CREATE TABLE fact_sales (
    transaction_date TIMESTAMP NOT NULL,            
    customer_id INT,                   -- Left nullable to allow anonymous guest customers (the blanks)
    description TEXT,
    stock_code VARCHAR(20),
    invoice_no INT,                    
    quantity INT,
    sales NUMERIC(12, 2),
    unit_price NUMERIC(10, 2)
);


COPY dim_customers FROM 'C:\Users\ibrah\Projects\e_commerce_analysis\e_commerce_dataset\dim_customers.csv' 
DELIMITER ',' CSV HEADER;

COPY dim_products FROM 'C:\Users\ibrah\Projects\e_commerce_analysis\e_commerce_dataset\dim_products.csv' 
DELIMITER ',' CSV HEADER;

COPY state_region_mapping FROM 'C:\Users\ibrah\Projects\e_commerce_analysis\e_commerce_dataset\state_region_mapping.csv' 
DELIMITER ',' CSV HEADER;

COPY fact_sales FROM 'C:\Users\ibrah\Projects\e_commerce_analysis\e_commerce_dataset\fact_sales.csv' 
DELIMITER ',' CSV HEADER;