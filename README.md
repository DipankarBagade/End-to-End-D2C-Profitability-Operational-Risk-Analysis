# D2C Profitability, Marketing Efficiency & RTO Impact Analysis (SQL + Power BI)

## 📌 Project Overview

This project presents an end-to-end profitability analysis of a Direct-to-Consumer (D2C) business by integrating sales, marketing, cost, and logistics data within a unified analytical framework.

The objective was to evaluate:

* Contribution margins (CM1 & CM2)
* Marketing efficiency and spend normalization
* Operational leakage through Return-to-Origin (RTO)
* True business profitability under real-world constraints

The analysis combines structured SQL modeling in PostgreSQL with executive dashboard visualization in Power BI.

---

## 🛠 Tech Stack

* **PostgreSQL** — Data modeling and financial analysis
* **SQL** — Contribution and operational logic
* **Power BI** — Executive dashboard design
* **DAX** — Financial metric engineering and normalization

---

## 📊 Business Metrics Modeled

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

## 🔍 Key Results

| Metric                | Value |
| --------------------- | ----- |
| Total Revenue         | 1.85M |
| CM1                   | 566K  |
| CM2 (After Marketing) | 188K  |
| RTO Rate              | 12%   |
| RTO-Adjusted CM2      | -24K  |

---

## 🚨 Critical Insight

Although the business demonstrates strong product-level margins (CM1), a 12% RTO rate completely eliminates profitability at the CM2 level.

The analysis reveals that operational efficiency — not marketing scale — is the primary profitability lever.

Reducing delivery failure by even a small margin would restore positive contribution.

---

## 🧠 Analytical Approach

1. Built relational schema across orders, costs, ads, and logistics tables.
2. Validated revenue consistency and cross-dataset alignment.
3. Identified scale mismatch between ads revenue and transactional revenue.
4. Applied marketing spend normalization using scaling factor.
5. Calculated CM1 and CM2 contribution margins.
6. Modeled RTO-adjusted profitability using conditional revenue logic.
7. Delivered executive-ready Power BI dashboard.

---

## 📁 Project Structure

```
d2c_project/
│
├── data_raw/
├── sql/
├── dashboard/
│   └── d2c_profitability_dashboard.pbix
├── insights/
├── data_loading_instructions.md
└── README.md
```

---


## 💡 What This Project Demonstrates

* Cross-dataset reconciliation
* Contribution margin modeling (CM1 / CM2)
* Marketing normalization logic
* Operational sensitivity analysis
* Executive-level KPI storytelling
* End-to-end analytics workflow

---

## 🎯 Business Recommendation

Prioritize reduction in RTO rate before scaling marketing spend.
Operational improvements offer the highest leverage for restoring sustainable profitability.

