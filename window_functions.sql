-- =====================================================
-- PLSQL WINDOW FUNCTIONS - COFFEE SHOP ANALYSIS
-- Business: Rwanda Coffee Express
-- Author: MUCYO Kevin
-- Date: 29,September 2025
-- =====================================================

-- =====================================================
-- PART 1: DATABASE SCHEMA SETUP
-- =====================================================

-- Drop existing tables
DROP TABLE transactions CASCADE CONSTRAINTS;
DROP TABLE products CASCADE CONSTRAINTS;
DROP TABLE customers CASCADE CONSTRAINTS;

-- Create CUSTOMERS table
CREATE TABLE customers (
    customer_id NUMBER PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    region VARCHAR2(50) NOT NULL,
    join_date DATE NOT NULL,
    phone VARCHAR2(15)
);

-- Create PRODUCTS table
CREATE TABLE products (
    product_id NUMBER PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    category VARCHAR2(50) NOT NULL,
    unit_price NUMBER(10,2) NOT NULL
);

-- Create TRANSACTIONS table with foreign keys
CREATE TABLE transactions (
    transaction_id NUMBER PRIMARY KEY,
    customer_id NUMBER NOT NULL,
    product_id NUMBER NOT NULL,
    sale_date DATE NOT NULL,
    quantity NUMBER NOT NULL,
    amount NUMBER(10,2) NOT NULL,
    CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- =====================================================
-- PART 2: INSERT SAMPLE DATA
-- =====================================================

-- Insert 12 Customers
INSERT INTO customers VALUES (1001, 'Jean Bosco', 'Kigali', DATE '2024-01-10', '0788123456');
INSERT INTO customers VALUES (1002, 'Marie Claire', 'Kigali', DATE '2024-01-15', '0788234567');
INSERT INTO customers VALUES (1003, 'Patrick Uwase', 'Musanze', DATE '2024-02-01', '0788345678');
INSERT INTO customers VALUES (1004, 'Grace Mutesi', 'Rubavu', DATE '2024-02-10', '0788456789');
INSERT INTO customers VALUES (1005, 'Daniel Nkunda', 'Kigali', DATE '2024-03-05', '0788567890');
INSERT INTO customers VALUES (1006, 'Sarah Ingabire', 'Musanze', DATE '2024-03-15', '0788678901');
INSERT INTO customers VALUES (1007, 'Eric Mugisha', 'Rubavu', DATE '2024-04-01', '0788789012');
INSERT INTO customers VALUES (1008, 'Aline Uwera', 'Kigali', DATE '2024-04-20', '0788890123');
INSERT INTO customers VALUES (1009, 'Frank Habimana', 'Musanze', DATE '2024-05-05', '0788901234');
INSERT INTO customers VALUES (1010, 'Diane Mukamana', 'Rubavu', DATE '2024-05-15', '0788012345');
INSERT INTO customers VALUES (1011, 'Joseph Kayitare', 'Kigali', DATE '2024-06-01', '0788123457');
INSERT INTO customers VALUES (1012, 'Christine Umubyeyi', 'Musanze', DATE '2024-06-10', '0788234568');

-- Insert 10 Products
INSERT INTO products VALUES (2001, 'Espresso', 'Coffee', 2000);
INSERT INTO products VALUES (2002, 'Cappuccino', 'Coffee', 3000);
INSERT INTO products VALUES (2003, 'Latte', 'Coffee', 3500);
INSERT INTO products VALUES (2004, 'Americano', 'Coffee', 2500);
INSERT INTO products VALUES (2005, 'Croissant', 'Pastry', 1500);
INSERT INTO products VALUES (2006, 'Chocolate Cake', 'Pastry', 4000);
INSERT INTO products VALUES (2007, 'Sandwich', 'Food', 5000);
INSERT INTO products VALUES (2008, 'Green Tea', 'Tea', 2000);
INSERT INTO products VALUES (2009, 'Fruit Juice', 'Beverage', 3000);
INSERT INTO products VALUES (2010, 'Muffin', 'Pastry', 2500);

-- Insert 40 Transactions (January to August 2024)
-- January
INSERT INTO transactions VALUES (3001, 1001, 2001, DATE '2024-01-15', 2, 4000);
INSERT INTO transactions VALUES (3002, 1002, 2003, DATE '2024-01-16', 1, 3500);
INSERT INTO transactions VALUES (3003, 1001, 2005, DATE '2024-01-20', 3, 4500);
INSERT INTO transactions VALUES (3004, 1003, 2002, DATE '2024-01-25', 1, 3000);

-- February
INSERT INTO transactions VALUES (3005, 1004, 2007, DATE '2024-02-05', 2, 10000);
INSERT INTO transactions VALUES (3006, 1002, 2001, DATE '2024-02-10', 1, 2000);
INSERT INTO transactions VALUES (3007, 1005, 2006, DATE '2024-02-12', 1, 4000);
INSERT INTO transactions VALUES (3008, 1003, 2004, DATE '2024-02-18', 2, 5000);
INSERT INTO transactions VALUES (3009, 1006, 2009, DATE '2024-02-25', 1, 3000);

-- March
INSERT INTO transactions VALUES (3010, 1001, 2002, DATE '2024-03-05', 2, 6000);
INSERT INTO transactions VALUES (3011, 1007, 2007, DATE '2024-03-08', 1, 5000);
INSERT INTO transactions VALUES (3012, 1005, 2003, DATE '2024-03-12', 1, 3500);
INSERT INTO transactions VALUES (3013, 1008, 2010, DATE '2024-03-15', 2, 5000);
INSERT INTO transactions VALUES (3014, 1004, 2006, DATE '2024-03-20', 1, 4000);

-- April
INSERT INTO transactions VALUES (3015, 1009, 2001, DATE '2024-04-02', 3, 6000);
INSERT INTO transactions VALUES (3016, 1002, 2008, DATE '2024-04-05', 1, 2000);
INSERT INTO transactions VALUES (3017, 1010, 2007, DATE '2024-04-10', 2, 10000);
INSERT INTO transactions VALUES (3018, 1001, 2006, DATE '2024-04-15', 2, 8000);
INSERT INTO transactions VALUES (3019, 1008, 2003, DATE '2024-04-22', 1, 3500);

-- May
INSERT INTO transactions VALUES (3020, 1011, 2002, DATE '2024-05-03', 2, 6000);
INSERT INTO transactions VALUES (3021, 1005, 2007, DATE '2024-05-08', 1, 5000);
INSERT INTO transactions VALUES (3022, 1009, 2004, DATE '2024-05-12', 2, 5000);
INSERT INTO transactions VALUES (3023, 1012, 2009, DATE '2024-05-18', 1, 3000);
INSERT INTO transactions VALUES (3024, 1006, 2006, DATE '2024-05-25', 1, 4000);

-- June
INSERT INTO transactions VALUES (3025, 1001, 2007, DATE '2024-06-02', 2, 10000);
INSERT INTO transactions VALUES (3026, 1010, 2002, DATE '2024-06-06', 1, 3000);
INSERT INTO transactions VALUES (3027, 1011, 2006, DATE '2024-06-10', 2, 8000);
INSERT INTO transactions VALUES (3028, 1008, 2001, DATE '2024-06-15', 1, 2000);
INSERT INTO transactions VALUES (3029, 1007, 2003, DATE '2024-06-20', 2, 7000);

-- July
INSERT INTO transactions VALUES (3030, 1002, 2007, DATE '2024-07-05', 1, 5000);
INSERT INTO transactions VALUES (3031, 1012, 2002, DATE '2024-07-08', 2, 6000);
INSERT INTO transactions VALUES (3032, 1009, 2006, DATE '2024-07-12', 1, 4000);
INSERT INTO transactions VALUES (3033, 1003, 2009, DATE '2024-07-18', 2, 6000);
INSERT INTO transactions VALUES (3034, 1011, 2003, DATE '2024-07-25', 1, 3500);

-- August
INSERT INTO transactions VALUES (3035, 1001, 2002, DATE '2024-08-02', 2, 6000);
INSERT INTO transactions VALUES (3036, 1005, 2006, DATE '2024-08-08', 2, 8000);
INSERT INTO transactions VALUES (3037, 1010, 2007, DATE '2024-08-12', 1, 5000);
INSERT INTO transactions VALUES (3038, 1008, 2009, DATE '2024-08-18', 1, 3000);
INSERT INTO transactions VALUES (3039, 1004, 2003, DATE '2024-08-22', 2, 7000);
INSERT INTO transactions VALUES (3040, 1012, 2001, DATE '2024-08-28', 3, 6000);

COMMIT;

-- Verification Query
SELECT 'Customers' AS table_name, COUNT(*) AS total FROM customers
UNION ALL
SELECT 'Products', COUNT(*) FROM products
UNION ALL
SELECT 'Transactions', COUNT(*) FROM transactions;


-- =====================================================
-- PART 3: WINDOW FUNCTIONS IMPLEMENTATION
-- =====================================================

-- =====================================================
-- CATEGORY 1: RANKING FUNCTIONS
-- =====================================================

-- Query 1.1: ROW_NUMBER() - Assign unique row numbers to customers by spending
SELECT 
    customer_id,
    name,
    region,
    total_spent,
    ROW_NUMBER() OVER (ORDER BY total_spent DESC) AS row_num
FROM (
    SELECT 
        c.customer_id,
        c.name,
        c.region,
        SUM(t.amount) AS total_spent
    FROM customers c
    JOIN transactions t ON c.customer_id = t.customer_id
    GROUP BY c.customer_id, c.name, c.region
);

-- Query 1.2: RANK() - Rank products by sales (allows ties)
SELECT 
    p.product_id,
    p.name AS product_name,
    p.category,
    SUM(t.amount) AS total_sales,
    RANK() OVER (ORDER BY SUM(t.amount) DESC) AS sales_rank
FROM products p
JOIN transactions t ON p.product_id = t.product_id
GROUP BY p.product_id, p.name, p.category;

-- Query 1.3: DENSE_RANK() - Rank regions without gaps
SELECT 
    region,
    total_revenue,
    DENSE_RANK() OVER (ORDER BY total_revenue DESC) AS dense_rank
FROM (
    SELECT 
        c.region,
        SUM(t.amount) AS total_revenue
    FROM customers c
    JOIN transactions t ON c.customer_id = t.customer_id
    GROUP BY c.region
);

-- Query 1.4: PERCENT_RANK() - Customer percentile ranking
SELECT 
    customer_id,
    name,
    total_spent,
    RANK() OVER (ORDER BY total_spent DESC) AS rank_position,
    ROUND(PERCENT_RANK() OVER (ORDER BY total_spent DESC) * 100, 2) AS percentile
FROM (
    SELECT 
        c.customer_id,
        c.name,
        SUM(t.amount) AS total_spent
    FROM customers c
    JOIN transactions t ON c.customer_id = t.customer_id
    GROUP BY c.customer_id, c.name
);

-- Query 1.5: Top 3 products per region using PARTITION BY
SELECT * FROM (
    SELECT 
        c.region,
        p.name AS product_name,
        SUM(t.amount) AS regional_sales,
        RANK() OVER (PARTITION BY c.region ORDER BY SUM(t.amount) DESC) AS rank_in_region
    FROM transactions t
    JOIN customers c ON t.customer_id = c.customer_id
    JOIN products p ON t.product_id = p.product_id
    GROUP BY c.region, p.name
)
WHERE rank_in_region <= 3;


-- =====================================================
-- CATEGORY 2: AGGREGATE WINDOW FUNCTIONS
-- =====================================================

-- Query 2.1: SUM() OVER - Running total of sales
SELECT 
    sale_date,
    daily_sales,
    SUM(daily_sales) OVER (ORDER BY sale_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM (
    SELECT 
        sale_date,
        SUM(amount) AS daily_sales
    FROM transactions
    GROUP BY sale_date
)
ORDER BY sale_date;

-- Query 2.2: AVG() OVER - 3-month moving average
SELECT 
    sales_month,
    monthly_sales,
    ROUND(AVG(monthly_sales) OVER (ORDER BY sales_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3months
FROM (
    SELECT 
        TO_CHAR(sale_date, 'YYYY-MM') AS sales_month,
        SUM(amount) AS monthly_sales
    FROM transactions
    GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
)
ORDER BY sales_month;

-- Query 2.3: Customer contribution to regional sales
SELECT 
    c.customer_id,
    c.name,
    c.region,
    SUM(t.amount) AS customer_sales,
    SUM(SUM(t.amount)) OVER (PARTITION BY c.region) AS regional_total,
    ROUND(SUM(t.amount) / SUM(SUM(t.amount)) OVER (PARTITION BY c.region) * 100, 2) AS pct_of_regional_sales
FROM customers c
JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.name, c.region
ORDER BY c.region, customer_sales DESC;

-- Query 2.4: MAX and MIN prices within categories
SELECT 
    p.product_id,
    p.name,
    p.category,
    p.unit_price,
    MAX(p.unit_price) OVER (PARTITION BY p.category) AS max_price_in_category,
    MIN(p.unit_price) OVER (PARTITION BY p.category) AS min_price_in_category
FROM products p
ORDER BY p.category, p.unit_price DESC;


-- =====================================================
-- CATEGORY 3: NAVIGATION FUNCTIONS
-- =====================================================

-- Query 3.1: LAG() - Month-over-month sales growth
SELECT 
    sales_month,
    monthly_sales,
    LAG(monthly_sales, 1) OVER (ORDER BY sales_month) AS previous_month_sales,
    monthly_sales - LAG(monthly_sales, 1) OVER (ORDER BY sales_month) AS sales_change,
    ROUND((monthly_sales - LAG(monthly_sales, 1) OVER (ORDER BY sales_month)) / 
          NULLIF(LAG(monthly_sales, 1) OVER (ORDER BY sales_month), 0) * 100, 2) AS growth_percentage
FROM (
    SELECT 
        TO_CHAR(sale_date, 'YYYY-MM') AS sales_month,
        SUM(amount) AS monthly_sales
    FROM transactions
    GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
)
ORDER BY sales_month;

-- Query 3.2: LEAD() - Forward-looking trend analysis
SELECT 
    sales_month,
    monthly_sales,
    LEAD(monthly_sales, 1) OVER (ORDER BY sales_month) AS next_month_sales,
    CASE 
        WHEN LEAD(monthly_sales, 1) OVER (ORDER BY sales_month) > monthly_sales THEN 'Increasing'
        WHEN LEAD(monthly_sales, 1) OVER (ORDER BY sales_month) < monthly_sales THEN 'Decreasing'
        ELSE 'Stable'
    END AS trend
FROM (
    SELECT 
        TO_CHAR(sale_date, 'YYYY-MM') AS sales_month,
        SUM(amount) AS monthly_sales
    FROM transactions
    GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
)
ORDER BY sales_month;

-- Query 3.3: Customer purchase frequency analysis
SELECT 
    customer_id,
    name,
    sale_date,
    LAG(sale_date, 1) OVER (PARTITION BY customer_id ORDER BY sale_date) AS previous_purchase_date,
    sale_date - LAG(sale_date, 1) OVER (PARTITION BY customer_id ORDER BY sale_date) AS days_since_last_purchase
FROM (
    SELECT DISTINCT
        c.customer_id,
        c.name,
        t.sale_date
    FROM customers c
    JOIN transactions t ON c.customer_id = t.customer_id
)
ORDER BY customer_id, sale_date;

-- Query 3.4: FIRST_VALUE and LAST_VALUE - Compare with best/worst in category
SELECT 
    p.name AS product_name,
    p.category,
    SUM(t.amount) AS total_sales,
    FIRST_VALUE(SUM(t.amount)) OVER (PARTITION BY p.category ORDER BY SUM(t.amount) DESC 
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS category_best_sales,
    LAST_VALUE(SUM(t.amount)) OVER (PARTITION BY p.category ORDER BY SUM(t.amount) DESC 
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS category_worst_sales
FROM products p
JOIN transactions t ON p.product_id = t.product_id
GROUP BY p.name, p.category
ORDER BY p.category, total_sales DESC;


-- =====================================================
-- CATEGORY 4: DISTRIBUTION FUNCTIONS
-- =====================================================

-- Query 4.1: NTILE(4) - Customer segmentation into quartiles
SELECT 
    customer_id,
    name,
    region,
    total_spent,
    NTILE(4) OVER (ORDER BY total_spent DESC) AS customer_quartile,
    CASE NTILE(4) OVER (ORDER BY total_spent DESC)
        WHEN 1 THEN 'VIP - Top 25%'
        WHEN 2 THEN 'Premium - 26-50%'
        WHEN 3 THEN 'Standard - 51-75%'
        WHEN 4 THEN 'Basic - Bottom 25%'
    END AS customer_segment
FROM (
    SELECT 
        c.customer_id,
        c.name,
        c.region,
        SUM(t.amount) AS total_spent
    FROM customers c
    JOIN transactions t ON c.customer_id = t.customer_id
    GROUP BY c.customer_id, c.name, c.region
)
ORDER BY total_spent DESC;

-- Query 4.2: CUME_DIST() - Cumulative distribution of product sales
SELECT 
    p.name AS product_name,
    p.category,
    SUM(t.amount) AS total_sales,
    ROUND(CUME_DIST() OVER (ORDER BY SUM(t.amount)) * 100, 2) AS cumulative_dist_pct
FROM products p
JOIN transactions t ON p.product_id = t.product_id
GROUP BY p.name, p.category
ORDER BY total_sales;

-- Query 4.3: Regional performance distribution analysis
SELECT 
    region,
    total_regional_sales,
    RANK() OVER (ORDER BY total_regional_sales DESC) AS region_rank,
    ROUND(PERCENT_RANK() OVER (ORDER BY total_regional_sales DESC) * 100, 2) AS performance_percentile,
    ROUND(CUME_DIST() OVER (ORDER BY total_regional_sales DESC) * 100, 2) AS cumulative_dist
FROM (
    SELECT 
        c.region,
        SUM(t.amount) AS total_regional_sales
    FROM customers c
    JOIN transactions t ON c.customer_id = t.customer_id
    GROUP BY c.region
)
ORDER BY total_regional_sales DESC;


-- =====================================================
-- BONUS: COMPREHENSIVE BUSINESS INTELLIGENCE QUERY
-- Combines multiple window functions for complete analysis
-- =====================================================

SELECT 
    c.region,
    c.customer_id,
    c.name,
    COUNT(t.transaction_id) AS total_purchases,
    SUM(t.amount) AS total_spent,
    RANK() OVER (PARTITION BY c.region ORDER BY SUM(t.amount) DESC) AS rank_in_region,
    NTILE(4) OVER (ORDER BY SUM(t.amount) DESC) AS overall_quartile,
    ROUND(SUM(t.amount) / SUM(SUM(t.amount)) OVER (PARTITION BY c.region) * 100, 2) AS pct_of_regional_sales,
    ROUND(AVG(t.amount), 2) AS avg_transaction_value
FROM customers c
JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.region, c.customer_id, c.name
ORDER BY c.region, total_spent DESC;

