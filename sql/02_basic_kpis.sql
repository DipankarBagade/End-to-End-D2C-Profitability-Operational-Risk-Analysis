

-- Row validation
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM ads;
SELECT COUNT(*) FROM costs;
SELECT COUNT(*) FROM logistics;

-- Revenue
SELECT SUM(total_price) AS total_revenue
FROM orders
WHERE order_status = 'Completed';

-- Completed Orders
SELECT COUNT(*) AS completed_orders
FROM orders
WHERE order_status = 'Completed';

-- AOV
SELECT SUM(total_price) / COUNT(*) AS aov
FROM orders
WHERE order_status = 'Completed';

-- Total Units
SELECT SUM(quantity) AS total_units
FROM orders
WHERE order_status = 'Completed';

-- Refund Rate
SELECT 
    COUNT(*) FILTER (WHERE order_status = 'Refunded')::decimal
    / COUNT(*) AS refund_rate
FROM orders;