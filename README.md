# Export Performance & EPCG Compliance Analytics (SQL)

## 📌 Project Overview
An end-to-end **SQL & Power BI** analytics project focused on **Export Performance** and **EPCG (Export Promotion Capital Goods) Compliance**. Using 3 raw CSV datasets, this project builds a relational SQL database, cleans and transforms operational records, creates analytical views for key export and Export Obligation (EO) metrics, and connects directly to a live Power BI dashboard.

> 🔗 **Related Repository:** Explore the Power BI dashboards on this topic in [Export-Performance-Compliance-PowerBI](https://github.com/Pooja-Parthasarathy/Export-Performance-Compliance-PowerBI).

---

## 📂 Repository Structure
```text
├── data/             # 3 raw CSV source datasets
├── sql/              # SQL scripts (schema setup, data cleaning, views & KPI queries)
├── dashboard/        # SQL-connected Power BI (.pbix) dashboard
├── Screenshots/      # Preview screenshots of the SQL-connected dashboard / query results
└── README.md
```
---

## 📊 Source Datasets (3 CSV Files)

| File Name | Records | Description & Key Columns |
| :--- | :--- | :--- |
| **`Company_Master.csv`** | 500 rows | Exporting company profiles (`Company_ID`, `Company_Name`, `Industry`, `State`, `Registration_Date`, `EPCG_License_No`, `License_Status` – Active/Expired/Closed) |
| **`EO_Obligations.csv`** | 1,000 rows | EPCG license & obligation tracking (`EO_ID`, `Company_ID`, `EPCG_License_No`, `Import_Date`, `Duty_Saved`, `EO_Required`, `EO_Completed`, `EO_Pending`, `EO_Deadline`, `EO_Status` – Completed/Pending) |
| **`Export_Transactions.csv`** | 1,500 rows | Export shipment records (`Transaction_ID`, `EO_ID`, `Company_ID`, `Export_Date`, `Shipping_Bill_No`, `Destination_Country`, `Product_Category`, `Export_Value_INR`, `Shipment_Status`) |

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

<img width="1360" height="734" alt="Export Overview" src="https://github.com/user-attachments/assets/0865a04a-1856-4d33-bcb9-30615d906b03" />

---

## 🚀 How to Run This Project
1. Open **[MySQL Workbench / pgAdmin / SSMS]** and create a database (e.g., `epcg_export_analytics`).
2. Import the **3 CSV files** from the CSV/data folder into their corresponding tables.
3. Run the `.sql` script(s) inside the SQL folder to create analytical views and view KPI results.
4. Open the SQL-connected `.pbix` file in Power BI Desktop and update the server/database connection settings to refresh the dashboard.
