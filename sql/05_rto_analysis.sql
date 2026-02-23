

-- RTO Rate
SELECT 
    COUNT(*) FILTER (WHERE delivery_status = 'RTO')::decimal
    / COUNT(*) AS rto_rate
FROM logistics;

-- Revenue at Risk
SELECT 
    SUM(o.total_price) AS revenue_at_risk
FROM orders o
JOIN logistics l 
    ON o.order_id = l.order_id
WHERE l.delivery_status = 'RTO'
AND o.order_status = 'Completed';

-- RTO-Adjusted CM2
WITH scaled_spend AS (
    SELECT 
        SUM(ad_spend) * 
        ((SELECT SUM(total_price) 
          FROM orders 
          WHERE order_status='Completed') 
         / SUM(revenue)) AS adjusted_spend
    FROM ads
),
rto_adjusted AS (
    SELECT 
        CASE 
            WHEN l.delivery_status = 'Delivered' 
                THEN o.total_price
            ELSE 0
        END AS adjusted_revenue,
        (o.quantity * c.product_cost) AS product_cost,
        c.shipping_cost,
        c.packaging_cost
    FROM orders o
    JOIN costs c 
        ON o.product_id = c.product_id
    JOIN logistics l 
        ON o.order_id = l.order_id
    WHERE o.order_status = 'Completed'
)

SELECT 
    SUM(adjusted_revenue 
        - product_cost 
        - shipping_cost 
        - packaging_cost) 
        - (SELECT adjusted_spend FROM scaled_spend) 
    AS rto_adjusted_cm2
FROM rto_adjusted;