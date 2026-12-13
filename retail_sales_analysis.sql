CREATE TABLE customers (
customer_id INT PRIMARY KEY,
customer_name VARCHAR(100),
city VARCHAR(50),
segment VARCHAR(30)
);

CREATE TABLE orders (
order_id INT PRIMARY KEY,
order_date DATE,
customer_id INT,
category VARCHAR(50),
product_name VARCHAR(100),
quantity INT,
unit_price DECIMAL(10, 2),
cost_price DECIMAL(10, 2),
FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

INSERT INTO customers (customer_id, customer_name, city, segment) VALUES
(101, 'Aarav Sharma', 'Bengaluru', 'Corporate'),
(102, 'Meera Nair', 'Chennai', 'Consumer'),
(103, 'Rohan Verma', 'Mumbai', 'Small Business'),
(104, 'Divya Menon', 'Bengaluru', 'Consumer'),
(105, 'Karthik Rao', 'Hyderabad', 'Corporate'),
(106, 'Sneha Iyer', 'Delhi', 'Small Business');

INSERT INTO orders (order_id, order_date, customer_id, category, product_name, quantity,
unit_price, cost_price) VALUES
(1001, '2026-01-05', 101, 'Electronics', 'Wireless Mouse', 10, 850.00, 520.00),
(1002, '2026-01-12', 102, 'Office Supplies', 'Ergonomic Desk Stand', 2, 1600.00, 950.00),
(1003, '2026-01-19', 103, 'Electronics', 'USB-C Hub', 8, 1400.00, 880.00),
(1004, '2026-02-03', 104, 'Apparel', 'Cotton Polo Shirt', 4, 750.00, 400.00),
(1005, '2026-02-14', 105, 'Electronics', 'Mechanical Keyboard', 5, 3200.00, 2100.00),
(1006, '2026-02-22', 101, 'Office Supplies', 'Notebook Pack (5x)', 15, 450.00, 240.00),
(1007, '2026-03-04', 106, 'Electronics', 'Noise-Cancelling Headset', 3, 4500.00, 2900.00),
(1008, '2026-03-11', 102, 'Apparel', 'Formal Shirt', 3, 1200.00, 650.00),
(1009, '2026-03-18', 103, 'Office Supplies', 'Desk Organizer Set', 6, 900.00, 500.00),
(1010, '2026-03-27', 105, 'Electronics', '24-Inch Monitor', 2, 11500.00, 8200.00),
(1011, '2026-04-06', 101, 'Electronics', 'Webcam HD', 6, 2200.00, 1450.00),
(1012, '2026-04-15', 104, 'Office Supplies', 'Whiteboard Marker Set', 12, 250.00, 120.00);





-- Q1: Overall Business KPIs (Total Orders, Revenue, Profit, Profit Margin %)
SELECT
COUNT(order_id) AS total_orders,
SUM(quantity * unit_price) AS total_revenue_inr,
SUM(quantity * (unit_price - cost_price)) AS total_profit_inr,
ROUND(
(SUM(quantity * (unit_price - cost_price)) * 100.0) / SUM(quantity * unit_price),
2
) AS profit_margin_pct
FROM orders;


-- Q2: Revenue and Profit by Product Category (GROUP BY + ORDER BY)
SELECT
category,
SUM(quantity) AS total_units_sold,
SUM(quantity * unit_price) AS category_revenue,
SUM(quantity * (unit_price - cost_price)) AS category_profit
FROM orders
GROUP BY category
ORDER BY category_revenue DESC;


-- Q3: City-Wise Sales Performance (INNER JOIN)
SELECT
c.city,
COUNT(o.order_id) AS order_count,
SUM(o.quantity * o.unit_price) AS total_revenue
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.city
ORDER BY total_revenue DESC;


-- Q4: Top 3 Customers by Total Spend (JOIN + LIMIT)
SELECT
c.customer_name,
c.segment,
c.city,
SUM(o.quantity * o.unit_price) AS total_spend
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_name, c.segment, c.city
ORDER BY total_spend DESC
LIMIT 3;


-- Q5: Monthly Revenue Trend (Date Grouping)
-- Note: Use SUBSTR(order_date, 1, 7) in SQLite or DATE_FORMAT(order_date, '%Y-%m') in
SELECT
SUBSTR(CAST(order_date AS CHAR), 1, 7) AS order_month,
COUNT(order_id) AS total_orders,
SUM(quantity * unit_price) AS monthly_revenue
FROM orders
GROUP BY SUBSTR(CAST(order_date AS CHAR), 1, 7)
ORDER BY order_month;


-- Q6: Segment-Wise Average Order Value (HAVING Filter)
SELECT
c.segment,
COUNT(o.order_id) AS orders_placed,
ROUND(AVG(o.quantity * o.unit_price), 2) AS avg_order_value
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.segment

HAVING SUM(o.quantity * o.unit_price) > 10000
ORDER BY avg_order_value DESC;


-- Q7: Order Size Classification (CASE WHEN)
SELECT
order_id,
product_name,
(quantity * unit_price) AS order_value,
CASE
WHEN (quantity * unit_price) >= 15000 THEN 'High Value'
WHEN (quantity * unit_price) >= 5000 THEN 'Medium Value'
ELSE 'Standard'
END AS order_tier
FROM orders
ORDER BY order_value DESC;


-- Q8: Rank Products by Revenue Within Each Category (Window Function)
SELECT
category,
product_name,
SUM(quantity * unit_price) AS product_revenue,
RANK() OVER (
PARTITION BY category
ORDER BY SUM(quantity * unit_price) DESC
) AS category_rank
FROM orders
GROUP BY category, product_name;

