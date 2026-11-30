\# 🍔 Food Delivery Management \& Analytics System



\## 1. What is this Project?



The \*\*Food Delivery Management \& Analytics System\*\* is a database management and analytics project developed using MySQL.



This project is designed to manage food delivery operations, including customers, restaurants, food items, orders, delivery partners, payments, and customer feedback.



It uses SQL queries to organize data, track delivery activities, calculate revenue, and generate useful business insights.



\## 2. Why Did I Create This Project?



Nowadays, online food delivery platforms handle thousands of orders and transactions every day.



Managing this large amount of data and understanding business performance can be challenging.



I created this project to solve these problems by developing a structured database system.



The main reasons for creating this project are:



\- To manage customer and restaurant information.

\- To track customer orders and delivery status.

\- To monitor delivery partner performance.

\- To analyze revenue and payment transactions.

\- To identify popular food items.

\- To understand customer satisfaction through feedback.

\- To identify cancelled orders and data quality issues.

\- To generate business reports for better decision-making.



\## 3. Which Technologies Did I Use?



| Technology | Purpose |

|---|---|

| MySQL 8.0.16+ | Database creation and management |

| SQL | Data manipulation, querying, and analysis |

| MySQL Workbench | Writing and executing SQL queries |

| Git | Version control |

| GitHub | Project storage and sharing |



\## 4. What Are the Project Features?



The project includes the following features:



\### A. Customer Management

\- Store customer details.

\- Retrieve customer information.

\- Analyze customer order history.



\### B. Restaurant Management

\- Maintain restaurant details.

\- Manage food items and prices.

\- Analyze restaurant performance.



\### C. Order Management

\- Track customer orders.

\- Monitor order statuses.

\- Maintain order status history.

\- Record cancellation reasons.



\### D. Delivery Partner Tracking

\- Maintain delivery partner information.

\- Track assigned orders.

\- Calculate average delivery time.

\- Analyze completed deliveries.



\### E. Payment Management

\- Track payment methods.

\- Monitor successful, pending, failed, and refunded payments.

\- Perform payment reconciliation.



\### F. Customer Feedback Analysis

\- Store customer ratings and reviews.

\- Calculate average restaurant ratings.

\- Analyze customer satisfaction.



\### G. Business Analytics

\- Calculate total operational revenue.

\- Analyze monthly revenue.

\- Calculate Average Order Value (AOV).

\- Identify top-selling food items.

\- Calculate cancellation rate.

\- Analyze restaurant and delivery partner performance.



\### H. Data Quality Checks

\- Identify orders without food items.

\- Identify orders without payment records.

\- Check invalid quantities and discounts.

\- Identify duplicate customer emails.

\- Find cancelled orders without reasons.

\- Validate delivery timestamps.



\### I. Advanced SQL Operations

\- Aggregate Functions

\- GROUP BY and HAVING

\- INNER JOIN and LEFT JOIN

\- Subqueries

\- Common Table Expressions (CTEs)

\- CASE Statements

\- ROW\_NUMBER()

\- RANK()

\- LAG() and LEAD()

\- PARTITION BY and OVER()



\## 5. How Can Someone Run This Project?



Follow these steps to execute the project:



\*\*Prerequisites:\*\*

\- MySQL Server 8.0.16 or later.

\- MySQL Workbench.

\- Git (optional, for cloning the repository).



\*\*Step 1: Clone the Repository\*\*



Open Command Prompt or terminal and execute:



```bash

git clone https://github.com/KANMANI0307/Food\_Delivery\_Management\_Analytics-.git

```



\*\*Step 2: Open the Project\*\*



Navigate to the downloaded project folder.



\*\*Step 3: Open MySQL Workbench\*\*



Connect to your MySQL Server.



\*\*Step 4: Import the SQL Script\*\*



Open the project's `.sql` file in MySQL Workbench.



\*\*Step 5: Execute the Script\*\*



Run the complete SQL script from top to bottom.



The script automatically creates the database:



```sql

CREATE DATABASE IF NOT EXISTS food\_delivery\_final;

USE food\_delivery\_final;

```



\*\*Step 6: Explore the Results\*\*



Execute the individual SQL queries to explore customer details, order information, revenue analysis, restaurant performance, delivery performance, and other business insights.



\## 6. Revenue Calculation



The project calculates revenue using the following formula:



\*\*Line Revenue = Quantity × Unit Price × (1 − Discount Percentage / 100)\*\*



Only orders with `Delivered` and `Shipped` statuses are included in operational revenue.



Payment reconciliation is performed separately.



\## 7. Project Outcome



This project demonstrates how MySQL and SQL can be used to manage relational databases, analyze food delivery operations, identify business problems, and generate meaningful insights.



It provides practical experience in database design, SQL querying, data analysis, and business reporting.



\## 8. Author



\*\*Kanmani K\*\*



B.Tech – Artificial Intelligence and Data Science



GitHub: \[KANMANI0307](https://github.com/KANMANI0307)



\---



⭐ Thank you for visiting my project repository!

