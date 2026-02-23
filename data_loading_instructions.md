# Data Loading & Modeling Documentation

## 1. Data Sources

This project integrates four structured datasets:

* `orders_clean.csv` — transactional order-level data
* `ads_clean.csv` — aggregated advertising performance data
* `costs_clean.csv` — simulated product cost structure
* `logistics_clean.csv` — delivery and RTO tracking

---

## 2. Database Setup

A PostgreSQL database named:

```
d2c_project
```

was created using pgAdmin 4.

Tables were created manually using structured SQL schemas to ensure proper datatype control and relational integrity.

---

## 3. Data Import Process

Each CSV file was imported into PostgreSQL using:

* Format: CSV
* Header: TRUE
* Encoding: UTF-8
* Delimiter: Comma

Import was performed via pgAdmin’s Import/Export tool to ensure schema alignment.

Post-import validation queries were executed to verify:

* Row counts match CSV files
* No primary key violations
* No null leakage in critical fields

---

## 4. Data Normalization & Integrity Checks

### Order-Level Validation

* Verified `total_price = quantity × unit_price`
* Confirmed no duplicate `order_id`
* Filtered revenue calculations to `order_status = 'Completed'`

### Marketing Data Validation

* Recalculated CTR, CPC, ROAS, and CPA
* Validated aggregate spend and revenue

---

## 5. Marketing Spend Normalization

The ads dataset was significantly larger in scale than the transactional dataset.

To ensure modeling consistency:

A scaling factor was applied:

[
Scaling\ Factor = \frac{Total\ Order\ Revenue}{Ads\ Reported\ Revenue}
]

This adjustment ensured that:

* Marketing spend aligned proportionally with actual transactional revenue
* CM2 calculations reflected realistic business scale
* Cross-dataset inconsistencies were resolved

---

## 6. RTO Adjustment Logic

To simulate operational risk:

* 12% RTO rate was introduced
* Revenue for RTO orders was set to zero
* Product, shipping, and packaging costs were retained

This allowed calculation of:

* RTO-adjusted CM1
* RTO-adjusted CM2

---

## 7. Modeling Approach

Profitability was evaluated at three levels:

1. CM1 — Contribution after product and logistics cost
2. CM2 — Contribution after marketing allocation
3. RTO-adjusted CM2 — Realistic profitability including delivery failures

