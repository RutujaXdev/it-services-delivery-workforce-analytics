-- Step 7: data-quality check and clean view (raw tables stay untouched)
SELECT
  COUNT(*)                                                        AS total_rows,
  COUNT(*) - COUNT(DISTINCT (employee_number, project_id, month)) AS duplicate_rows,
  COUNT(*) FILTER (WHERE billable_hours < 0)                      AS negative_hours,
  COUNT(*) FILTER (WHERE revenue IS NULL)                         AS missing_revenue
FROM raw.project_month_fact;

CREATE SCHEMA IF NOT EXISTS clean;

CREATE OR REPLACE VIEW clean.project_month_fact AS
SELECT DISTINCT
  employee_number, project_id, month,
  billable_hours, bench_hours, revenue, cost
FROM raw.project_month_fact
WHERE billable_hours >= 0
  AND revenue IS NOT NULL;

SELECT COUNT(*) AS clean_rows FROM clean.project_month_fact;
