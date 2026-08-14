# Source-to-Staging Reconciliation

> This document records the Phase 2 reconciliation foundation. The previously outstanding desktop Excel tests were subsequently completed; see `final_validation_report.md` for the certified release state.

## Purpose

This document records the results of the reproducible staging transformation and reconciliation process. The validation harness applied the approved transformation logic to the authoritative `Orders`, `Returns`, and `People` sources without modifying the source workbook.

## Overall result

| Validation item | Result |
| --- | --- |
| Reconciliation checks completed | 25 |
| Checks passed | 25 |
| Checks failed | 0 |
| Overall validation status | `PASS` |

These results validate the reproduced source-to-staging transformation. They do not independently verify the contents of the production Excel workbook.

## Orders reconciliation

| Check | Source result | Staging result | Status |
| --- | ---: | ---: | --- |
| Rows | 9,994 | 9,994 | `PASS` |
| Columns | 22 | 22 | `PASS` |
| Duplicate Row IDs | 0 | 0 | `PASS` |
| Missing Row IDs | 0 | 0 | `PASS` |
| Missing Order IDs | 0 | 0 | `PASS` |
| Missing Customer IDs | 0 | 0 | `PASS` |
| Missing Product IDs | 0 | 0 | `PASS` |
| Postal Code character mismatches | 0 | 0 | `PASS` |
| Rows with Postal Code `05408` | 11 | 11 | `PASS` |
| Total Sales | $2,297,200.8603 | $2,297,200.8603 | `PASS` |
| Total Profit | $286,397.0217 | $286,397.0217 | `PASS` |
| Invalid discounts | 0 | 0 | `PASS` |
| Invalid quantities | 0 | 0 | `PASS` |
| Invalid sales values | 0 | 0 | `PASS` |
| Invalid profit values | 0 | 0 | `PASS` |
| Ship dates before Order Dates | 0 | 0 | `PASS` |
| Data-quality exception rows | 0 | 0 | `PASS` |

### Confirmed date ranges

- Order Date: January 3, 2014, through December 30, 2017
- Ship Date: January 7, 2014, through January 5, 2018

### Numeric precision

Excel stores decimal values as binary floating-point numbers. The validation process retains the complete stored precision and compares Total Sales and Total Profit with the source baselines using a tolerance of `0.0000001`. Presentation rounding is not used for reconciliation.

## Returns reconciliation

| Check | Source result | Staging result | Status |
| --- | ---: | ---: | --- |
| Rows | 296 | 296 | `PASS` |
| Unique Order IDs | 296 | 296 | `PASS` |
| Missing Order IDs | 0 | 0 | `PASS` |
| Invalid return indicators | 0 | 0 | `PASS` |
| Order IDs not found in Orders | 0 | 0 | `PASS` |

All source `Yes` values are standardized to Boolean `TRUE` by the approved staging logic.

When the curated `FactSales` table is built, `IsReturned` will repeat across all sales lines belonging to a returned order. Measures that count returned orders must therefore use distinct `Order ID` values.

## People reconciliation

| Check | Source result | Staging result | Status |
| --- | ---: | ---: | --- |
| Rows | 4 | 4 | `PASS` |
| Unique Regions | 4 | 4 | `PASS` |
| Missing Regions | 0 | 0 | `PASS` |
| Missing manager names | 0 | 0 | `PASS` |
| Sales Regions without a manager | 0 | 0 | `PASS` |

The approved staging fields are `Region` and `RegionalManager`. This source is intended to support the future `DimRegion` table.

## Repeated Order and Product combinations

Eight `Order ID + Product ID` combinations occur twice in the source. Each record has a distinct Row ID. These records are valid order lines and are retained in staging.

No deduplication is applied to `Order ID + Product ID`.

## Profit-margin reconciliation

| Calculation | Result | Approved treatment |
| --- | ---: | --- |
| Average `LegacyProfitMargin` | 12.0313929721% | Reconciliation only |
| Sales-weighted `LegacyProfitMargin` | 12.4672172403% | Reconciliation only |
| Total Profit divided by Total Sales | 12.4672172403% | Future governed measure |

The row-level legacy calculation represents the profit margin of one sales line. A simple average gives every line equal weight regardless of its Sales value.

The governed executive profit margin will be calculated as:

```text
Total Profit / Total Sales
```

This calculation produces a sales-weighted aggregate margin and reconciles with the sales-weighted legacy result.

## Technical boundary

The Python validation harness confirms the source schema, approved transformation logic, staging row counts, data-quality rules, and reconciliation totals.

The repository contains the certified portfolio workbook and the exact Power Query M definitions in `power_query/`. During later desktop Excel phases, the query definitions, approved source path, loaded outputs, and workbook reconciliation formulas were inspected and validated. A desktop `Refresh All` completed without reported query errors. See `final_validation_report.md` for the completed release certification.
