# Production workbook

`Automated_Superstore_Executive_Reporting.xlsx` is the Phase 2 production staging workbook.

It contains:

- Control
- Reconciliation
- Margin Reconciliation
- Query Catalog
- `stg_Orders`
- `dq_OrdersExceptions`
- `stg_Returns`
- `stg_People`

The staging tables are validated snapshots produced from the authoritative source. The exact M definitions are in `power_query`, but they are not embedded in the workbook. Desktop Excel is required for that step.
