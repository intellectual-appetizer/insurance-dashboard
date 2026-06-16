Power BI: Connect to Postgres and build dashboard

Prereqs
- Power BI Desktop installed.
- If publishing to Power BI Service, you need a Power BI gateway and Pro license for scheduled refresh.

Connect to Postgres
1. In Power BI Desktop, choose `Get Data` → `PostgreSQL database`.
2. Server: `localhost`, Database: `insurance_poc`, provide credentials (`postgres` / `postgres`).
3. Choose `DirectQuery` or `Import` mode (Import for POC sizes).
4. Select the `dw.dim_policy`, `dw.dim_policy_holder`, `dw.dim_driver`, `dw.fact_claim` tables and load.

Suggested visuals
- Summary cards: total policies, total policy holders, total claims, total claim amount.
- Chart: claims by claim_type (bar chart).
- Time series: claims amount by claim_date (line chart).
- Table: recent claims with policy holder name and policy number (use relationships via policy_id and policy_holder_id).

Modeling tips
- In the Model view, create relationships:
  - `dw.dim_policy.policy_id` → `dw.fact_claim.policy_id`
  - `dw.dim_policy.policy_holder_id` → `dw.dim_policy_holder.policy_holder_id`
  - `dw.dim_driver.policy_id` → `dw.dim_policy.policy_id`
- Consider creating calculated columns or measures for metrics such as `Total Claim Amount = SUM(dw.fact_claim[amount])`.

Refresh
- If using Import mode: schedule refresh in Power BI Service and install On-premises data gateway to connect to your Postgres server.
- For local testing: refresh manually in Power BI Desktop after running the ETL loader.
