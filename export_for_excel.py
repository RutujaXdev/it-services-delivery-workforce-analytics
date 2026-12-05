import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

url = URL.create("postgresql+psycopg2", username="postgres", password="YOUR_PASSWORD",
                 host="localhost", port=5432, database="delivery_analytics")
engine = create_engine(url)

for t in ["fact_project_month", "dim_employee", "dim_project", "dim_client", "dim_date"]:
    df = pd.read_sql(f"SELECT * FROM star.{t}", engine)
    if "left_company" in df.columns:
        df["left_company"] = df["left_company"].astype(int)   # 1 = left, 0 = stayed
    df.to_csv(f"excel/{t}.csv", index=False)
    print(t, len(df))