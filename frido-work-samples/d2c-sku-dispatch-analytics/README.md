# SKU Availability & Dispatch SLA Control
Independent, AI-assisted Frido-inspired application sample; synthetic data, not a live business integration.

Run `python run.py` from this directory (Python 3; standard library only). It imports the two `input_*.csv` files into SQLite, runs `analysis.sql`, validates unique orders and report totals, and exports the three `report_*.csv` files. Import those reports into Excel or Power BI for dashboards.

**Business question:** Which products face stock pressure and which channel orders require dispatch escalation?

- `report_stock.csv`: six SKUs, 14-day non-cancelled booked units / 14 as a demand proxy, open order reservations, available stock, stock cover, lead-time risk and gross replenishment review units (three-day safety buffer).
- `report_dispatch.csv`: one row per order; a two-calendar-day SLA and separate overdue-open versus late-dispatched statuses.
- `report_channel.csv`: channel-level exception counts.

## Illustrative findings
120 orders, six SKUs and three channels; 12 overdue open orders, 38 late dispatches and three SKUs flagged for inventory review.

**Action:** Review stockout/reorder flags with the inventory owner, then assign overdue open orders to fulfilment. Inbound inventory is shown but not netted against reorder quantity because confirmed ETA is unavailable. Booked demand is not actual consumption; cancellations, partial deliveries and supplier constraints require additional production controls. Assumed cutoff: 1 December 2026.
