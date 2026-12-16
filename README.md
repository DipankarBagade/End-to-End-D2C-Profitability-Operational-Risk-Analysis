# D2C profitability

![+188K to −24K 12% of orders came back.](https://raw.githubusercontent.com/DipankarBagade/DipankarBagade/main/cards/21.svg)

[Inspect the SQL](sql/05_rto_analysis.sql) · [Power BI report](dashboard/dashboard.pbix) · [Load the data](data_loading_instructions.md)

## How it works

```mermaid
flowchart LR
    A["Orders and costs"] --> B["Join delivery records"] --> C["Adjust contribution"] --> D["Power BI"]
```

## What changed the decision?

The model counts **1.85M in revenue** before the delivery adjustment. At a 12% return-to-origin rate, the model loses 212K of contribution. I would investigate failed deliveries before raising the acquisition budget.

| Contribution | Before delivery adjustment | After delivery adjustment |
| --- | ---: | ---: |
| After marketing | +188K | −24K |

### Reproduce the analysis

Follow the loading guide above. Run the scripts in [sql](sql) in numerical order. Compare [CM2](sql/04_cm1_cm2.sql) with [adjusted CM2](sql/05_rto_analysis.sql). The adjustment recognises revenue only for delivered orders while retaining product, packaging and shipping costs.

## Tech Stack

* **PostgreSQL** — Data modeling and financial analysis
* **SQL** — Contribution and operational logic
* **Power BI** — Executive dashboard design
* **DAX** — Financial metric engineering and normalization

---

## Business Metrics Modeled

### Revenue Layer

* Total Revenue
* Total Orders
* Average Order Value (AOV)

### Contribution Layer

* CM1 = Revenue – Product Cost – Shipping – Packaging
* CM2 = CM1 – Normalized Marketing Spend
* CM2 Margin

### Marketing Layer

* Blended ROAS
* CPC, CTR, CPA
* Marketing Spend Normalization

### Operations Layer

* RTO Rate
* Revenue at Risk
* RTO-Adjusted CM2

---


## Related investigations

- [Reconcile payments and refunds](frido-work-samples/d2c-payment-reconciliation)
- [Investigate dispatch delays and SKU availability](frido-work-samples/d2c-sku-dispatch-analytics)
