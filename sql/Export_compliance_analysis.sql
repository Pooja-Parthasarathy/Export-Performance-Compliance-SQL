-- Export Performance and Export Obligation (EO) Compliance  (MySQL 8)


-- 1. CREATE DATABASE
CREATE DATABASE export_project_final;
USE export_project_final;
-- 2. CREATE TABLES
CREATE TABLE company_master (
    company_id        VARCHAR(20)  PRIMARY KEY,
    company_name      VARCHAR(150) NOT NULL,
    industry          VARCHAR(100) NOT NULL,
    state             VARCHAR(100) NOT NULL,
    registration_date DATE         NOT NULL,
    epcg_license_no   VARCHAR(30)  NOT NULL UNIQUE,
    license_status    VARCHAR(20)  NOT NULL
);

CREATE TABLE eo_obligations (
    eo_id           VARCHAR(20) PRIMARY KEY,
    company_id      VARCHAR(20) NOT NULL,
    epcg_license_no VARCHAR(30) NOT NULL,
    import_date     DATE        NOT NULL,
    duty_saved      BIGINT      NOT NULL,
    eo_required     BIGINT      NOT NULL,
    eo_completed    BIGINT      NOT NULL,
    eo_pending      BIGINT      NOT NULL,
    eo_deadline     DATE        NOT NULL,
    eo_status       VARCHAR(20) NOT NULL,
    FOREIGN KEY (company_id) REFERENCES company_master (company_id)
);

CREATE TABLE export_transactions (
    transaction_id      VARCHAR(20)  PRIMARY KEY,
    eo_id               VARCHAR(20)  NOT NULL,
    company_id          VARCHAR(20)  NOT NULL,
    export_date         DATE         NOT NULL,
    shipping_bill_no    VARCHAR(40)  NOT NULL UNIQUE,
    destination_country VARCHAR(100) NOT NULL,
    product_category    VARCHAR(100) NOT NULL,
    export_value_inr    BIGINT       NOT NULL,
    shipment_status     VARCHAR(20)  NOT NULL,
    FOREIGN KEY (eo_id) REFERENCES eo_obligations (eo_id),
    FOREIGN KEY (company_id) REFERENCES company_master (company_id)
);

-- 3. STAGING TABLES (dates are kept as text for importing)
CREATE TABLE stg_company (
    company_id VARCHAR(20), company_name VARCHAR(150), industry VARCHAR(100),
    state VARCHAR(100), registration_date VARCHAR(20),
    epcg_license_no VARCHAR(30), license_status VARCHAR(20)
);

CREATE TABLE stg_eo (
    eo_id VARCHAR(20), company_id VARCHAR(20), epcg_license_no VARCHAR(30),
    import_date VARCHAR(20), duty_saved BIGINT, eo_required BIGINT,
    eo_completed BIGINT, eo_pending BIGINT, eo_deadline VARCHAR(20),
    eo_status VARCHAR(20)
);

CREATE TABLE stg_tx (
    transaction_id VARCHAR(20), eo_id VARCHAR(20), company_id VARCHAR(20),
    export_date VARCHAR(20), shipping_bill_no VARCHAR(40),
    destination_country VARCHAR(100), product_category VARCHAR(100),
    export_value_inr BIGINT, shipment_status VARCHAR(20)
);

-- STOP: run everything above first.
-- Then use Table Data Import Wizard > Use existing table:
--   Company_Master.csv       into stg_company
--   EO_Obligations.csv       into stg_eo
--   Export_Transactions.csv  into stg_tx
-- After all three imports, run everything below.

-- CONVERT THE DATES AND FILL THE FINAL TABLES
INSERT INTO company_master
SELECT company_id, company_name, industry, state,
       STR_TO_DATE(registration_date, '%d/%m/%Y'),
       epcg_license_no, license_status
FROM stg_company;

INSERT INTO eo_obligations
SELECT eo_id, company_id, epcg_license_no,
       STR_TO_DATE(import_date, '%d/%m/%Y'),
       duty_saved, eo_required, eo_completed, eo_pending,
       STR_TO_DATE(eo_deadline, '%d/%m/%Y'),
       eo_status
FROM stg_eo;

INSERT INTO export_transactions
SELECT transaction_id, eo_id, company_id,
       STR_TO_DATE(export_date, '%d/%m/%Y'),
       shipping_bill_no, destination_country, product_category,
       export_value_inr, shipment_status
FROM stg_tx;

-- 4. DATA CHECKS
-- Row counts: expect 500, 1000 and 1500
SELECT COUNT(*) AS companies FROM company_master;
SELECT COUNT(*) AS obligations FROM eo_obligations;
SELECT COUNT(*) AS transactions FROM export_transactions;

-- Required should equal completed plus pending
SELECT COUNT(*) AS calculation_errors
FROM eo_obligations
WHERE eo_required <> eo_completed + eo_pending;

-- Shipments dated before import or after the deadline
SELECT COUNT(*) AS date_problems
FROM export_transactions AS t
JOIN eo_obligations AS e ON t.eo_id = e.eo_id
WHERE t.export_date < e.import_date
   OR t.export_date > e.eo_deadline;

-- EO_Completed should match the shipments linked to each obligation
SELECT COUNT(*) AS completed_mismatches
FROM (
    SELECT e.eo_id
    FROM eo_obligations AS e
    LEFT JOIN export_transactions AS t ON e.eo_id = t.eo_id
    GROUP BY e.eo_id, e.eo_completed
    HAVING e.eo_completed <> COALESCE(SUM(t.export_value_inr), 0)
) AS mismatches;

-- 5. BUSINESS QUESTIONS

-- Q1. What is the total export value?
SELECT COUNT(*) AS total_shipments,
       SUM(export_value_inr) AS total_export_value
FROM export_transactions;

-- Q2. Who are the top 10 exporters?
SELECT c.company_id, c.company_name,
       SUM(t.export_value_inr) AS total_export_value
FROM company_master AS c
JOIN export_transactions AS t ON c.company_id = t.company_id
GROUP BY c.company_id, c.company_name
ORDER BY total_export_value DESC
LIMIT 10;

-- Q3. Which countries do we export to the most?
SELECT destination_country,
       COUNT(*) AS shipments,
       SUM(export_value_inr) AS total_export_value
FROM export_transactions
GROUP BY destination_country
ORDER BY total_export_value DESC;

-- Q4. Which product categories earn the most?
SELECT product_category,
       SUM(export_value_inr) AS total_export_value
FROM export_transactions
GROUP BY product_category
ORDER BY total_export_value DESC;

-- Q5. How have exports changed year by year?
WITH yearly AS (
    SELECT YEAR(export_date) AS export_year,
           COUNT(*) AS shipments,
           SUM(export_value_inr) AS total_export_value
    FROM export_transactions
    GROUP BY YEAR(export_date)
)
SELECT export_year, shipments, total_export_value,
       ROUND(100 * (total_export_value - LAG(total_export_value) OVER (ORDER BY export_year))
             / LAG(total_export_value) OVER (ORDER BY export_year), 1) AS yoy_growth_pct
FROM yearly
ORDER BY export_year;

-- Q6. Which obligations are overdue?
SELECT c.company_id, c.company_name, c.license_status,
       e.eo_id, e.eo_pending, e.eo_deadline
FROM company_master AS c
JOIN eo_obligations AS e ON c.company_id = e.company_id
WHERE e.eo_pending > 0
  AND e.eo_deadline < CURDATE()
ORDER BY e.eo_pending DESC;

-- Q7. How many obligations are completed, overdue or still open?
SELECT CASE
           WHEN eo_pending = 0 THEN 'Completed'
           WHEN eo_deadline < CURDATE() THEN 'Overdue'
           ELSE 'Open'
       END AS eo_category,
       COUNT(*) AS obligations,
       SUM(eo_pending) AS pending_value
FROM eo_obligations
GROUP BY eo_category;

-- Q8. Pending obligation, completion % and duty at risk by industry
-- Completion % uses the reported EO_Completed figure.
-- Duty at risk = duty saved on overdue obligations (simplified).
SELECT c.industry,
       SUM(e.eo_pending) AS pending_value,
       ROUND(100 * SUM(e.eo_completed) / SUM(e.eo_required), 1) AS completion_pct,
       SUM(CASE WHEN e.eo_pending > 0 AND e.eo_deadline < CURDATE()
                THEN e.duty_saved ELSE 0 END) AS duty_at_risk
FROM company_master AS c
JOIN eo_obligations AS e ON c.company_id = e.company_id
GROUP BY c.industry
ORDER BY pending_value DESC;

-- Q9. Rank industries by export value (CTE and window function)
WITH industry_exports AS (
    SELECT c.industry, SUM(t.export_value_inr) AS total_export_value
    FROM company_master AS c
    JOIN export_transactions AS t ON c.company_id = t.company_id
    GROUP BY c.industry
)
SELECT industry, total_export_value,
       RANK() OVER (ORDER BY total_export_value DESC) AS industry_rank
FROM industry_exports;