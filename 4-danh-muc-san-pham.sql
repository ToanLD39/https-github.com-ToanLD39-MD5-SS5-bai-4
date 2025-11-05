--1
SELECT 
    p.category,
    SUM(s.total_price) AS total_revenue,
    '2025-01' AS month
FROM products p
JOIN sales s ON p.product_id = s.product_id
WHERE EXTRACT(MONTH FROM s.sale_date) = 1
  AND EXTRACT(YEAR FROM s.sale_date) = 2025
GROUP BY p.category;

--2
SELECT 
    p.category,
    SUM(s.total_price) AS total_revenue,
    '2025-01' AS month
FROM products p
JOIN sales s ON p.product_id = s.product_id
WHERE EXTRACT(MONTH FROM s.sale_date) = 1
  AND EXTRACT(YEAR FROM s.sale_date) = 2025
GROUP BY p.category

UNION

SELECT 
    p.category,
    SUM(s.total_price) AS total_revenue,
    '2025-02' AS month
FROM products p
JOIN sales s ON p.product_id = s.product_id
WHERE EXTRACT(MONTH FROM s.sale_date) = 2
  AND EXTRACT(YEAR FROM s.sale_date) = 2025
GROUP BY p.category;

--3
-- Danh mục có mặt trong tháng 1
SELECT DISTINCT p.category
FROM products p
JOIN sales s ON p.product_id = s.product_id
WHERE EXTRACT(MONTH FROM s.sale_date) = 1
  AND EXTRACT(YEAR FROM s.sale_date) = 2025

INTERSECT

-- Danh mục có mặt trong tháng 2
SELECT DISTINCT p.category
FROM products p
JOIN sales s ON p.product_id = s.product_id
WHERE EXTRACT(MONTH FROM s.sale_date) = 2
  AND EXTRACT(YEAR FROM s.sale_date) = 2025;

--4
SELECT 
    p.category,
    SUM(s.total_price) AS total_revenue
FROM products p
JOIN sales s ON p.product_id = s.product_id
WHERE EXTRACT(MONTH FROM s.sale_date) = 2
  AND EXTRACT(YEAR FROM s.sale_date) = 2025
GROUP BY p.category
HAVING SUM(s.total_price) = (
    SELECT MAX(total_sum)
    FROM (
        SELECT SUM(s2.total_price) AS total_sum
        FROM products p2
        JOIN sales s2 ON p2.product_id = s2.product_id
        WHERE EXTRACT(MONTH FROM s2.sale_date) = 2
          AND EXTRACT(YEAR FROM s2.sale_date) = 2025
        GROUP BY p2.category
    ) AS sub
);

--5
WITH jan AS (
    SELECT 
        p.category,
        SUM(s.total_price) AS jan_revenue
    FROM products p
    JOIN sales s ON p.product_id = s.product_id
    WHERE EXTRACT(MONTH FROM s.sale_date) = 1
      AND EXTRACT(YEAR FROM s.sale_date) = 2025
    GROUP BY p.category
),
feb AS (
    SELECT 
        p.category,
        SUM(s.total_price) AS feb_revenue
    FROM products p
    JOIN sales s ON p.product_id = s.product_id
    WHERE EXTRACT(MONTH FROM s.sale_date) = 2
      AND EXTRACT(YEAR FROM s.sale_date) = 2025
    GROUP BY p.category
)
SELECT 
    COALESCE(j.category, f.category) AS category,
    COALESCE(j.jan_revenue, 0) AS jan_revenue,
    COALESCE(f.feb_revenue, 0) AS feb_revenue,
    (COALESCE(f.feb_revenue, 0) - COALESCE(j.jan_revenue, 0)) AS growth
FROM jan j
FULL JOIN feb f ON j.category = f.category;

