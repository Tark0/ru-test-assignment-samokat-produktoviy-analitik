WITH first_orders AS (
    SELECT
        o.order_id,
        o.user_id,
        o.order_date,
        o.warehouse_id,
        ROW_NUMBER() OVER (
            PARTITION BY o.user_id
            ORDER BY o.order_date ASC, o.order_id ASC
        ) AS rn
    FROM orders o
),
filtered_first_orders AS (
    SELECT
        fo.order_id
    FROM first_orders fo
    JOIN warehouses w
        ON fo.warehouse_id = w.warehouse_id
    WHERE fo.rn = 1
      AND w.city IN ('СПб', 'Санкт-Петербург')
      AND EXTRACT(MONTH FROM fo.order_date) = 8
      AND EXTRACT(DAY FROM fo.order_date) BETWEEN 15 AND 30
)
SELECT
    p.product_id,
    p.product,
    p.category,
    COUNT(*) AS orders_count
FROM filtered_first_orders ffo
JOIN order_lines ol
    ON ffo.order_id = ol.order_id
JOIN products p
    ON ol.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product,
    p.category
ORDER BY
    orders_count DESC,
    p.product_id ASC
LIMIT 5;