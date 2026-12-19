/* All rows in this lab are synthetic. This reset affects only its demo database. */
DROP DATABASE IF EXISTS mysql_lab_optimization_demo;
CREATE DATABASE mysql_lab_optimization_demo;
USE mysql_lab_optimization_demo;

/* Task 1: category sales by date range. */
create table products(
id INT PRIMARY KEY,
nombre VARCHAR (10),
category_id INT,
price DECIMAL,
stock INT
);

create table categories(
id INT PRIMARY KEY,
nombre VARCHAR(20)
);

create table orders(
id INT PRIMARY KEY,
order_date DATE,
customer_id INT
);

create table order_items(
id INT PRIMARY KEY,
order_id INT,
product_id INT,
quantity INT
);

INSERT INTO categories (id, nombre) VALUES (1, 'Hardware'), (2, 'Accessories');
INSERT INTO products (id, nombre, category_id, price, stock) VALUES
(1, 'Monitor', 1, 180.00, 12),
(2, 'Mouse', 2, 25.00, 40);
INSERT INTO orders (id, order_date, customer_id) VALUES
(1, '2023-01-10', 101),
(2, '2023-12-20', 102),
(3, '2024-01-05', 103);
INSERT INTO order_items (id, order_id, product_id, quantity) VALUES
(1, 1, 1, 2),
(2, 2, 2, 5),
(3, 3, 1, 1);

/* Original query: */
/* This query calculates total sales by category for one year. */
/* Without EXPLAIN. */
SELECT c.nombre, SUM(oi.quantity * p.price) AS total_sales
FROM order_items oi
JOIN orders o ON oi.order_id = o.id
JOIN products p ON oi.product_id = p.id
JOIN categories c ON p.category_id = c.id
WHERE o.order_date >= '2023-01-01' AND o.order_date < '2024-01-01'
GROUP BY c.nombre;

/* Optimized query without EXPLAIN. */
CREATE INDEX idx_orders_order_date ON orders(order_date);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);
CREATE INDEX idx_products_category_id ON products(category_id);

SELECT c.nombre AS category_name, SUM(oi.quantity * p.price) AS total_sales
FROM order_items oi
JOIN orders o ON oi.order_id = o.id
JOIN products p ON oi.product_id = p.id
JOIN categories c ON p.category_id = c.id
WHERE o.order_date >= '2023-01-01' AND o.order_date < '2024-01-01'
GROUP BY c.nombre;

/* Original query with EXPLAIN. */
EXPLAIN SELECT c.nombre, SUM(oi.quantity * p.price) AS total_sales
FROM order_items oi
JOIN orders o ON oi.order_id = o.id
JOIN products p ON oi.product_id = p.id
JOIN categories c ON p.category_id = c.id
WHERE o.order_date >= '2023-01-01' AND o.order_date < '2024-01-01'
GROUP BY c.nombre;

/* Optimized query with EXPLAIN. */
EXPLAIN SELECT c.nombre AS category_name, SUM(oi.quantity * p.price) AS total_sales
FROM order_items oi
JOIN orders o ON oi.order_id = o.id
JOIN products p ON oi.product_id = p.id
JOIN categories c ON p.category_id = c.id
WHERE o.order_date >= '2023-01-01' AND o.order_date < '2024-01-01'
GROUP BY c.nombre;


/* Task 2: social network likes by timestamp. */
/* The social network example uses the following tables. */
DROP DATABASE IF EXISTS mysql_lab_social_demo;
CREATE DATABASE mysql_lab_social_demo;
use mysql_lab_social_demo;
create table users(
id INT PRIMARY KEY,
username VARCHAR (25),
created_at DATE
);

 create table posts(
id INT PRIMARY KEY,
user_id INT,
content TEXT,
created_at DATETIME
);

 create table likes(
id INT PRIMARY KEY,
post_id INT,
user_id INT,
created_at DATETIME
);

/* Synthetic sample rows for the June 2023 query. */
INSERT INTO users (id, username, created_at) VALUES
(1, 'alex_demo', '2022-01-10'),
(2, 'sam_demo', '2022-03-15');
INSERT INTO posts (id, user_id, content, created_at) VALUES
(1, 1, 'Sample post A', '2023-05-30 10:00:00'),
(2, 2, 'Sample post B', '2023-06-02 12:00:00');
INSERT INTO likes (id, post_id, user_id, created_at) VALUES
(1, 1, 2, '2023-06-01 09:00:00'),
(2, 2, 1, '2023-06-30 23:59:00'),
(3, 1, 1, '2023-07-01 00:00:00');

/* Original query: */
/* This query counts likes on users posts during June 2023. */

SELECT u.username, COUNT(l.id) AS like_count
FROM users u
JOIN posts p ON u.id = p.user_id
JOIN likes l ON p.id = l.post_id
WHERE l.created_at >= '2023-06-01' AND l.created_at < '2023-07-01'
GROUP BY u.username
ORDER BY like_count DESC;

EXPLAIN SELECT u.username, COUNT(l.id) AS like_count
FROM users u
JOIN posts p ON u.id = p.user_id
JOIN likes l ON p.id = l.post_id
WHERE l.created_at >= '2023-06-01' AND l.created_at < '2023-07-01'
GROUP BY u.username
ORDER BY like_count DESC;

CREATE INDEX idx_likes_created_at ON likes(created_at);
CREATE INDEX idx_posts_user_id ON posts(user_id);
CREATE INDEX idx_likes_post_id ON likes(post_id);

SELECT u.username, COUNT(l.id) AS like_count
FROM users u
JOIN posts p ON u.id = p.user_id
JOIN likes l ON p.id = l.post_id
WHERE l.created_at >= '2023-06-01' AND l.created_at < '2023-07-01'
GROUP BY u.username
ORDER BY like_count DESC;

EXPLAIN SELECT u.username, COUNT(l.id) AS like_count
FROM users u
JOIN posts p ON u.id = p.user_id
JOIN likes l ON p.id = l.post_id
WHERE l.created_at >= '2023-06-01' AND l.created_at < '2023-07-01'
GROUP BY u.username
ORDER BY like_count DESC;
