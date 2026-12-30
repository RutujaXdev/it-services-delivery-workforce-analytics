# Memo: Delivery Performance, Margin and Attrition

**To:** Head of Delivery
**From:** Rutuja Kulkarni, Data Analyst
**Data:** 24 months (Dec 2024 to Nov 2026), 961 delivery staff, 12 clients, 40 projects. Delivery data is synthetic. Employee data is IBM's fictional HR Attrition sample.

## Summary
Revenue was 236.75M at a 23.35% margin and 80.7% utilization. Two things need attention: attrition and client concentration. Pricing by billing model cannot be judged from this data.

## 1. Look at overtime and support newer staff
- 27.3% of staff working overtime left, compared with 8.6% of the others (chi-square, p < 0.001).
- Staff with under 2 years at the company left at 31.5%, against 9-13% for the other tenure groups.
- Action: review overtime workloads and add onboarding and mentoring for new joiners.
- Time since last promotion was not significant (p = 0.25).

## 2. Improve margin on Hooli Media and rely on it less
- Hooli Media is the largest client at 18% of revenue, but its margin is 18.42% against 23.35% overall.
- The top 5 clients bring 59.2% of revenue, so losing one would hurt.
- Umbrella Pharma has the lowest margin at 9.23%.
- Action: renegotiate rates with Hooli Media and Umbrella Pharma, and grow clients with margins above 30% (Globex Insurance, Stark Energy, Initech Logistics, Northwind Retail).

## 3. Do not change pricing models based on this data
- Analytics shows 33.8% margin on Fixed Price (3 projects) and 12.3% on Time & Material (4 projects).
- In this synthetic data, billing model is assigned at random and does not affect revenue or cost. The gap comes from the rate multipliers.
- Action: before repricing, compare real project billing and costs by billing model, with more projects in each group.

## Note on falling revenue
Monthly revenue fell from about 10.3M to 9.4M. In this data, people who leave are not replaced, so their billing stops.
