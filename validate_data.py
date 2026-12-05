import pandas as pd

fact = pd.read_csv("data/raw/project_month_fact.csv")
emp = pd.read_csv("data/raw/employees_raw.csv")
proj = pd.read_csv("data/raw/projects.csv")
clients = pd.read_csv("data/raw/clients.csv")

print("Rows:", len(fact))
print("\nMissing values per column:\n", fact.isna().sum())
print("\nDuplicate rows:", fact.duplicated().sum())
print("Negative billable hours:", (fact.billable_hours < 0).sum())
print("Billable + bench != 160:",
      ((fact.billable_hours + fact.bench_hours).round(1) != 160).sum())

print("\nEmployees missing from employee table:",
      (~fact.employee_number.isin(emp.EmployeeNumber)).sum())
print("Projects missing from project table:",
      (~fact.project_id.isin(proj.project_id)).sum())
print("Clients missing from client table:",
      (~proj.client_id.isin(clients.client_id)).sum())