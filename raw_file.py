import pandas as pd
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

url = URL.create(
    "postgresql+psycopg2",
    username="postgres",
    password="YOUR_PASSWORD",
    host="localhost",
    port=5432,
    database="delivery_analytics",
)
engine = create_engine(url)

with engine.begin() as conn:
    conn.execute(text("CREATE SCHEMA IF NOT EXISTS raw"))

files = {
    "employees": "data/raw/employees_raw.csv",
    "clients": "data/raw/clients.csv",
    "projects": "data/raw/projects.csv",
    "project_month_fact": "data/raw/project_month_fact.csv",
}

for table, path in files.items():
    df = pd.read_csv(path)
    df.to_sql(table, engine, schema="raw", if_exists="replace", index=False)
    print(f"Loaded raw.{table}: {len(df)} rows")