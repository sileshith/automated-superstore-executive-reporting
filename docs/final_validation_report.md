# Final Validation and Release Report

## Release artifact

`excel/Automated_Superstore_Executive_Reporting_PORTFOLIO_FINAL_POLISHED_2026-08-12.xlsx`

Final publication verification date: 2026-08-14.

## Analytical baseline

| Control | Required result | Final status |
| --- | ---: | --- |
| Total Sales | 2,297,200.8603 | PASS |
| Total Profit | 286,397.0217 | PASS |
| Profit Margin | 12.4672172403% | PASS |
| Displayed Profit Margin | 12.47% | PASS |
| Sales Lines | 9,994 | PASS |
| Distinct Orders | 5,009 | PASS |

Profit Margin remains formula-driven as Total Profit divided by Total Sales.

## Source-to-staging validation

- Source Orders rows: 9,994
- Staging Orders rows: 9,994
- Source and staging columns: 22
- Returns rows: 296
- People rows: 4
- Data-quality exception rows: 0
- Independent validation checks: 25 of 25 PASS
- Workbook reconciliation checks: PASS

## Workbook KPI controls

All 11 controls passed:

1. Total Sales
2. Total Profit
3. Profit Margin
4. Sales-Line Count
5. Unique Order Count
6. Returned Order Count
7. Return Rate
8. Average Order Value
9. Average Shipping Time
10. Units Sold
11. Unique Customer Count

## Protected profitability PivotTables

The following seven PivotTables remained present and unchanged:

- `pvt_KPICore`
- `pvt_AllOrders`
- `pvt_TrendMonthly`
- `pvt_SubcatProfit`
- `pvt_RegionProfit`
- `pvt_SegmentProfit`
- `pvt_DiscountBand`

No new PivotTable was created.

## Presentation controls

- Executive and Profitability dashboards present
- Portfolio Guide navigation present
- Profitability Filter Workspace present
- Slicers and timeline cleared at baseline
- `calc_Profitability` hidden
- Technical-sheet visibility preserved
- Total Orders displayed as `5,009`
- Sales and Profit color conventions preserved
- Negative subcategory Profit visually distinguished

## Error scan

| Category | Count |
| --- | ---: |
| `#REF!` | 0 |
| `#DIV/0!` | 0 |
| `#VALUE!` | 0 |
| `#NAME?` | 0 |
| Unexpected `#N/A` | 0 |
| Broken chart-series formulas | 0 |
| Missing chart sources | 0 |
| Missing protected PivotTables | 0 |
| Active filters at baseline | 0 |

## Integrity test

Release integrity testing was performed in Excel for Mac. Windows compatibility was not independently certified.

The workbook completed this sequence:

1. Authorized save
2. Workbook close
3. Full Excel quit
4. Clean reopen of the same file
5. External content kept disabled
6. Manual and API-assisted validation

No unreadable-content warning, repair message, recovery log, or `Repaired` label appeared.

## Certification

**PORTFOLIO WORKBOOK READY**

The final SHA-256 checksum is recorded in the repository `MANIFEST.sha256` generated at release time.
