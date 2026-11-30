-- Run after 01_schema.sql.
-- Update the folder paths below to the absolute paths where you saved the project.
-- MySQL Workbench: enable LOCAL INFILE if required, then execute this script.
SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'data/categories.csv' INTO TABLE categories
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'data/customers.csv' INTO TABLE customers
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(customer_id, customer_name, email, gender, city, state, @signup_date, customer_segment)
SET signup_date = STR_TO_DATE(@signup_date, '%Y-%m-%d');

LOAD DATA LOCAL INFILE 'data/products.csv' INTO TABLE products
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'data/orders.csv' INTO TABLE orders
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(order_id, customer_id, @order_date, order_status, shipping_fee, tax_amount, order_total)
SET order_date = STR_TO_DATE(@order_date, '%Y-%m-%d');

LOAD DATA LOCAL INFILE 'data/order_items.csv' INTO TABLE order_items
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'data/payments.csv' INTO TABLE payments
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(order_id, payment_method, payment_status, amount, @payment_date)
SET payment_date = STR_TO_DATE(@payment_date, '%Y-%m-%d');

LOAD DATA LOCAL INFILE 'data/returns.csv' INTO TABLE returns
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(return_id, order_id, @return_date, return_reason, refund_amount)
SET return_date = STR_TO_DATE(@return_date, '%Y-%m-%d');

-- Validation counts
SELECT 'categories' AS table_name, COUNT(*) AS row_count FROM categories
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'returns', COUNT(*) FROM returns;
