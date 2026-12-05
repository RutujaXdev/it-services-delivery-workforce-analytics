# Memo: Delivery Performance, Margin and Attrition

**To:** Head of Delivery
**From:** Rutuja Kulkarni, Data Analyst
**Data:** 24 months (Dec 2024 to Nov 2026), 961 delivery staff, 12 clients, 40 projects. Delivery data is synthetic; attrition data is from the IBM HR Analytics dataset.

## Summary
Revenue was 236.75M at a 23.35% margin and 80.7% utilization. Three issues need attention: attrition, client concentration and pricing.

## Recommendation 1: Cut overtime and support first-year staff
- Attrition is 27.3% for staff working overtime versus 8.6% without, about 3x higher (chi-square, p < 0.001).
- Staff in their first year leave at 31.5%, against 9-13% for every other tenure group.
- Action: set an overtime limit and add a structured onboarding and mentoring plan for new joiners.
- Time since last promotion was not significant (p = 0.25), so promotion timing is not the priority.

## Recommendation 2: Fix the pricing of Hooli Media and reduce dependence on it
- Hooli Media is 18% of revenue, the largest client, but its margin is only 18.42% against 23.35% overall.
- The top 5 clients are 59.2% of revenue, so losing one would hurt.
- Umbrella Pharma has the lowest margin at 9.23%.
- Action: renegotiate rates for Hooli Media and Umbrella Pharma, and grow clients with margins above 30% (Globex Insurance, Stark Energy, Initech Logistics).

## Recommendation 3: Review Time & Material pricing in Analytics
- Analytics projects earn 33.8% margin on Fixed Price but only 12.3% on Time & Material, against a 23.35% overall margin.
- Action: reprice Time & Material Analytics work, or move it to fixed price.
- Caution: with 40 projects spread across 5 types and 2 billing models, some groups contain only a few projects. Check the project count behind each bar before acting.

## Watch: Monthly revenue is falling
Monthly revenue fell from about 10.3M to 9.4M over the period. In this dataset, leavers stop billing and are not replaced, so attrition is directly reducing revenue.