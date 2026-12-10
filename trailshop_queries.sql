-- 1. Product catalog with category and stock status
SELECT p.product_id,
       p.name,
       c.category_name,
       p.price,
       CASE
           WHEN p.stock_quantity = 0 THEN 'Out of Stock'
           WHEN p.stock_quantity < 5 THEN 'Low Stock'
           ELSE 'In Stock'
       END AS stock_status
FROM products p
JOIN product_categories pc ON pc.product_id = p.product_id
JOIN categories c ON c.category_id = pc.category_id
ORDER BY p.name, c.category_name;

-- 2. Customers who placed more than two orders
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       COUNT(o.order_id) AS order_count
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(o.order_id) > 2
ORDER BY order_count DESC;

-- 3. Products that have never been ordered
SELECT p.product_id, p.name
FROM products p
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items oi
    WHERE oi.product_id = p.product_id
);

-- 4. Revenue per order status
SELECT o.status,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.status
ORDER BY revenue DESC;

-- 5. Monthly revenue
SELECT DATE_TRUNC('month', o.order_date) AS month,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY DATE_TRUNC('month', o.order_date)
ORDER BY month;

-- 6. Average product rating
SELECT p.product_id,
       p.name,
       ROUND(AVG(r.rating), 2) AS average_rating,
       COUNT(r.review_id) AS review_count
FROM products p
LEFT JOIN reviews r ON r.product_id = p.product_id
GROUP BY p.product_id, p.name
ORDER BY average_rating DESC NULLS LAST;

-- 7. Customer order summary
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       COUNT(DISTINCT o.order_id) AS order_count,
       COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC;

-- 8. Customer review for a selected product
SELECT r.review_id,
       r.rating,
       r.title,
       r.body,
       c.first_name || ' ' || c.last_name AS reviewer
FROM reviews r
JOIN customers c ON c.customer_id = r.customer_id
WHERE r.product_id = 1
ORDER BY r.created_at DESC;
