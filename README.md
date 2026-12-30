# IT Services Delivery and Workforce Analytics

I made this project to answer two questions about an IT services company: where is it losing margin, and why are people leaving?

![Executive summary](DashboardIT1.png)

## The data

Employee data is the IBM HR Attrition dataset from Kaggle. It's a fictional sample created by IBM. I treated the 961 Research & Development staff as the delivery team.

I couldn't find public data for clients, projects and billing, so I generated it with Python. The revenue and margin numbers are not from a real company.

I also added 15 bad records on purpose (negative hours, missing revenue, duplicates) to check that my cleaning step catches them.

## What I did

1. Generated the delivery data and checked it for problems
2. Loaded it into PostgreSQL
3. Removed bad rows using a view, so the raw tables stay as they were
4. Built a star schema with one fact table and four dimensions
5. Used SQL for margin, utilization and client revenue
6. Ran chi-square tests in Python on attrition
7. Built a 3-page Power BI dashboard ([delivery_dashboards.pbix](delivery_dashboards.pbix))

## What I found

- People working overtime left at 27.3%, compared with 8.6% for others.
- Staff with under 2 years at the company left the most (31.5%).
- The biggest client, Hooli Media, brings 18% of revenue but has an 18.4% margin. The overall margin is 23.35%.
- In Analytics projects, Fixed Price showed 33.8% margin and Time & Material 12.3%. This is not a pricing effect: billing model is assigned at random and not used to calculate revenue or cost.
- Time since last promotion didn't make a significant difference.

My suggestions are in [memo.md](memo.md).

![Delivery and margin](DashboardIT.png)
![Workforce and attrition](DashboardIT3.png?raw=true&v=2)
## Things to keep in mind

- A chi-square test shows a link, not the cause.
- Each project has a random rate multiplier, so margin gaps between clients and projects come from the generator.
- I built two patterns into the data: overtime staff get higher utilization, and utilization drops in a leaver's last 4 months.
- Some project groups are small, so their margin gaps could be chance.
- Revenue falls over time because people who leave aren't replaced in my data.

## How to run it

You need Python, PostgreSQL and a database called `delivery_analytics`. Put your password in the scripts where it says `YOUR_PASSWORD`.

Install the libraries with `pip install pandas numpy scipy sqlalchemy psycopg2-binary kagglehub`.

1. `python download_data.py`
2. `python generate_delivery_data.py`
3. `python validate_data.py`
4. `python raw_file.py`
5. Run `01_clean_views.sql`, `02_star_schema.sql` and `03_analysis.sql`
6. `python stats_tests.py`
7. `python export_for_excel.py`
