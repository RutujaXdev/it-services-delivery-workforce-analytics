import pandas as pd
from scipy import stats
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

url = URL.create("postgresql+psycopg2", username="postgres", password="YOUR_PASSWORD",
                 host="localhost", port=5432, database="delivery_analytics")
engine = create_engine(url)

emp = pd.read_sql("SELECT * FROM star.dim_employee", engine)
emp["promotion_gap"] = emp.years_since_promotion.apply(lambda x: "4+ yrs" if x >= 4 else "0-3 yrs")

print("=== Chi-square tests: is attrition linked to each factor? ===")
for col in ["overtime", "tenure_band", "promotion_gap"]:
    table = pd.crosstab(emp[col], emp.left_company)
    chi2, p, dof, _ = stats.chi2_contingency(table)
    rates = (emp.groupby(col).left_company.mean() * 100).round(1).to_dict()
    verdict = "SIGNIFICANT (p < 0.05)" if p < 0.05 else "not significant"
    print(f"{col}: attrition % by group {rates} | chi2={chi2:.2f}, p={p:.4f} -> {verdict}")

print("\n=== Do leavers sit on the bench before leaving? (paired t-test) ===")
sql = """
WITH r AS (
  SELECT f.employee_key, f.billable_hours, f.bench_hours,
         ROW_NUMBER() OVER (PARTITION BY f.employee_key ORDER BY f.date_key DESC) AS rn
  FROM star.fact_project_month f
  JOIN star.dim_employee e USING (employee_key)
  WHERE e.left_company
)
SELECT employee_key,
  SUM(billable_hours) FILTER (WHERE rn <= 4) / NULLIF(SUM(billable_hours + bench_hours) FILTER (WHERE rn <= 4), 0) AS util_last4,
  SUM(billable_hours) FILTER (WHERE rn > 4)  / NULLIF(SUM(billable_hours + bench_hours) FILTER (WHERE rn > 4), 0)  AS util_earlier
FROM r GROUP BY employee_key
"""
d = pd.read_sql(sql, engine).dropna().astype(float)
t, p = stats.ttest_rel(d.util_last4, d.util_earlier)
print(f"Leavers n={len(d)} | utilization last 4 months {d.util_last4.mean()*100:.1f}% vs earlier {d.util_earlier.mean()*100:.1f}% "
      f"| t={t:.2f}, p={p:.4g} -> {'SIGNIFICANT' if p < 0.05 else 'not significant'}")