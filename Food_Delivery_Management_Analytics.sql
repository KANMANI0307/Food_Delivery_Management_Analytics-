/*
=====================================================================
       FOOD DELIVERY MANAGEMENT & ANALYTICS SYSTEM
=====================================================================

PARTS
  0  Database Setup
  1  DDL: Tables, Data Types, Constraints
  2  ALTER TABLE: Delivery Tracking & Cancellation
  3  Sample Data
  4  Basic SELECT / Filtering / Sorting
  5  Aggregate Functions / GROUP BY / HAVING
  6  JOINS
  7  String, Date, Math & NULL Functions
  8  CASE / Subqueries / CTE
  9  Window Functions
 10  Business KPIs & Analytics
 11  Customer Feedback
 12  Payment Reconciliation
 13  Data Quality Checks
 14  Final Client Report

REVENUE RULE:
Line Revenue = quantity * unit_price * (1 - discount_pct / 100)
Only Delivered and Shipped orders count as operational revenue.
Payment reconciliation is separate from revenue recognition.

Run this script from top to bottom in MySQL 8.0.16+.
This creates a separate database named food_delivery_final and preserves
any existing food_delivery database.
=====================================================================
*/

-- =====================================================================
-- PART 0 — DATABASE SETUP
-- =====================================================================
CREATE DATABASE IF NOT EXISTS food_delivery_final;
USE food_delivery_final;

-- =====================================================================
-- PART 1 — CREATE TABLES
-- =====================================================================

CREATE TABLE Customers (
    cust_id INT AUTO_INCREMENT PRIMARY KEY,
    cust_name VARCHAR(40) NOT NULL,
    email VARCHAR(50) UNIQUE,
    phone VARCHAR(15),
    city VARCHAR(100),
    gender VARCHAR(10),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Restaurants (
    restaurants_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_name VARCHAR(50) NOT NULL,
    city VARCHAR(50),
    address VARCHAR(100),
    rating DECIMAL(2,1),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_restaurant_rating CHECK (rating BETWEEN 0 AND 5)
);

CREATE TABLE Food_Items (
    food_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurants_id INT NOT NULL,
    food_name VARCHAR(50) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2) NOT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    CONSTRAINT chk_food_price CHECK (price > 0),
    FOREIGN KEY (restaurants_id) REFERENCES Restaurants(restaurants_id)
);

CREATE TABLE Delivery_Partners (
    partner_id INT AUTO_INCREMENT PRIMARY KEY,
    partner_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    vehicle_type VARCHAR(50),
    city VARCHAR(50),
    partner_status VARCHAR(30) DEFAULT 'Available'
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    cust_id INT NOT NULL,
    partner_id INT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    order_status VARCHAR(30) DEFAULT 'Pending',
    delivery_address VARCHAR(200),
    assigned_at DATETIME NULL,
    picked_up_at DATETIME NULL,
    delivered_at DATETIME NULL,
    cancellation_reason VARCHAR(255) NULL,
    FOREIGN KEY (cust_id) REFERENCES Customers(cust_id),
    FOREIGN KEY (partner_id) REFERENCES Delivery_Partners(partner_id),
    CONSTRAINT chk_order_status CHECK
      (order_status IN ('Pending','Preparing','Shipped','Delivered','Cancelled'))
);

CREATE TABLE Order_Items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    food_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    discount_pct DECIMAL(5,2) DEFAULT 0,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (food_id) REFERENCES Food_Items(food_id),
    CONSTRAINT chk_quantity CHECK (quantity > 0),
    CONSTRAINT chk_discount CHECK (discount_pct BETWEEN 0 AND 100),
    CONSTRAINT chk_unit_price CHECK (unit_price > 0)
);

CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_method VARCHAR(30),
    payment_amount DECIMAL(10,2) NOT NULL,
    payment_status VARCHAR(30) DEFAULT 'Pending',
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    CONSTRAINT chk_payment_amount CHECK (payment_amount >= 0),
    CONSTRAINT chk_payment_status CHECK
      (payment_status IN ('Success','Pending','Failed','Refunded'))
);

CREATE TABLE Customer_Feedback (
    feedback_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    cust_id INT NOT NULL,
    restaurants_id INT NOT NULL,
    rating INT NOT NULL,
    review VARCHAR(255),
    feedback_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (cust_id) REFERENCES Customers(cust_id),
    FOREIGN KEY (restaurants_id) REFERENCES Restaurants(restaurants_id),
    CONSTRAINT chk_feedback_rating CHECK (rating BETWEEN 1 AND 5)
);

-- Optional audit table: records order status changes
CREATE TABLE Order_Status_History (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    old_status VARCHAR(30),
    new_status VARCHAR(30) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    notes VARCHAR(255),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

SHOW TABLES;
DESCRIBE Orders;
DESCRIBE Customer_Feedback;

-- =====================================================================
-- PART 2 — SAMPLE DATA
-- =====================================================================

INSERT INTO Customers (cust_name,email,phone,city,gender) VALUES
('Arun','arun@gmail.com','9876543210','Erode','Male'),
('Priya','priya@gmail.com','9876543211','Coimbatore','Female'),
('Kumar','kumar@gmail.com','9876543212','Salem','Male'),
('Divya','divya@gmail.com','9876543213','Chennai','Female'),
('Ravi','ravi@gmail.com','9876543214','Erode','Male'),
('Meena','meena@gmail.com','9876543215','Tiruppur','Female'),
('Karthik','karthik@gmail.com','9876543216','Erode','Male'),
('Sneha','sneha@gmail.com','9876543217','Chennai','Female'),
('Vijay','vijay@gmail.com','9876543218','Salem','Male'),
('Nithya','nithya@gmail.com','9876543219','Coimbatore','Female');

INSERT INTO Restaurants (restaurant_name,city,address,rating) VALUES
('A2B','Coimbatore','RS Puram',4.5),
('Annapoorna','Coimbatore','Gandhipuram',4.6),
('Junior Kuppanna','Erode','Perundurai Road',4.3),
('KFC','Chennai','T Nagar',4.2),
('Dominos','Salem','Five Roads',4.1),
('Sangeetha','Chennai','Anna Nagar',4.4),
('Buhari','Chennai','Mount Road',4.3),
('Dindigul Thalappakatti','Erode','Brough Road',4.5),
('Saravana Bhavan','Salem','Fairlands',4.4),
('Pizza Hut','Tiruppur','Avinashi Road',4.0);

INSERT INTO Food_Items (restaurants_id,food_name,category,price,is_available) VALUES
(1,'Masala Dosa','Veg',100,TRUE),
(1,'Idli','Veg',50,TRUE),
(2,'Veg Meals','Veg',150,TRUE),
(2,'Ghee Roast','Veg',120,TRUE),
(3,'Chicken Biryani','Non-Veg',220,TRUE),
(4,'Zinger Burger','Non-Veg',180,TRUE),
(5,'Margherita Pizza','Veg',250,TRUE),
(6,'Paneer Butter Masala','Veg',200,TRUE),
(7,'Chicken Fried Rice','Non-Veg',190,TRUE),
(8,'Gulab Jamun','Dessert',80,TRUE);

INSERT INTO Delivery_Partners
(partner_name,phone,vehicle_type,city,partner_status) VALUES
('Suresh','9000000001','Bike','Erode','Available'),
('Mani','9000000002','Scooter','Coimbatore','Busy'),
('Ajith','9000000003','Bike','Chennai','Available'),
('Prakash','9000000004','Bike','Salem','Available'),
('Bala','9000000005','Scooter','Erode','Busy'),
('Ramesh','9000000006','Bike','Tiruppur','Available'),
('Dinesh','9000000007','Bike','Chennai','Busy'),
('Surya','9000000008','Scooter','Coimbatore','Available'),
('Gokul','9000000009','Bike','Salem','Available'),
('Vasanth','9000000010','Bike','Erode','Busy');

-- Explicit dates are used so monthly analysis returns useful results.
INSERT INTO Orders
(cust_id,partner_id,order_date,order_status,delivery_address,
 assigned_at,picked_up_at,delivered_at,cancellation_reason) VALUES
(1,1,'2026-10-05 09:00:00','Delivered','Erode','2026-10-05 09:10:00','2026-10-05 09:30:00','2026-10-05 10:00:00',NULL),
(2,2,'2026-10-12 10:00:00','Delivered','Coimbatore','2026-10-12 10:10:00','2026-10-12 10:25:00','2026-10-12 10:55:00',NULL),
(3,4,'2026-10-18 11:00:00','Pending','Salem',NULL,NULL,NULL,NULL),
(4,3,'2026-10-25 12:00:00','Shipped','Chennai','2026-10-25 12:10:00','2026-10-25 12:30:00',NULL,NULL),
(5,5,'2026-11-02 13:00:00','Cancelled','Erode',NULL,NULL,NULL,'Customer changed plans'),
(6,6,'2026-11-08 14:00:00','Delivered','Tiruppur','2026-11-08 14:10:00','2026-11-08 14:35:00','2026-11-08 15:15:00',NULL),
(7,10,'2026-11-15 15:00:00','Preparing','Erode',NULL,NULL,NULL,NULL),
(8,7,'2026-11-18 16:00:00','Delivered','Chennai','2026-11-18 16:10:00','2026-11-18 16:30:00','2026-11-18 17:05:00',NULL),
(9,9,'2026-11-20 17:00:00','Shipped','Salem','2026-11-20 17:10:00','2026-11-20 17:35:00',NULL,NULL),
(10,8,'2026-11-22 18:00:00','Pending','Coimbatore',NULL,NULL,NULL,NULL);

INSERT INTO Order_Items (order_id,food_id,quantity,unit_price,discount_pct) VALUES
(1,1,2,100,10),(1,2,3,50,0),
(2,3,1,150,5),(2,4,2,120,0),
(3,5,1,220,10),
(4,6,2,180,5),
(5,7,1,250,0),
(6,8,2,200,10),
(7,9,1,190,0),
(8,10,3,80,5),
(9,5,2,220,0),
(10,1,1,100,0);

INSERT INTO Payments (order_id,payment_method,payment_amount,payment_status,payment_date) VALUES
(1,'UPI',360,'Success','2026-10-05 09:05:00'),
(2,'Card',390,'Success','2026-10-12 09:55:00'),
(3,'Cash',220,'Pending','2026-10-18 11:05:00'),
(4,'UPI',360,'Success','2026-10-25 12:05:00'),
(5,'Card',250,'Failed','2026-11-02 12:55:00'),
(6,'Cash',360,'Pending','2026-11-08 14:05:00'),
(7,'UPI',190,'Success','2026-11-15 14:55:00'),
(8,'Card',240,'Success','2026-11-18 15:55:00'),
(9,'UPI',450,'Success','2026-11-20 16:55:00'),
(10,'Cash',100,'Pending','2026-11-22 18:05:00');

INSERT INTO Customer_Feedback (order_id,cust_id,restaurants_id,rating,review) VALUES
(1,1,1,5,'Good food and fast delivery'),
(2,2,2,4,'Good taste'),
(4,4,4,3,'Average service'),
(6,6,6,5,'Excellent experience'),
(8,8,8,2,'Needs improvement');

INSERT INTO Order_Status_History (order_id,old_status,new_status,notes) VALUES
(1,NULL,'Pending','Order placed'),
(1,'Pending','Delivered','Order completed'),
(2,NULL,'Pending','Order placed'),
(2,'Pending','Delivered','Order completed'),
(5,NULL,'Pending','Order placed'),
(5,'Pending','Cancelled','Customer cancelled');

-- =====================================================================
-- PART 3 — BASIC SELECT, FILTERING & SORTING
-- =====================================================================
SELECT * FROM Customers;
SELECT cust_name,city FROM Customers;
SELECT DISTINCT city FROM Customers;
SELECT * FROM Orders WHERE order_status = 'Delivered';
SELECT * FROM Orders WHERE order_status IN ('Pending','Preparing');
SELECT * FROM Restaurants WHERE rating BETWEEN 4.0 AND 5.0;
SELECT * FROM Customers WHERE email IS NULL;
SELECT * FROM Customers WHERE cust_name LIKE 'A%';
SELECT * FROM Orders ORDER BY order_date DESC LIMIT 5;

-- =====================================================================
-- PART 4 — AGGREGATE FUNCTIONS / GROUP BY / HAVING
-- =====================================================================
SELECT COUNT(*) AS total_customers FROM Customers;
SELECT COUNT(*) AS total_restaurants FROM Restaurants;
SELECT COUNT(*) AS total_orders FROM Orders;

SELECT order_status,COUNT(*) AS total_orders
FROM Orders
GROUP BY order_status
ORDER BY total_orders DESC;

SELECT payment_status,COUNT(*) AS payment_count,SUM(payment_amount) AS amount_total
FROM Payments
GROUP BY payment_status;

SELECT cust_id,COUNT(*) AS order_count
FROM Orders
GROUP BY cust_id
HAVING COUNT(*) > 1;

-- =====================================================================
-- PART 5 — JOINS
-- =====================================================================

-- Customer and order details
SELECT o.order_id,c.cust_name,o.order_status,o.order_date
FROM Orders o
JOIN Customers c ON o.cust_id = c.cust_id;

-- Restaurants and food items
SELECT r.restaurant_name,f.food_name,f.price
FROM Restaurants r
JOIN Food_Items f ON r.restaurants_id = f.restaurants_id;

-- LEFT JOIN: include partners who have no assigned orders
SELECT dp.partner_name,COUNT(o.order_id) AS assigned_orders
FROM Delivery_Partners dp
LEFT JOIN Orders o ON dp.partner_id = o.partner_id
GROUP BY dp.partner_id,dp.partner_name;

-- Orders without food item records
SELECT o.order_id
FROM Orders o
LEFT JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE oi.order_item_id IS NULL;

-- Payment details with customer
SELECT o.order_id,c.cust_name,p.payment_amount,p.payment_status
FROM Orders o
JOIN Customers c ON o.cust_id = c.cust_id
LEFT JOIN Payments p ON o.order_id = p.order_id;

-- =====================================================================
-- PART 6 — STRING / DATE / MATH / NULL FUNCTIONS
-- =====================================================================
SELECT cust_name,UPPER(cust_name) AS upper_name,
       LOWER(email) AS lower_email,
       LENGTH(cust_name) AS name_length
FROM Customers;

SELECT order_id,DATE(order_date) AS order_day,
       DAYNAME(order_date) AS weekday_name,
       MONTHNAME(order_date) AS month_name,
       YEAR(order_date) AS order_year,
       QUARTER(order_date) AS order_quarter
FROM Orders;

SELECT order_id,TIMESTAMPDIFF(MINUTE,assigned_at,delivered_at) AS delivery_minutes
FROM Orders
WHERE delivered_at IS NOT NULL;

SELECT cust_name,COALESCE(email,'Email not provided') AS email_display
FROM Customers;

SELECT order_id,ROUND(payment_amount,2) AS rounded_payment,
       ABS(payment_amount - 300) AS difference_from_300
FROM Payments;

-- =====================================================================
-- PART 7 — CASE / SUBQUERIES / CTE
-- =====================================================================

-- CASE: label order status
SELECT order_id,order_status,
       CASE
         WHEN order_status = 'Delivered' THEN 'Completed'
         WHEN order_status = 'Cancelled' THEN 'Cancelled'
         WHEN order_status IN ('Pending','Preparing') THEN 'In Progress'
         ELSE 'On the Way'
       END AS order_group
FROM Orders;

-- Subquery: restaurants with rating above average
SELECT restaurant_name,rating
FROM Restaurants
WHERE rating > (SELECT AVG(rating) FROM Restaurants);

-- CTE: order item total
WITH Order_Totals AS (
    SELECT order_id,
           SUM(quantity * unit_price * (1 - discount_pct / 100)) AS food_total
    FROM Order_Items
    GROUP BY order_id
)
SELECT * FROM Order_Totals ORDER BY food_total DESC;

-- =====================================================================
-- PART 8 — WINDOW FUNCTIONS
-- =====================================================================

SELECT order_id,cust_id,order_date,
       ROW_NUMBER() OVER (PARTITION BY cust_id ORDER BY order_date) AS customer_order_number,
       RANK() OVER (ORDER BY order_date) AS order_rank
FROM Orders;

SELECT order_id,order_date,
       LAG(order_date) OVER (ORDER BY order_date) AS previous_order_date,
       LEAD(order_date) OVER (ORDER BY order_date) AS next_order_date
FROM Orders;

-- =====================================================================
-- PART 9 — BUSINESS KPIs & ANALYTICS
-- =====================================================================

-- 9.1 Total operational revenue
SELECT ROUND(SUM(oi.quantity * oi.unit_price *
       (1 - oi.discount_pct / 100)),2) AS total_revenue
FROM Orders o
JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE o.order_status IN ('Delivered','Shipped');

-- 9.2 Monthly revenue
SELECT DATE_FORMAT(o.order_date,'%Y-%m') AS revenue_month,
       ROUND(SUM(oi.quantity * oi.unit_price *
       (1 - oi.discount_pct / 100)),2) AS monthly_revenue
FROM Orders o
JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE o.order_status IN ('Delivered','Shipped')
GROUP BY DATE_FORMAT(o.order_date,'%Y-%m')
ORDER BY revenue_month;

-- 9.3 Restaurant performance
SELECT r.restaurants_id,r.restaurant_name,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(COALESCE(SUM(oi.quantity * oi.unit_price *
       (1 - oi.discount_pct / 100)),0),2) AS total_revenue,
       r.rating
FROM Restaurants r
LEFT JOIN Food_Items f ON r.restaurants_id = f.restaurants_id
LEFT JOIN Order_Items oi ON f.food_id = oi.food_id
LEFT JOIN Orders o ON oi.order_id = o.order_id
    AND o.order_status IN ('Delivered','Shipped')
GROUP BY r.restaurants_id,r.restaurant_name,r.rating
ORDER BY total_revenue DESC;

-- 9.4 Top-selling food items
SELECT f.food_name,SUM(oi.quantity) AS quantity_sold
FROM Food_Items f
JOIN Order_Items oi ON f.food_id = oi.food_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.order_status IN ('Delivered','Shipped')
GROUP BY f.food_id,f.food_name
ORDER BY quantity_sold DESC
LIMIT 5;

-- 9.5 Historical customer revenue (not predictive CLV)
SELECT c.cust_id,c.cust_name,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(SUM(oi.quantity * oi.unit_price *
       (1 - oi.discount_pct / 100)),2) AS historical_revenue
FROM Customers c
JOIN Orders o ON c.cust_id = o.cust_id
JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE o.order_status IN ('Delivered','Shipped')
GROUP BY c.cust_id,c.cust_name
ORDER BY historical_revenue DESC;

-- 9.6 Cancellation rate
SELECT COUNT(*) AS total_orders,
       SUM(order_status = 'Cancelled') AS cancelled_orders,
       ROUND(100.0 * SUM(order_status = 'Cancelled') / COUNT(*),2) AS cancellation_rate_pct
FROM Orders;

-- 9.7 Delivery partner performance
SELECT dp.partner_id,dp.partner_name,
       COUNT(o.order_id) AS assigned_orders,
       SUM(o.order_status = 'Delivered') AS completed_deliveries,
       ROUND(AVG(CASE WHEN o.delivered_at IS NOT NULL
           THEN TIMESTAMPDIFF(MINUTE,o.assigned_at,o.delivered_at)
           END),2) AS avg_delivery_minutes
FROM Delivery_Partners dp
LEFT JOIN Orders o ON dp.partner_id = o.partner_id
GROUP BY dp.partner_id,dp.partner_name
ORDER BY completed_deliveries DESC;

-- 9.8 Average order value
SELECT ROUND(SUM(oi.quantity * oi.unit_price *
       (1 - oi.discount_pct / 100)) / COUNT(DISTINCT o.order_id),2) AS average_order_value
FROM Orders o
JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE o.order_status IN ('Delivered','Shipped');

-- =====================================================================
-- PART 10 — CUSTOMER FEEDBACK ANALYSIS
-- =====================================================================

SELECT r.restaurant_name,COUNT(cf.feedback_id) AS total_reviews,
       ROUND(AVG(cf.rating),2) AS average_rating
FROM Restaurants r
LEFT JOIN Customer_Feedback cf ON r.restaurants_id = cf.restaurants_id
GROUP BY r.restaurants_id,r.restaurant_name
ORDER BY average_rating DESC;

SELECT rating,COUNT(*) AS review_count
FROM Customer_Feedback
GROUP BY rating
ORDER BY rating DESC;

-- =====================================================================
-- PART 11 — PAYMENT RECONCILIATION
-- Compare successful payments against calculated food totals.
-- Differences may be caused by taxes, delivery fees, refunds, etc.
-- =====================================================================

WITH Order_Total AS (
    SELECT order_id,
           ROUND(SUM(quantity * unit_price *
           (1 - discount_pct / 100)),2) AS food_total
    FROM Order_Items
    GROUP BY order_id
),
Successful_Payment AS (
    SELECT order_id,SUM(payment_amount) AS paid_total
    FROM Payments
    WHERE payment_status = 'Success'
    GROUP BY order_id
)
SELECT o.order_id,ot.food_total,
       COALESCE(sp.paid_total,0) AS successful_paid_total,
       ROUND(ot.food_total - COALESCE(sp.paid_total,0),2) AS difference
FROM Orders o
JOIN Order_Total ot ON o.order_id = ot.order_id
LEFT JOIN Successful_Payment sp ON o.order_id = sp.order_id
ORDER BY o.order_id;

-- =====================================================================
-- PART 12 — DATA QUALITY CHECKS
-- =====================================================================

-- Orders without order items
SELECT o.order_id
FROM Orders o
LEFT JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE oi.order_item_id IS NULL;

-- Orders without payment record
SELECT o.order_id
FROM Orders o
LEFT JOIN Payments p ON o.order_id = p.order_id
WHERE p.payment_id IS NULL;

-- Invalid quantity / discount / item price
SELECT * FROM Order_Items
WHERE quantity <= 0 OR discount_pct NOT BETWEEN 0 AND 100 OR unit_price <= 0;

-- Duplicate customer emails (email is UNIQUE, query shown for audit practice)
SELECT email,COUNT(*) AS duplicate_count
FROM Customers
WHERE email IS NOT NULL
GROUP BY email
HAVING COUNT(*) > 1;

-- Cancelled orders without a reason
SELECT order_id,order_status,cancellation_reason
FROM Orders
WHERE order_status = 'Cancelled'
  AND (cancellation_reason IS NULL OR TRIM(cancellation_reason) = '');

-- Delivery timestamps with invalid sequence
SELECT order_id,assigned_at,picked_up_at,delivered_at
FROM Orders
WHERE (picked_up_at IS NOT NULL AND assigned_at IS NULL)
   OR (delivered_at IS NOT NULL AND picked_up_at IS NULL)
   OR (picked_up_at < assigned_at)
   OR (delivered_at < picked_up_at);

-- =====================================================================
-- PART 13 — FINAL CLIENT SUMMARY
-- =====================================================================

-- Overall order KPIs
SELECT COUNT(*) AS total_orders,
       SUM(order_status = 'Delivered') AS delivered_orders,
       SUM(order_status = 'Cancelled') AS cancelled_orders,
       SUM(order_status IN ('Pending','Preparing')) AS open_orders
FROM Orders;

-- Payment status summary
SELECT payment_status,COUNT(*) AS transaction_count,
       SUM(payment_amount) AS transaction_amount
FROM Payments
GROUP BY payment_status;

-- Category-wise revenue
SELECT f.category,
       ROUND(SUM(oi.quantity * oi.unit_price *
       (1 - oi.discount_pct / 100)),2) AS category_revenue
FROM Food_Items f
JOIN Order_Items oi ON f.food_id = oi.food_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.order_status IN ('Delivered','Shipped')
GROUP BY f.category
ORDER BY category_revenue DESC;

-- Final completion message
SELECT 'Food Delivery Management & Analytics System - Report Ready' AS project_status;
