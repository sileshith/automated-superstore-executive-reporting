# Automated Executive Sales, Profitability, and Operations Reporting System

## Project overview

This project modernizes a legacy Superstore analysis workbook into a controlled and reproducible Excel reporting system. The intended solution will support executive analysis of sales, profitability, returns, customers, products, geography, and operational performance.

The project is being developed in phases so that source data, transformation rules, business measures, validation controls, and reporting outputs remain documented and testable.

## Current status

Phase 2 source assessment and staging validation are complete.

| Item | Current result |
| --- | --- |
| Authoritative source workbook | `data/raw/Sample Superstore.xlsx` |
| Authoritative transaction source | `Orders` worksheet, Excel Table `Table1` |
| Transaction grain | One row per order line |
| Source transaction rows | 9,994 |
| Source Excel Table columns | 22 |
| Staging rows | 9,994 |
| Staging columns | 22 |
| Returns rows | 296 |
| Regional manager rows | 4 |
| Data-quality exception rows | 0 |
| Reconciliation checks | 25 passed |
| Overall validation status | `PASS` |
| Dashboard development | Not started |

The 22 source columns consist of 21 core transaction fields and the source-derived `Profit Margin` field. In staging, `Profit Margin` is renamed to `LegacyProfitMargin` and retained only for reconciliation.

## Business objective

The completed reporting system is intended to provide:

- Consistent executive measures for sales, profit, margin, orders, quantity, discounts, and returns
- Analysis by time, customer segment, product category, geography, and shipping method
- Documented metric definitions and transformation rules
- Reproducible source-to-staging validation
- Data-quality exception handling
- Refresh controls and acceptance tests
- An executive dashboard supported by governed calculations

## Confirmed design decisions

- `FactSales` will retain one row per order-line transaction.
- Source `Row ID` is the unique line identifier and will become `SalesLineID` in the curated model.
- `Order ID` will remain the business transaction identifier.
- Repeated `Order ID + Product ID` combinations are retained when their Row IDs differ.
- Source `Profit Margin` is staged as `LegacyProfitMargin` for reconciliation only.
- Governed executive profit margin is calculated as total Profit divided by total Sales.
- Postal Code is stored as text to preserve leading zeros.
- Region will be modeled separately from detailed geography.
- The raw source workbook remains unchanged.

## Validation summary

The staging transformation was reproduced with the Python validation harness:

```bash
python tests/execute_staging_validation.py \
  "data/raw/Sample Superstore.xlsx" \
  "logs/staging_validation_results.json"
```

All 25 reconciliation checks passed. Confirmed results include:

- Source and staging row counts reconcile at 9,994.
- Total Sales reconcile at $2,297,200.8603.
- Total Profit reconcile at $286,397.0217.
- All 11 instances of Postal Code `05408` retain the leading zero.
- No missing primary identifiers were found.
- No invalid dates, quantities, discounts, sales values, or profit values were found.
- All Returns Order IDs match the Orders source.
- Every sales Region has a regional manager.
- Eight repeated `Order ID + Product ID` combinations were confirmed as valid source lines.

The generated validation JSON is retained locally and excluded from version control. Permanent validation evidence is documented in `docs/validation_report.md`.

## Excel and Power Query scope

The repository includes:

- A production staging workbook at `excel/Automated_Superstore_Executive_Reporting.xlsx`
- Exact Power Query M definitions in `power_query/`
- A reproducible Python staging and validation harness in `tests/`
- Source inventories, reconciliation records, metric definitions, and acceptance criteria in `docs/`

The Python validation confirms the source schema, transformation logic, data types, row-level quality rules, and reconciliation totals. It does not independently verify the contents of the production Excel workbook.

The Power Query definitions are supplied as separate `.pq` files. They are not embedded in the workbook because the current build environment cannot create Excel's proprietary Data Mashup package. Desktop Excel is required to import the queries and perform a true `Refresh All` test.

## Repository structure

- `config/`: parameter and configuration guidance
- `data/raw/`: immutable source workbook
- `data/targets/`: placeholder for future business targets
- `data/quarantine/`: exception-handling documentation
- `docs/`: project decisions, inventories, validation evidence, and acceptance tests
- `excel/`: production Excel workbook
- `exports/`: placeholder for future report exports
- `logs/`: local validation and future refresh logs
- `power_query/`: Power Query M definitions and specifications
- `tests/`: reproducible staging and validation scripts

## Key documentation

Review these files for detailed project evidence:

- `docs/source_inventory.md`
- `docs/Superstore_Migration_Inventory.xlsx`
- `docs/source_to_staging_reconciliation.md`
- `docs/validation_report.md`
- `docs/metric_catalog.md`
- `docs/decision_log.md`
- `docs/acceptance_test_checklist.md`
- `docs/analysis_journal.md`

## Remaining work

The following phases have not started:

- Curated fact and dimension tables
- Data Model relationships
- Governed measures
- PivotTables and supporting analysis
- Executive dashboard
- Business targets
- Refresh automation
- Final acceptance testing
- Portfolio presentation and report exports
