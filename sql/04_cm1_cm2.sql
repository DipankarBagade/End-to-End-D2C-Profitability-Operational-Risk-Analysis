-- CM1 per Order
SELECT 
    o.order_id,
    o.total_price
        - (o.quantity * c.product_cost)
        - c.shipping_cost
        - c.packaging_cost AS cm1
FROM orders o
JOIN costs c 
    ON o.product_id = c.product_id
WHERE o.order_status = 'Completed';

-- CM2 with Scaled Marketing
WITH scaled_spend AS (
    SELECT 
        SUM(ad_spend) * 
        ((SELECT SUM(total_price) 
          FROM orders 
          WHERE order_status='Completed') 
         / SUM(revenue)) AS adjusted_spend
    FROM ads
),
cm1_table AS (
    SELECT 
        o.total_price
            - (o.quantity * c.product_cost)
            - c.shipping_cost
            - c.packaging_cost AS cm1
    FROM orders o
    JOIN costs c 
        ON o.product_id = c.product_id
    WHERE o.order_status = 'Completed'
)

SELECT 
    SUM(cm1) AS total_cm1,
    SUM(cm1) - (SELECT adjusted_spend FROM scaled_spend) AS total_cm2
FROM cm1_table;

-- SKU-Level CM2
WITH scaled_spend AS (
    SELECT 
        SUM(ad_spend) * 
        ((SELECT SUM(total_price) 
          FROM orders 
          WHERE order_status='Completed') 
         / SUM(revenue)) AS adjusted_spend
    FROM ads
),
order_count AS (
    SELECT COUNT(*) AS total_orders
    FROM orders
    WHERE order_status='Completed'
)

SELECT 
    o.product_id,
    COUNT(*) AS order_volume,
    SUM(o.total_price) AS revenue,
    SUM(o.total_price 
        - (o.quantity * c.product_cost)
        - c.shipping_cost
        - c.packaging_cost) AS cm1,
    SUM(o.total_price 
        - (o.quantity * c.product_cost)
        - c.shipping_cost
        - c.packaging_cost)
        - ((SELECT adjusted_spend FROM scaled_spend)
           / (SELECT total_orders FROM order_count)
           * COUNT(*)) AS cm2
FROM orders o
JOIN costs c 
    ON o.product_id = c.product_id
WHERE o.order_status='Completed'
GROUP BY o.product_id
ORDER BY cm2 DESC;