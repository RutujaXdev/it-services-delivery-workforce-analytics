-- Step 9: analysis queries. Run each one separately (highlight it, press F5).

-- Q1. Monthly utilization and bench time
SELECT d.month_label, d.date_key,
       ROUND(SUM(f.billable_hours)::numeric / SUM(f.billable_hours + f.bench_hours) * 100, 1) AS utilization_pct,
       ROUND(SUM(f.bench_hours)::numeric, 0)                                                   AS bench_hours
FROM star.fact_project_month f
JOIN star.dim_date d USING (date_key)
GROUP BY d.month_label, d.date_key
ORDER BY d.date_key;

-- Q2. Revenue, cost and margin % by client
SELECT c.client_name, c.industry, c.region,
       ROUND(SUM(f.revenue)::numeric, 0)                          AS revenue,
       ROUND(SUM(f.margin)::numeric, 0)                           AS margin,
       ROUND(SUM(f.margin)::numeric / SUM(f.revenue) * 100, 1)    AS margin_pct
FROM star.fact_project_month f
JOIN star.dim_project p USING (project_key)
JOIN star.dim_client  c USING (client_key)
GROUP BY c.client_name, c.industry, c.region
ORDER BY revenue DESC;

-- Q3. Margin % by project type and billing model
SELECT p.project_type, p.billing_model,
       ROUND(SUM(f.revenue)::numeric, 0)                          AS revenue,
       ROUND(SUM(f.margin)::numeric / SUM(f.revenue) * 100, 1)    AS margin_pct
FROM star.fact_project_month f
JOIN star.dim_project p USING (project_key)
GROUP BY p.project_type, p.billing_model
ORDER BY margin_pct DESC;

-- Q4. Project ranking by margin within each project type (window function)
WITH proj AS (
  SELECT p.project_key, p.project_type,
         SUM(f.revenue) AS revenue, SUM(f.margin) AS margin
  FROM star.fact_project_month f
  JOIN star.dim_project p USING (project_key)
  GROUP BY p.project_key, p.project_type
)
SELECT project_key, project_type,
       ROUND(revenue::numeric, 0) AS revenue,
       ROUND(margin::numeric / revenue * 100, 1) AS margin_pct,
       RANK() OVER (PARTITION BY project_type ORDER BY margin / revenue DESC) AS rank_in_type
FROM proj
ORDER BY project_type, rank_in_type;

-- Q5. Month-over-month revenue change (LAG)
WITH m AS (
  SELECT date_key, SUM(revenue) AS revenue
  FROM star.fact_project_month
  GROUP BY date_key
)
SELECT date_key,
       ROUND(revenue::numeric, 0) AS revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY date_key))::numeric
             / LAG(revenue) OVER (ORDER BY date_key) * 100, 1) AS mom_change_pct
FROM m
ORDER BY date_key;

-- Q6. Running (cumulative) revenue
WITH m AS (
  SELECT date_key, SUM(revenue) AS revenue
  FROM star.fact_project_month
  GROUP BY date_key
)
SELECT date_key,
       ROUND(revenue::numeric, 0) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY date_key)::numeric, 0) AS cumulative_revenue
FROM m
ORDER BY date_key;

-- Q7. Attrition rate by tenure band, overtime and promotion gap
SELECT tenure_band,
       COUNT(*) AS employees,
       ROUND(AVG(left_company::int) * 100, 1) AS attrition_pct
FROM star.dim_employee
GROUP BY tenure_band
ORDER BY attrition_pct DESC;

SELECT overtime,
       COUNT(*) AS employees,
       ROUND(AVG(left_company::int) * 100, 1) AS attrition_pct
FROM star.dim_employee
GROUP BY overtime;

SELECT CASE WHEN years_since_promotion >= 4 THEN '4+ yrs since promotion'
            ELSE '0-3 yrs since promotion' END AS promotion_gap,
       COUNT(*) AS employees,
       ROUND(AVG(left_company::int) * 100, 1) AS attrition_pct
FROM star.dim_employee
GROUP BY 1;

-- Q8. Do leavers sit on the bench before they leave? (last 4 months vs earlier months)
WITH ranked AS (
  SELECT f.*, e.left_company,
         ROW_NUMBER() OVER (PARTITION BY f.employee_key ORDER BY f.date_key DESC) AS months_before_exit
  FROM star.fact_project_month f
  JOIN star.dim_employee e USING (employee_key)
)
SELECT CASE WHEN NOT left_company THEN 'Stayers (all months)'
            WHEN months_before_exit <= 4 THEN 'Leavers: last 4 months'
            ELSE 'Leavers: earlier months' END AS group_label,
       ROUND(SUM(billable_hours)::numeric / SUM(billable_hours + bench_hours) * 100, 1) AS utilization_pct
FROM ranked
GROUP BY 1
ORDER BY 1;

-- Q9. Client concentration: share of revenue and cumulative share
WITH c AS (
  SELECT cl.client_name, SUM(f.revenue) AS revenue
  FROM star.fact_project_month f
  JOIN star.dim_project p USING (project_key)
  JOIN star.dim_client cl USING (client_key)
  GROUP BY cl.client_name
)
SELECT client_name,
       ROUND(revenue::numeric, 0) AS revenue,
       ROUND(revenue / SUM(revenue) OVER () * 100, 1) AS share_pct,
       ROUND(SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER () * 100, 1) AS cumulative_share_pct
FROM c
ORDER BY revenue DESC;
