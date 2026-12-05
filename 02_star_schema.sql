-- Step 8: star schema (schema "star"), built from the clean view and raw dimension tables
DROP SCHEMA IF EXISTS star CASCADE;
CREATE SCHEMA star;

-- Dimension: employee (delivery staff only)
CREATE TABLE star.dim_employee AS
SELECT
  "EmployeeNumber"            AS employee_key,
  "Age"                       AS age,
  "Department"                AS department,
  "JobRole"                   AS job_role,
  "JobLevel"                  AS job_level,
  "MonthlyIncome"             AS monthly_income,
  "OverTime"                  AS overtime,
  "YearsAtCompany"            AS years_at_company,
  CASE WHEN "YearsAtCompany" < 2  THEN '0-1 yrs'
       WHEN "YearsAtCompany" < 5  THEN '2-4 yrs'
       WHEN "YearsAtCompany" < 10 THEN '5-9 yrs'
       ELSE '10+ yrs' END     AS tenure_band,
  "YearsSinceLastPromotion"   AS years_since_promotion,
  "JobSatisfaction"           AS job_satisfaction,
  ("Attrition" = 'Yes')       AS left_company
FROM raw.employees
WHERE "Department" = 'Research & Development';
ALTER TABLE star.dim_employee ADD PRIMARY KEY (employee_key);

-- Dimension: client
CREATE TABLE star.dim_client AS
SELECT client_id AS client_key, client_name, industry, region
FROM raw.clients;
ALTER TABLE star.dim_client ADD PRIMARY KEY (client_key);

-- Dimension: project
CREATE TABLE star.dim_project AS
SELECT project_id AS project_key, client_id AS client_key,
       project_type, billing_model, rate_multiplier
FROM raw.projects;
ALTER TABLE star.dim_project ADD PRIMARY KEY (project_key);

-- Dimension: date (one row per month)
CREATE TABLE star.dim_date AS
SELECT d::date                             AS date_key,
       EXTRACT(YEAR FROM d)::int           AS year,
       EXTRACT(QUARTER FROM d)::int        AS quarter,
       EXTRACT(MONTH FROM d)::int          AS month_num,
       TO_CHAR(d, 'Mon YYYY')              AS month_label
FROM generate_series('2024-12-01'::date, '2026-11-01'::date, interval '1 month') AS d;
ALTER TABLE star.dim_date ADD PRIMARY KEY (date_key);

-- Fact: one row per employee per month
CREATE TABLE star.fact_project_month AS
SELECT
  employee_number                                  AS employee_key,
  project_id                                       AS project_key,
  TO_DATE(month || '-01', 'YYYY-MM-DD')            AS date_key,
  billable_hours::numeric                          AS billable_hours,
  bench_hours::numeric                             AS bench_hours,
  revenue::numeric                                 AS revenue,
  cost::numeric                                    AS cost,
  (revenue - cost)::numeric                        AS margin
FROM clean.project_month_fact;

ALTER TABLE star.fact_project_month
  ADD FOREIGN KEY (employee_key) REFERENCES star.dim_employee(employee_key),
  ADD FOREIGN KEY (project_key)  REFERENCES star.dim_project(project_key),
  ADD FOREIGN KEY (date_key)     REFERENCES star.dim_date(date_key);

CREATE INDEX ON star.fact_project_month (employee_key);
CREATE INDEX ON star.fact_project_month (project_key);
CREATE INDEX ON star.fact_project_month (date_key);

-- Sanity check
SELECT 'fact' AS tbl, COUNT(*) FROM star.fact_project_month
UNION ALL SELECT 'dim_employee', COUNT(*) FROM star.dim_employee
UNION ALL SELECT 'dim_client',   COUNT(*) FROM star.dim_client
UNION ALL SELECT 'dim_project',  COUNT(*) FROM star.dim_project
UNION ALL SELECT 'dim_date',     COUNT(*) FROM star.dim_date;
