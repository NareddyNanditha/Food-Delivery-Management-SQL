-- creating database
create database food_delivery_db;
use food_delivery_db;

-- creating tables
-- 1) customers Table
create table customers(
customer_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(40),
    phone VARCHAR(20),
    gender VARCHAR(20),
    date_of_birth DATE,
    registration_date DATE,
    city VARCHAR(50),
    state VARCHAR(50),
    pincode VARCHAR(10),
    customer_status VARCHAR(20),
    preferred_payment_method VARCHAR(50)
);


-- 2)Restaurants table

create table restaurants(
restaurant_id VARCHAR(20) PRIMARY KEY,
    restaurant_name VARCHAR(100),
    cuisine_type VARCHAR(50),
    city VARCHAR(50),
    state VARCHAR(50),
    rating DECIMAL(2,1),
    price_range VARCHAR(30),
    opening_time TIME,
    closing_time TIME,
    restaurant_status VARCHAR(20)
);


-- 3)Menu Items Tables

CREATE TABLE menu_items (
    menu_item_id VARCHAR(20) PRIMARY KEY,
    restaurant_id VARCHAR(20),
    item_name VARCHAR(100),
    cuisine_type VARCHAR(50),
    item_category VARCHAR(50),
    price DECIMAL(10,2),
    preparation_time INT,
    vegetarian VARCHAR(10),
    availability VARCHAR(20),
    item_status VARCHAR(20),

    FOREIGN KEY (restaurant_id)
    REFERENCES restaurants(restaurant_id)
);

-- 4)orders table

CREATE TABLE orders (
    order_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20),
    restaurant_id VARCHAR(20),
    order_date DATE,
    order_time TIME,
    delivery_address VARCHAR(255),
    payment_method VARCHAR(50),
    payment_status VARCHAR(30),
    order_status VARCHAR(30),
    delivery_status VARCHAR(30),
    delivery_partner_name VARCHAR(100),
    discount_amount DECIMAL(10,2),
    total_amount DECIMAL(10,2),

    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id),

    FOREIGN KEY (restaurant_id)
    REFERENCES restaurants(restaurant_id)
);

-- 5)orders Items Table

CREATE TABLE order_items (
    order_item_id VARCHAR(20) PRIMARY KEY,
    order_id VARCHAR(20),
    menu_item_id VARCHAR(20),
    quantity INT,
    unit_price DECIMAL(10,2),
    subtotal DECIMAL(10,2),
    item_status VARCHAR(30),

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),

    FOREIGN KEY (menu_item_id)
    REFERENCES menu_items(menu_item_id)
);

show tables;

desc customers;
desc restaurants;
desc orders;
desc order_items;
desc menu_items;


-- Step 1: Verify the number of records
select count(*) as total_customers from customers;

select count(*) as total_restaurants from restaurants;

select count(*) as total_menu_items from menu_items;

select count(*) as total_orders from orders;

select count(*) as total_oter_items from order_items;

SELECT * FROM customers LIMIT 5;
SELECT * FROM restaurants LIMIT 5;
SELECT * FROM menu_items LIMIT 5;
SELECT * FROM orders LIMIT 5;
SELECT * FROM order_items LIMIT 5;


SELECT customer_id, COUNT(*)
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

select * from customers
where customer_id is null
or first_name is null
or email is null;

select * from restaurants
where restaurant_id is null or
restaurant_name is null;

select * from menu_items
where menu_item_id is null
or item_name is null;

select * from orders
where order_id is null or
customer_id is null
or restaurant_id is null;

select * from order_items
where order_item_id is null
or order_id is null
or menu_item_id is null;

select email,count(*) from customers
where email is not null
group by email
having count(*)>1;
desc customers;

-- Sprint 3: Basic Analysis / Data Exploration

--  1)What is the total number of customers?
select count(*) as total_customers from customers;

-- 2)What is the total number of restaurants?
select count(*) as total_restaurants from restaurants;

-- 3) What are the different cuisine types available?
select distinct(cuisine_type) as restaurants_cuisine_type from menu_items;

-- 4)How many customers are currently active?
select count(*) as active_customers  from customers
where customer_status='Active';


-- 5)What are the different payment methods available?
select distinct(payment_method) from orders;

-- 6) What is the total amount of delivered orders?
select sum(total_amount) as Delivered_order_amount from orders
where order_status='Delivered';


-- 7)What are the different menu item categories available?
select distinct(item_category) as Available_item_category from menu_items;

-- 8)  What is the total number of orders?
select count(*) as total_orders from orders;

-- 9)  What are the different order statuses available?
select distinct(order_status) from orders;

-- 10) What is the total discount amount?
select sum(discount_amount) as total_discount_amount from orders;

-- Sprint 4: Objective-Based Analysis
-- 4.1 Understand Customer Profile and Segmentation

-- 1)Identify customers who have placed more than one order. Display their customer ID, customer name and total number of orders.
select c.customer_id,concat(c.first_name,' ',c.last_name) as customer_name,count(o.order_id) as total_orders
from customers c
inner join orders o on c.customer_id=o.customer_id
group by c.customer_id,c.first_name,c.last_name
having count(o.order_id)>1;

-- 2)How many customers in each status?
select count(*) as customer_count ,customer_status
from customers
group by customer_status;


-- 4)How many customers belong to each gender?
select count(*) as total_customers ,gender
from customers
group by gender;

-- 5)Which age group has the highest number of customers?
SELECT
    CASE
        WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) BETWEEN 18 AND 25
            THEN '18-25'
        WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) BETWEEN 26 AND 35
            THEN '26-35'
        WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) BETWEEN 36 AND 45
            THEN '36-45'
        WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) BETWEEN 46 AND 60
            THEN '46-60'
        ELSE 'Other'
    END AS age_group,
    COUNT(*) AS total_customers
FROM customers
WHERE date_of_birth IS NOT NULL
GROUP BY age_group
ORDER BY total_customers DESC;

-- 6)Which cities have the highest number of customers?
SELECT city,COUNT(*) AS total_customers
FROM customers
GROUP BY city
ORDER BY total_customers DESC;


-- 7)Which states contribute the highest number of customers?
SELECT state, COUNT(*) AS total_customers
FROM customers
GROUP BY state
ORDER BY total_customers DESC;

-- 8)How many orders has each customer placed?
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_orders DESC;

-- 9)Who are the top 10 customers based on total spending?
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spending
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spending DESC
LIMIT 10;

-- 10)How many years has each customer been associated with the platform?
SELECT
    customer_id,
    CONCAT(first_name, ' ', last_name) AS customer_name,
    registration_date,
    TIMESTAMPDIFF(YEAR, registration_date, CURDATE()) AS tenure_years
FROM customers
ORDER BY tenure_years DESC;

-- 4.2 Understand Restaurant and Menu Activity
-- Q1. How many restaurants are available in each cuisine type?
select cuisine_type,count(restaurant_id) as count_restaurants from restaurants
group by cuisine_type
order by count_restaurants desc;

-- Q2. How many restaurants are there in each city and state?
select city,state,count(*) as count_restaurants  from restaurants
group by city,state
order by count_restaurants desc;


-- Q3. What is the average restaurant rating and price range for each cuisine?
SELECT
    cuisine_type,
    price_range,
    AVG(rating) AS avg_rating,
    COUNT(restaurant_id) AS restaurant_count
FROM restaurants
GROUP BY cuisine_type, price_range
ORDER BY avg_rating DESC;

-- Q4. Which menu categories have the highest number of items, and how many of those items are vegetarian?

SELECT
    item_category,
    COUNT(menu_item_id) AS total_items,
    SUM(CASE WHEN vegetarian = 'yes' THEN 1 ELSE 0 END) AS veg_items
FROM menu_items
GROUP BY item_category
ORDER BY total_items DESC;

-- Q5. How many restaurants and menu items are active versus inactive?
select restaurant_status,count(restaurant_id) as restaurant_count 
from restaurants 
group by restaurant_status;


SELECT
    item_status,
    COUNT(menu_item_id) AS total_menu_items
FROM menu_items
GROUP BY item_status;

-- 4.3 Analyze Order Patterns

-- 1Q. How many orders fall under each order status?
select count(order_id) as total_orders,order_status from orders
group by order_status;

-- Q2. Which restaurants and cuisines receive the highest number of orders?

SELECT
    r.restaurant_name,
    r.cuisine_type,
    COUNT(o.order_id) AS total_orders
FROM orders o
INNER JOIN restaurants r
    ON o.restaurant_id = r.restaurant_id
GROUP BY
    r.restaurant_name,
    r.cuisine_type
ORDER BY total_orders DESC;


-- Q3. What is the average order amount, total discount, and total revenue across orders?
SELECT
    AVG(total_amount) AS average_order_amount,
    SUM(discount_amount) AS total_discount,
    SUM(total_amount) AS total_revenue
FROM orders;


-- Q4. How does order activity change by month and year?
SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    MONTHNAME(order_date) AS month_name,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY
    YEAR(order_date),
    MONTH(order_date),
    MONTHNAME(order_date)
ORDER BY
    order_year,
    order_month;

-- Q5. Which customer groups place the most orders, and how do their order values differ?

SELECT
    c.customer_status,
    COUNT(o.order_id) AS total_orders,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value,
    SUM(o.total_amount) AS total_revenue
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_status
ORDER BY total_orders DESC;


-- 4.4 Evaluate Payment and Delivery Performance

-- 1Q.Which payment methods are most commonly used by customers?
SELECT
    payment_method,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY payment_method
ORDER BY total_orders DESC;

-- 2Q How many orders are handled by each delivery partner?
SELECT
    delivery_partner_name,
    COUNT(order_id) AS total_orders
FROM orders
WHERE delivery_partner_name IS NOT NULL
GROUP BY delivery_partner_name
ORDER BY total_orders DESC;


-- 

-- 4Q .Which orders have failed or pending payments?
select order_id,payment_method,payment_status,total_amount from orders
where payment_status in ('pending', payment_status='failed');

-- 5Q  Which delivery statuses have the highest number of orders?
select delivery_status,count(order_id) as total_orders from orders
group by delivery_status
order by total_orders desc;



-- 4.5 Understand Menu Item Usage and Product Engagement

-- Q1. Which menu item categories generate the highest demand and sales revenue?

SELECT
    m.item_category,
    COUNT(DISTINCT m.menu_item_id) AS total_menu_items,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.subtotal) AS total_sales
FROM menu_items m
left JOIN order_items oi
    ON m.menu_item_id = oi.menu_item_id
GROUP BY m.item_category
ORDER BY total_quantity_sold DESC;


-- Q2. Which vegetarian and non-vegetarian menu items perform better?
SELECT
    m.vegetarian,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.subtotal) AS total_sales
FROM menu_items m
JOIN order_items oi
    ON m.menu_item_id = oi.menu_item_id
GROUP BY m.vegetarian
ORDER BY total_quantity_sold DESC;

-- Q3. Which menu items are the top 10 best-selling products, and which restaurants sell them?
SELECT
    r.restaurant_name,
    m.item_name,
    m.item_category,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.subtotal) AS total_sales
FROM restaurants r
JOIN menu_items m
    ON r.restaurant_id = m.restaurant_id
JOIN order_items oi
    ON m.menu_item_id = oi.menu_item_id
GROUP BY
    r.restaurant_name,
    r.restaurant_id,
    m.menu_item_id,
    m.item_name,
    m.item_category
ORDER BY total_quantity_sold DESC
LIMIT 10;


-- Q4. How do active and inactive menu items compare in terms of sales performance?

DELIMITER //

CREATE PROCEDURE sp_menu_status_performance()
BEGIN
    SELECT
        m.item_status,
        COUNT(DISTINCT m.menu_item_id) AS total_items,
        COALESCE(SUM(oi.quantity), 0) AS total_quantity_sold,
        COALESCE(SUM(oi.subtotal), 0) AS total_sales
    FROM menu_items m
    LEFT JOIN order_items oi
        ON m.menu_item_id = oi.menu_item_id
    GROUP BY m.item_status
    ORDER BY total_quantity_sold DESC;
END //

DELIMITER ;

CALL sp_menu_status_performance();

-- Understand whether active menu items are generating demand and how inactive items performed historically.



-- Q5. Does preparation time influence menu item demand?
DELIMITER //

CREATE PROCEDURE sp_preparation_time_analysis()
BEGIN
    SELECT
        CASE
            WHEN m.preparation_time <= 15 THEN 'Quick Preparation'
            WHEN m.preparation_time <= 30 THEN 'Medium Preparation'
            ELSE 'Long Preparation'
        END AS preparation_category,
        COUNT(DISTINCT m.menu_item_id) AS total_items,
        SUM(oi.quantity) AS total_quantity_sold,
        SUM(oi.subtotal) AS total_sales
    FROM menu_items m
    left JOIN order_items oi
        ON m.menu_item_id = oi.menu_item_id
    GROUP BY preparation_category
    ORDER BY total_quantity_sold DESC;
END //



DELIMITER ;

CALL sp_preparation_time_analysis();

