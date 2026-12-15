-- Synthetic scenario as of 2026-12-01. SLA = 2 calendar days.
CREATE VIEW report_dispatch AS
SELECT order_id, sku, channel, order_date, CAST(units AS INTEGER) AS units, status, dispatch_date,
       CASE WHEN status='OPEN' AND julianday('2026-12-01')-julianday(order_date)>2 THEN 'OVERDUE_OPEN'
            WHEN status='DISPATCHED' AND julianday(dispatch_date)-julianday(order_date)>2 THEN 'LATE_DISPATCH'
            WHEN status='OPEN' THEN 'OPEN_WITHIN_SLA' ELSE status END AS sla_status
FROM input_orders;
CREATE VIEW report_stock AS
WITH demand AS (
 SELECT sku, SUM(CASE WHEN status!='CANCELLED' THEN CAST(units AS INTEGER) ELSE 0 END) AS booked_units,
        SUM(CASE WHEN status='OPEN' THEN CAST(units AS INTEGER) ELSE 0 END) AS reserved_units
 FROM input_orders GROUP BY sku
), metrics AS (
 SELECT s.sku, s.product, CAST(s.on_hand AS INTEGER) AS on_hand, CAST(s.inbound AS INTEGER) AS inbound,
 CAST(s.lead_days AS INTEGER) AS lead_days, COALESCE(d.booked_units,0) AS booked_units_14d,
 COALESCE(d.reserved_units,0) AS reserved_units,
 CAST(s.on_hand AS INTEGER)-COALESCE(d.reserved_units,0) AS available,
 COALESCE(d.booked_units,0)/14.0 AS daily_demand
 FROM input_stock s LEFT JOIN demand d ON s.sku=d.sku
)
SELECT sku,product,on_hand,inbound,lead_days,booked_units_14d,reserved_units,available,
 ROUND(daily_demand,2) AS avg_daily_bookings,
 CASE WHEN daily_demand>0 THEN ROUND(MAX(0,available)/daily_demand,1) END AS stock_cover_days,
 CASE WHEN available<=0 THEN 'STOCKOUT_RISK' WHEN available<daily_demand*lead_days THEN 'REORDER_REVIEW' ELSE 'OK' END AS risk,
 MAX(0,CAST((CAST(daily_demand*(lead_days+3) AS INTEGER)+(daily_demand*(lead_days+3)>CAST(daily_demand*(lead_days+3) AS INTEGER)))-available AS INTEGER)) AS gross_reorder_review_units
FROM metrics;
CREATE VIEW report_channel AS
SELECT channel, COUNT(*) AS orders, SUM(status!='CANCELLED') AS active_orders,
 SUM(sla_status='OVERDUE_OPEN') AS overdue_open, SUM(sla_status='LATE_DISPATCH') AS late_dispatch
FROM report_dispatch GROUP BY channel;
