# Phase 2 Source-to-Staging Validation Report
## Passed source checks

| Check | Result |
| --- | ---: |
| Source data rows | 9,994 |
| Original business columns | 21 |
| Excel Table columns | 22 |
| Required columns missing | 0 |
| Duplicate Row ID excess rows | 0 |
| Missing Row ID | 0 |
| Missing Order ID | 0 |
| Missing Customer ID | 0 |
| Missing Product ID | 0 |
| Total Sales | 2,297,200.8603 |
| Total Profit | 286,397.0217 |

## Staging execution

| Check | Result |
| --- | ---: |
| `stg_Orders` rows | 9,994 |
| `stg_Orders` columns | 22 |
| Orders exception rows | 0 |
| Order Date range | 2014-01-03 to 2017-12-30 |
| Ship Date range | 2014-01-07 to 2018-01-05 |
| Invalid discounts | 0 |
| Invalid quantities | 0 |
| Invalid sales | 0 |
| Invalid profit values | 0 |
| Ship dates before order dates | 0 |
| Postal Code character mismatches | 0 |
| Source rows equal to `05408` | 11 |
| Staging rows equal to `05408` | 11 |
| `stg_Returns` rows | 296 |
| Duplicate Return Order IDs | 0 |
| Return Order IDs not found in Orders | 0 |
| `stg_People` rows | 4 |
| Duplicate People Regions | 0 |
| Sales Regions without a manager | 0 |

## Type decision

Postal Code is staged as text. The source contains 9,983 numeric ZIP values and 11 text values equal to `05408`; numeric typing would remove the leading zero.

## Grain decision

Row ID is unique across all 9,994 rows. Eight `Order ID + Product ID` combinations appear twice, with different Row IDs. They are confirmed valid source lines and remain in staging.

## Legacy margin reconciliation

- Average `LegacyProfitMargin`: 12.0313929721%
- Sales-weighted `LegacyProfitMargin`: 12.4672172403%
- Governed aggregate Total Profit / Total Sales: 12.4672172403%
- Maximum absolute row difference between `LegacyProfitMargin` and `Profit / Sales`: 4.4125 × 10^-16

The unweighted average gives every order line equal influence. The governed aggregate ratio weights lines by Sales and is the correct executive business margin.

## Validation outcome

All 25 checks of the reproduced source-to-staging transformation passed. The validation status is `PASS`.

The validation was reproduced with:

```bash
python tests/execute_staging_validation.py \
  "data/raw/Sample Superstore.xlsx" \
  "logs/staging_validation_results.json"
```

The generated JSON is retained locally as an intermediate validation artifact and is excluded from version control.

## Scope boundary

This validation confirms the source schema, staging transformations, data types, row-level quality rules, and reconciliation totals produced by the Python validation harness. It does not independently verify the contents of the production Excel workbook.

The exact Power Query M definitions are supplied separately. Their presence in the production workbook and the results of a true desktop Excel `Refresh All` have not been independently verified. Dimensions, relationships, DAX measures, PivotTables, dashboard development, targets, and automation have not started.
