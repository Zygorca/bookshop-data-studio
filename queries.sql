-- Q1: All books in the Technology category, cheapest first
SELECT title, author, price
FROM books
WHERE category = 'Technology'
ORDER BY price ASC;

-- Q2: Books that are out of stock
SELECT title, category
FROM books
WHERE stock = 0;

-- Q3: Number of customers per city
SELECT city, COUNT(*) AS customers
FROM customers
GROUP BY city
ORDER BY customers DESC, city;

-- Q4: Total value of each order
SELECT o.order_id,
       c.name AS customer,
       o.order_date,
       SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id
ORDER BY o.order_id;

-- Q5: Revenue per book category
SELECT b.category,
       SUM(oi.quantity) AS copies_sold,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN books b ON b.book_id = oi.book_id
GROUP BY b.category
ORDER BY revenue DESC;

-- Q6: Top 3 customers by total spend
SELECT c.name, c.city,
       SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id
ORDER BY total_spent DESC
LIMIT 3;

-- Q7: Best-selling books by copies sold
SELECT b.title, SUM(oi.quantity) AS copies_sold
FROM books b
JOIN order_items oi ON oi.book_id = b.book_id
GROUP BY b.book_id
ORDER BY copies_sold DESC, b.title
LIMIT 5;

-- Q8: Customers who have never placed an order
SELECT c.name, c.city
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- Q9: Monthly revenue
SELECT substr(o.order_date, 1, 7) AS month,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY month
ORDER BY month;

-- Q10: Orders above the average order value
WITH order_totals AS (
    SELECT o.order_id, o.customer_id,
           SUM(oi.quantity * oi.unit_price) AS total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY o.order_id
)
SELECT c.name, ot.order_id, ot.total
FROM order_totals ot
JOIN customers c ON c.customer_id = ot.customer_id
WHERE ot.total > (SELECT AVG(total) FROM order_totals)
ORDER BY ot.total DESC;
