CREATE TABLE orders (
    order_id TEXT PRIMARY KEY,
    product_id TEXT,
    product_category TEXT,
    quantity INT,
    unit_price NUMERIC,
    total_price NUMERIC,
    order_date DATE,
    customer_id TEXT,
    payment_type TEXT,
    order_status TEXT
);

CREATE TABLE ads (
    date DATE,
    platform TEXT,
    campaign_type TEXT,
    industry TEXT,
    country TEXT,
    impressions INT,
    clicks INT,
    ad_spend NUMERIC,
    conversions INT,
    revenue NUMERIC
);

CREATE TABLE costs (
    product_id TEXT PRIMARY KEY,
    product_cost NUMERIC,
    shipping_cost NUMERIC,
    packaging_cost NUMERIC
);

CREATE TABLE logistics (
    order_id TEXT PRIMARY KEY,
    ship_date DATE,
    delivery_date DATE,
    delivery_status TEXT
);


SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM ads;
SELECT COUNT(*) FROM costs;
SELECT COUNT(*) FROM logistics;

SELECT 
    SUM(total_price) AS total_revenue
FROM orders
WHERE order_status = 'Completed';

SELECT 
    COUNT(*) AS completed_orders
FROM orders
WHERE order_status = 'Completed';

SELECT 
    SUM(total_price) / COUNT(*) AS aov
FROM orders
WHERE order_status = 'Completed';

SELECT 
    SUM(quantity) AS total_units
FROM orders
WHERE order_status = 'Completed';

SELECT 
    COUNT(*) FILTER (WHERE order_status = 'Refunded')::decimal
    / COUNT(*) AS refund_rate
FROM orders;

SELECT 
    platform,
    SUM(impressions) AS total_impressions,
    SUM(clicks) AS total_clicks,
    SUM(ad_spend) AS total_spend,
    SUM(revenue) AS total_revenue,
    SUM(clicks)::decimal / SUM(impressions) AS ctr,
    SUM(ad_spend) / SUM(clicks) AS cpc,
    SUM(revenue) / SUM(ad_spend) AS roas,
    SUM(ad_spend) / SUM(conversions) AS cpa
FROM ads
GROUP BY platform;

SELECT 
    o.order_id,
    o.total_price AS revenue,
    (o.quantity * c.product_cost) AS product_cost_total,
    c.shipping_cost,
    c.packaging_cost,
    o.total_price
        - (o.quantity * c.product_cost)
        - c.shipping_cost
        - c.packaging_cost AS cm1
FROM orders o
JOIN costs c 
    ON o.product_id = c.product_id
WHERE o.order_status = 'Completed';

SELECT 
    SUM(ad_spend) / SUM(conversions) AS avg_cac
FROM ads;

WITH cm1_table AS (
    SELECT 
        o.order_id,
        o.total_price,
        (o.quantity * c.product_cost) AS product_cost_total,
        c.shipping_cost,
        c.packaging_cost,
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
    order_id,
    cm1,
    cm1 - (SELECT SUM(ad_spend)/SUM(conversions) FROM ads) AS cm2
FROM cm1_table;

SELECT 
    COUNT(*) FILTER (WHERE delivery_status = 'RTO')::decimal
    / COUNT(*) AS rto_rate
FROM logistics;

SELECT 
    AVG(delivery_date - ship_date) AS avg_tat
FROM logistics;

SELECT COUNT(*) 
FROM orders
WHERE order_status = 'Completed'; 

SELECT 
    SUM(total_price) - 
    (SUM(total_price) / COUNT(*) * COUNT(*))
FROM orders
WHERE order_status = 'Completed';

SELECT 
    SUM(cm1) AS total_cm1,
    SUM(cm1) - (SELECT SUM(ad_spend) FROM ads) AS total_cm2
FROM (
    SELECT 
        o.total_price
            - (o.quantity * c.product_cost)
            - c.shipping_cost
            - c.packaging_cost AS cm1
    FROM orders o
    JOIN costs c 
        ON o.product_id = c.product_id
    WHERE o.order_status = 'Completed'
) t;

SELECT SUM(ad_spend) FROM ads;

SELECT SUM(total_price)
FROM orders
WHERE order_status = 'Completed';

SELECT 
    SUM(ad_spend) AS total_ad_spend,
    SUM(revenue) AS ads_reported_revenue,
    SUM(revenue) / SUM(ad_spend) AS blended_roas
FROM ads;

SELECT 
    1846623.5468 / SUM(revenue) AS scaling_factor
FROM ads;

SELECT 
    SUM(ad_spend) * (1846623.5468 / SUM(revenue)) AS scaled_ad_spend
FROM ads;

WITH cm1_table AS (
    SELECT 
        o.total_price
            - (o.quantity * c.product_cost)
            - c.shipping_cost
            - c.packaging_cost AS cm1
    FROM orders o
    JOIN costs c 
        ON o.product_id = c.product_id
    WHERE o.order_status = 'Completed'
),
scaled_spend AS (
    SELECT 
        SUM(ad_spend) * 
        ((SELECT SUM(total_price) FROM orders WHERE order_status='Completed') 
         / SUM(revenue)) AS adjusted_spend
    FROM ads
)

SELECT 
    SUM(cm1) AS total_cm1,
    SUM(cm1) - (SELECT adjusted_spend FROM scaled_spend) AS total_cm2
FROM cm1_table;

SELECT 
    188061.8438308038 / 1846623.5468 AS cm2_margin;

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
    SUM(o.total_price) AS revenue,
    SUM(o.quantity * c.product_cost) AS product_cost,
    SUM(c.shipping_cost) AS shipping,
    SUM(c.packaging_cost) AS packaging,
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

SELECT 
    o.product_id,
    COUNT(*) FILTER (WHERE l.delivery_status = 'RTO')::decimal 
        / COUNT(*) AS rto_rate
FROM orders o
JOIN logistics l 
    ON o.order_id = l.order_id
GROUP BY o.product_id
ORDER BY rto_rate DESC;

SELECT delivery_status, COUNT(*)
FROM logistics
GROUP BY delivery_status;

SELECT COUNT(*) FROM logistics;
SELECT COUNT(*) FROM orders;

SELECT 
    SUM(o.total_price) AS revenue_at_risk
FROM orders o
JOIN logistics l 
    ON o.order_id = l.order_id
WHERE l.delivery_status = 'RTO'
AND o.order_status = 'Completed';

SELECT 
    SUM(o.total_price) AS realized_revenue
FROM orders o
JOIN logistics l 
    ON o.order_id = l.order_id
WHERE l.delivery_status = 'Delivered'
AND o.order_status = 'Completed';

WITH rto_adjusted AS (
    SELECT 
        o.order_id,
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
        - packaging_cost) AS rto_adjusted_cm1
FROM rto_adjusted;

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