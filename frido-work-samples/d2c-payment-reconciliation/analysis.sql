-- Aggregate each source before joining, to avoid duplicate financial amounts.
CREATE VIEW report_reconciliation AS
WITH refunds AS (SELECT order_id, SUM(CAST(refund_amount AS INTEGER)) AS refunds FROM input_refunds GROUP BY order_id),
settlements AS (SELECT order_id, COUNT(*) AS settlement_rows, SUM(CAST(received AS INTEGER)) AS received FROM input_settlements GROUP BY order_id),
base AS (SELECT o.order_id,o.mode,o.due_date, CAST(o.order_amount AS INTEGER) AS gross,
 CAST(o.fee AS INTEGER) AS fee,COALESCE(r.refunds,0) AS refunds,
 COALESCE(s.received,0) AS received,COALESCE(s.settlement_rows,0) AS settlement_rows,
 CAST(o.order_amount AS INTEGER)-CAST(o.fee AS INTEGER)-COALESCE(r.refunds,0) AS expected
 FROM input_sales o LEFT JOIN refunds r ON o.order_id=r.order_id LEFT JOIN settlements s ON o.order_id=s.order_id)
SELECT *,expected-received AS variance,
 CASE WHEN received=expected THEN 'MATCHED' WHEN received>expected THEN 'OVERPAID'
 WHEN settlement_rows=0 AND due_date>'2026-12-01' THEN 'NOT_DUE'
 WHEN settlement_rows=0 THEN 'MISSING_DUE'
 WHEN due_date>'2026-12-01' THEN 'PARTIAL_NOT_DUE' ELSE 'UNDERPAID_DUE' END AS status,
 CAST(MAX(0,julianday('2026-12-01')-julianday(due_date)) AS INTEGER) AS days_past_due
FROM base;
CREATE VIEW report_mode_summary AS
SELECT mode,COUNT(*) AS orders,SUM(expected) AS expected,SUM(received) AS received,
 SUM(CASE WHEN status IN ('MISSING_DUE','UNDERPAID_DUE') THEN variance ELSE 0 END) AS overdue_shortfall,
 SUM(CASE WHEN status='OVERPAID' THEN -variance ELSE 0 END) AS overpayments,
 SUM(CASE WHEN status IN ('NOT_DUE','PARTIAL_NOT_DUE') THEN variance ELSE 0 END) AS not_due_balance
FROM report_reconciliation GROUP BY mode;
CREATE VIEW report_unmatched_settlements AS
SELECT s.* FROM input_settlements s LEFT JOIN input_sales o ON s.order_id=o.order_id WHERE o.order_id IS NULL;
