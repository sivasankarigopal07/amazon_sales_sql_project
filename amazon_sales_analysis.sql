USE sales_reportdb

-- Create Table

CREATE TABLE amazon_sales(
    order_id VARCHAR(50) primary key,
    order_date DATE,
    order_status VARCHAR(50) not null,
    fulfillment VARCHAR(50),
    sales_channel VARCHAR(50),
    ship_service_level VARCHAR(100),
    style VARCHAR(100),
    sku VARCHAR(100),
    category VARCHAR(100),
    size VARCHAR(20),
    asin VARCHAR(50),
    quantity INT,
    amount DECIMAL(10,2),
    ship_city VARCHAR(50),
    ship_state VARCHAR(50),
    ship_postalcode VARCHAR(50),
    ship_country VARCHAR(50),
    b2b VARCHAR(10)
);
 
 -- Check sample data

SELECT * FROM amazon_sales LIMIT 10 ;

-- Check nulls

SELECT * FROM amazon_sales WHERE amount IS NULL;


-- Aggregate Fuction On Amount 

SELECT 
    COUNT(*) AS total_orders,
    SUM(amount) AS total_revenue,
    AVG(amount) AS avg_sales,
    MIN(amount) AS min_sale,
    MAX(amount) AS max_sale
FROM amazon_sales;


-- Get order where order_id starts with '405'

SELECT * FROM amazon_sales
where order_id LIKE '405%';


-- Revenue by Category (GROUP BY)

SELECT category, SUM(amount) AS revenue
FROM amazon_sales
GROUP BY category
ORDER BY revenue DESC;


-- High/Medium/low Sales (CASE)

SELECT 
    order_id,
    amount,
    CASE 
        WHEN amount > 1000 THEN 'High'
        WHEN amount BETWEEN 500 AND 1000 THEN 'Medium'
        ELSE 'Low'
    END AS sales_category
FROM amazon_sales;


-- Top 5 Customers by Spending (Aggregate + ORDER)

SELECT ship_city, SUM(amount) AS total_spent
FROM amazon_sales
GROUP BY ship_city
ORDER BY total_spent DESC
LIMIT 5;


-- Orders above average amount (Subquery)

SELECT *
FROM amazon_sales
WHERE amount > (
    SELECT AVG(amount) FROM amazon_sales
);


-- which ship_city made more than 500 orders (HAVING)

SELECT ship_city, COUNT(*) AS total_orders
FROM amazon_sales
GROUP BY ship_city
HAVING COUNT(*) > 500;


-- Self JOIN (Customer order comparison)

SELECT a.sku, a.order_id, b.order_id 
FROM amazon_sales a
JOIN amazon_sales b
ON a.sku = b.sku
AND a.order_id <> b.order_id;


-- Ranking orders within category (Window Function)

SELECT 
    category,
    order_id,
    amount,
    RANK() OVER (PARTITION BY category ORDER BY amount DESC) AS rank_in_category
FROM amazon_sales;


-- Highest order per category (CTE + Window)

WITH ranked_orders AS (
    SELECT 
        category,
        order_id,
        amount,
        ROW_NUMBER() OVER (PARTITION BY category ORDER BY amount DESC) AS rn
    FROM amazon_sales
)
SELECT *
FROM ranked_orders
WHERE rn = 1;

-- Optimized query performance using indexing

CREATE INDEX idx_category ON amazon_sales(category);
