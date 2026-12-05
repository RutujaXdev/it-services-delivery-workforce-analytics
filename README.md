# IT Services Delivery & Workforce Analytics

End-to-end analytics project for an IT services company: where is margin being lost, and why are people leaving?

**Tools:** Python (Pandas, NumPy, SciPy, SQLAlchemy), PostgreSQL, SQL, Excel (Power Query, XLOOKUP, pivot tables), Power BI

## Business question
Where are we losing margin and people, and what should delivery leadership do about it?

## Key findings
1. **Overtime and attrition:** staff working overtime left at 27.3% vs 8.6% without overtime, about 3x higher (chi-square, p < 0.001).
2. **First-year staff leave most:** 31.5% attrition for 0-1 years of tenure vs 9-13% for every other group (p < 0.001).
3. **Client concentration:** Hooli Media is 18% of revenue but earns only an 18.4% margin vs 23.35% overall. The top 5 clients are 59% of revenue.
4. **Pricing gap:** Analytics projects earn 33.8% margin on Fixed Price vs 12.3% on Time & Material.
5. **Not a driver:** time since last promotion was not significant (p = 0.25).

## Dashboard
![Executive summary](images/dashboard_page1.png.png)
![Delivery and margin](images/dashboard_page2.png.png)
![Workforce and attrition](images/dashboard_page3.png.png)

The full PDF export is in `dashboard/delivery_dashboard.pdf`. A one-page recommendation memo is in `memo.md`.

## Data
- **Employees:** IBM HR Analytics Employee Attrition dataset (Kaggle), real data. Research & Development staff (961 people) are treated as delivery staff.
- **Delivery data:** clients, projects and monthly billing for 24 months were **generated synthetically** with Python (`generate_delivery_data.py`) and linked to the IBM employees.
- **Planted signals:** the synthetic data includes 15 deliberately bad records (negative hours, missing revenue, duplicates) to test validation, and higher bench time in the last 4 months before an employee leaves. The bench-time result in the analysis is a check that the method detects it, not a real-world finding.

## Pipeline
1. **Generate and validate:** Python creates the data; validation checks find all 15 bad records.
2. **Load:** raw tables go into a `raw` schema in PostgreSQL.
3. **Clean:** a SQL view removes the bad records without touching the raw tables (21,805 rows become 21,790).
4. **Model:** star schema with one fact table and four dimensions (employee, client, project, date).
5. **Analyze:** SQL (CTEs, window functions such as `RANK()` and `LAG()`) and statistical tests in Python.
6. **Report:** Excel workbook with Power Query and pivot tables, and a 3-page Power BI dashboard.

## Repository structure
```
data/raw/        source and generated CSVs
sql/             clean views, star schema, analysis queries
excel/           exported tables and workbook
dashboard/       Power BI file and PDF export
images/          dashboard screenshots
```

## How to run
1. Download the IBM HR Analytics dataset from Kaggle into `data/raw/`.
2. Run `generate_delivery_data.py`, then `load_raw.py` (set your PostgreSQL password).
3. Run the SQL files in `sql/` in order.
4. Run `stats_tests.py` for the statistical tests.

## Limitations
- Delivery data is synthetic, so client and margin figures illustrate the method and are not real company results.
- Chi-square tests show association, not cause.
- The dataset has no hiring, so revenue declines as people leave.
- Some project-type and billing-model groups contain few projects, so those margin gaps may partly reflect chance.
