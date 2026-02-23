# Business Performance & Profitability Analysis

## Executive Summary

This analysis evaluates the profitability structure of a D2C business by integrating sales, marketing, cost, and logistics data within a unified PostgreSQL model.

---

## 1. Revenue Performance

* Total Revenue: **1,846,623**
* Average Order Value (AOV): **751.58**
* Total Orders: 10,000

The revenue structure is consistent and validated through cross-checks between aggregate and derived metrics.

---

## 2. Contribution Analysis

### CM1 (Before Marketing)

* Total CM1: **566,659**
* Indicates healthy product-level margins.

### CM2 (After Marketing, Normalized)

* Total CM2: **188,062**
* Approximate CM2 margin: **~10%**

The business is profitable after accounting for marketing spend when delivery performance is ideal.

---

## 3. Operational Risk: RTO Impact

* RTO Rate: **12.07%**
* Revenue at Risk: **212,428**
* RTO-adjusted CM2: **–24,367**

Despite strong product economics, delivery failure eliminates profitability.

Operational leakage outweighs marketing efficiency.

---

## 4. Key Insight

The business is structurally profitable but highly sensitive to delivery performance.

A 12% RTO rate fully erodes contribution margin.

---

## 5. Strategic Recommendation

Primary Lever: **Reduce RTO Rate**

Rationale:

* Directly restores realized revenue
* Improves CM2 without reducing growth
* Enhances marketing ROI
* High operational leverage impact

Even modest RTO reduction (1–2%) would restore profitability.

---

## 6. Conclusion

This project demonstrates:

* Cross-dataset reconciliation
* Contribution margin modeling
* Marketing normalization
* Operational sensitivity analysis
* Executive-level decision support

The analysis highlights that operational efficiency, not marketing scale, is the dominant profitability driver.

