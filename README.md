# Export Performance & EPCG Compliance Analytics (SQL)

## 📌 Project Overview
An end-to-end **SQL & Power BI** analytics project focused on **Export Performance** and **EPCG (Export Promotion Capital Goods) Compliance**. Using 3 raw CSV datasets, this project builds a relational SQL database, cleans and transforms operational records, creates analytical views for key export and Export Obligation (EO) metrics, and connects directly to a live Power BI dashboard.

> 🔗 **Companion Power BI Repository:** View the 5 Excel-based Power BI dashboards in [Export-Performance-Compliance-PowerBI](https://github.com/Pooja-Parthasarathy/Export-Performance-Compliance-PowerBI).

---

## 📂 Repository Structure
```text
├── data/             # 3 raw CSV source datasets
├── sql/              # SQL scripts (schema setup, data cleaning, views & KPI queries)
├── dashboard/        # SQL-connected Power BI (.pbix) dashboard
├── Screenshots/      # Preview screenshots of the SQL-connected dashboard / query results
└── README.md
```
*(Update the folder names above if yours are named slightly differently, e.g., `CSV/`, `SQL/`, `PowerBI/`)*

---

## 📊 Source Datasets (3 CSV Files)

| File Name | Description |
| :--- | :--- |
| `[file_1.csv]` | [e.g., Export shipment transactions, invoice values & destination countries] |
| `[file_2.csv]` | [e.g., EPCG license details, duty saved & Export Obligation (EO) targets] |
| `[file_3.csv]` | [e.g., Product, buyer, or logistics/compliance reference records] |

---

## 🛠️ Tools & SQL Concepts Used
* **Database / SQL Dialect:** `[MySQL / PostgreSQL / SQL Server (SSMS)]`
* **BI Integration:** Microsoft Power BI Desktop (connected directly to SQL)
* **SQL Techniques:**
  * Relational Schema Design (`CREATE DATABASE`, `CREATE TABLE`, Primary/Foreign Keys)
  * Multi-table `JOIN`s & Subqueries
  * Common Table Expressions (`CTE`s)
  * Window Functions (`RANK()`, `DENSE_RANK()`, `ROW_NUMBER()`, Running Totals)
  * Analytical `VIEW`s for automated Power BI reporting

---

## 🔍 Key Business Questions & KPIs Analyzed
* **Export Performance:** Total export value, shipment volume, and top-performing countries & products.
* **EPCG Obligation Tracking:** Duty saved vs. Export Obligation (EO) achieved and fulfillment %.
* **Compliance & Risk Monitoring:** On-track vs. at-risk licenses, pending obligations, and approaching deadlines.
* **Operational Efficiency:** Shipment lead times and delivery performance across routes/categories.

---

## 📈 SQL-Connected Power BI Dashboard
The SQL tables and views feed directly into the Power BI dashboard stored in this repository for real-time KPI tracking and filtering.

*(Uncomment below once you upload a screenshot and match the exact folder/filename)*
<!-- ![SQL Connected Dashboard](Screenshots/sql_dashboard.png) -->

---

## 🚀 How to Run This Project
1. Open **[MySQL Workbench / pgAdmin / SSMS]** and create a database (e.g., `epcg_export_analytics`).
2. Import the **3 CSV files** from the CSV/data folder into their corresponding tables.
3. Run the `.sql` script(s) inside the SQL folder to create analytical views and view KPI results.
4. Open the SQL-connected `.pbix` file in Power BI Desktop and update the server/database connection settings to refresh the dashboard.
