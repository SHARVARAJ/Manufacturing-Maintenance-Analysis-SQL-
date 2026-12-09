# Manufacturing Maintenance Analysis (SQL)

An end-to-end SQL analysis of machine sensor data to understand **why machines fail** and which products, operating conditions, and tool-wear levels carry the highest risk.

**Tools:** MySQL | **Skills:** Aggregations, CASE logic, Subqueries, CTEs, Window Functions, Joins

---

## Project Goal

Identify failure patterns in manufacturing machine data and turn them into simple risk indicators that a maintenance team could act on.

Key questions answered:
- What is the overall failure rate?
- Which product type (Low / Medium / High quality) fails the most?
- Which failure types are most common?
- How do temperature, speed, torque, and tool wear differ between failed and normal records?
- At what tool-wear level does failure risk rise?
- Which records should be flagged as high risk?

---

## Dataset

- **Table:** `machine_data` in the `manufacturing_maintenance` database
- **Source:** *(add dataset name and link, e.g. Kaggle)*
- **Records:** *(add row count)*

| Column | Description |
|---|---|
| `udi` | Unique record ID |
| `product_id` | Product identifier |
| `product_type` | Product quality category (L / M / H) |
| `air_temperature_k` | Air temperature in Kelvin |
| `process_temperature_k` | Process temperature in Kelvin |
| `rotational_speed_rpm` | Rotational speed |
| `torque_nm` | Torque in Nm |
| `tool_wear_min` | Tool wear in minutes |
| `target` | 1 = failure, 0 = normal |
| `failure_type` | Type of failure (or no failure) |

A small lookup table, `product_types`, is created in the script to support the join analysis.

---

## What the Queries Cover

| Section | Analysis | SQL Concepts |
|---|---|---|
| Data overview | Total, failed, and normal record counts; product and failure type distribution | `COUNT`, `GROUP BY`, `ORDER BY` |
| Overall failure analysis | Failure rate (%) overall, by product type, and by failure type | `CASE WHEN`, `SUM`, `ROUND` |
| Product x failure type | Which failure types hit which products | Multi-column `GROUP BY` |
| Operating conditions | Average temperature, RPM, torque, and tool wear for failed vs normal records | `AVG`, `GROUP BY target` |
| Tool wear analysis | Failure rate by wear category (low / medium / high / critical) | `CASE` bucketing |
| High-wear and high-torque records | Filtering extreme records | `WHERE`, `ORDER BY` |
| Risk scoring | Low / medium / high risk label per record, plus top 20 riskiest records | `CASE`, `LIMIT` |
| Subqueries | Records above average tool wear and above average torque | Scalar subqueries |
| CTEs | Product failure analysis in a reusable step | `WITH` |
| Window functions | Rank product types and failure types by risk | `RANK() OVER` |
| Joins | Product names joined to analysis; failure rate by product name | `INNER JOIN` |
| Management summary | One-row KPI summary for reporting | Aggregations |

---

## Key Findings

*(Fill these in from your own query results before publishing.)*

- Overall failure rate: **__%**
- Highest-risk product type: **__** (failure rate **__%**)
- Most common failure type: **__**
- Tool wear: failure rate rises sharply in the **__** wear category
- Failed records show higher/lower **__** than normal records

---

## How to Run

1. Create the database and load the dataset into a table named `machine_data`
   (see `data/` or the dataset link above).
2. Open `manufacturing_maintenance_analysis.sql` in MySQL Workbench.
3. Run the script from top to bottom. Each section is labeled with a comment.

---

## Repository Structure

```
.
├── README.md
├── manufacturing_maintenance_analysis.sql
├── data/              # dataset CSV or link
└── images/            # screenshots of query results
```

---

## Author

**Sharvaraj Kadam** | [LinkedIn](https://linkedin.com/in/sharvarajkadam) | [GitHub](https://github.com/SHARVARAJ)
