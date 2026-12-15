# COD & Prepaid Settlement Audit
Independent, AI-assisted Frido-inspired application sample; synthetic INR amounts and payment terms, not actual company data.

Run `python run.py` (Python 3; standard library only). The script loads three CSVs into SQLite, aggregates refunds and split settlements by order before joining, checks uniqueness and control totals, and exports reports for Finance. Excel and Power BI can import the CSV outputs.

- `report_reconciliation.csv`: expected = gross order amount minus assumed fees minus refunds; variance = expected minus received. Flags matched, overpaid, missing due, underpaid due and not-yet-due balances.
- `report_mode_summary.csv`: COD versus prepaid expected and received amounts, overdue shortfalls, overpayments and not-yet-due balances.
- `report_unmatched_settlements.csv`: receipts without a corresponding order; investigate separately instead of silently dropping them.

## Illustrative findings
80 orders, INR 99,620 expected, INR 76,854 matched receipts, INR 5,859 overdue, INR 17,057 not yet due, INR 150 overpayments and INR 450 unmatched receipts.

Assumed cutoff: 1 December 2026. Positive variance is an outstanding balance, not necessarily a loss. Production adaptation requires actual courier and payment-provider fee schedules, tax treatment, settlement calendars, refunds, order-line keys and duplicate handling. The supplied data is a snapshot; future receipts are not included. No live payment provider integrations or scheduled automation are claimed.
