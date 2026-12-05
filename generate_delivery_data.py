"""
Generates SYNTHETIC delivery data (clients, projects, monthly billing) linked to the
real IBM HR Analytics Attrition dataset. Say clearly in your README that delivery data is synthetic.

Input : data/raw/WA_Fn-UseC_-HR-Employee-Attrition.csv   (download from Kaggle)
Output: data/raw/clients.csv, projects.csv, project_month_fact.csv, employees_raw.csv
Run   : python generate_delivery_data.py
"""
import numpy as np, pandas as pd
rng = np.random.default_rng(42)

emp = pd.read_csv("data/raw/WA_Fn-UseC_-HR-Employee-Attrition.csv")
emp = emp[["EmployeeNumber","Age","Department","JobRole","JobLevel","MonthlyIncome",
           "OverTime","YearsAtCompany","YearsSinceLastPromotion","JobSatisfaction","Attrition"]]
emp.to_csv("data/raw/employees_raw.csv", index=False)

# ---- clients ----
names = ["Northwind Retail","Contoso Bank","Fabrikam Health","Tailspin Telecom","Globex Insurance",
         "Initech Logistics","Umbrella Pharma","Stark Energy","Wayne Manufacturing","Hooli Media",
         "Acme Airlines","Vandelay Imports"]
inds = ["Retail","BFSI","Healthcare","Telecom","BFSI","Logistics","Healthcare","Energy","Manufacturing","Media","Travel","Retail"]
regions = rng.choice(["North America","UK","Europe","APAC"], len(names))
clients = pd.DataFrame({"client_id": range(1,len(names)+1),"client_name":names,"industry":inds,"region":regions})
clients.to_csv("data/raw/clients.csv", index=False)

# ---- projects ----
months = pd.period_range("2024-12","2026-11",freq="M")
n_proj = 40
projects = pd.DataFrame({
    "project_id": range(1,n_proj+1),
    "client_id": rng.integers(1,len(names)+1,n_proj),
    "project_type": rng.choice(["Data Engineering","App Development","Cloud Migration","QA & Testing","Analytics"],n_proj),
    "billing_model": rng.choice(["Time & Material","Fixed Price"],n_proj,p=[.6,.4]),
    "rate_multiplier": np.round(rng.uniform(1.15,2.1,n_proj),2),   # bill rate vs cost rate
})
projects.to_csv("data/raw/projects.csv", index=False)

# ---- delivery staff = R&D department; each gets a project, exit month if attrited ----
staff = emp[emp.Department=="Research & Development"].copy()
staff["project_id"] = rng.integers(1,n_proj+1,len(staff))
staff["cost_rate_hr"] = staff.MonthlyIncome*1.3/160
staff["exit_idx"] = np.where(staff.Attrition=="Yes", rng.integers(6,len(months),len(staff)), 999)

rows=[]
for _,e in staff.iterrows():
    mult = projects.loc[projects.project_id==e.project_id,"rate_multiplier"].iat[0]
    for i,m in enumerate(months):
        if i>=e.exit_idx: break
        months_to_exit = e.exit_idx - i
        base = rng.normal(0.80,0.08)
        if e.Attrition=="Yes" and months_to_exit<=4: base -= 0.25      # planted signal: bench time before exit
        if e.OverTime=="Yes": base += 0.05
        util = float(np.clip(base,0.05,1.0))
        billable = round(160*util,1)
        rows.append((e.EmployeeNumber,e.project_id,str(m),billable,160-billable,
                     round(billable*e.cost_rate_hr*mult,2), round(160*e.cost_rate_hr,2)))
fact = pd.DataFrame(rows,columns=["employee_number","project_id","month","billable_hours",
                                  "bench_hours","revenue","cost"])
# a few planted bad records for your validation step
bad = fact.sample(15,random_state=1).index
fact.loc[bad[:5],"billable_hours"] = -10
fact.loc[bad[5:10],"revenue"] = np.nan
fact = pd.concat([fact, fact.iloc[bad[10:]]])          # duplicates
fact.to_csv("data/raw/project_month_fact.csv", index=False)
print(len(fact),"fact rows written;", staff.shape[0],"delivery staff")