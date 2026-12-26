# Verified Legacy Source Inventory

## Purpose

This document records the verified contents and structure of the legacy Superstore project archive. It identifies the authoritative source workbook, its transaction object, supporting lookup data, legacy analytical assets, and the staging treatment approved for migration.

## Archive verification

- Files extracted: 7
- ZIP SHA-256: `472182977b2cb18bfd08ecabe2d98f9c5044d3d0e3fc159a5bf2cf86dc845b07`
- Archive integrity test: Passed
- Unsafe archive paths: None
- Exact duplicate files: None
- Temporary files or Microsoft Office lock files: None

## Authoritative workbook

- File: `Sample Superstore.xlsx`
- SHA-256: `ca7ad45260a4c1443f1e575b9179480eff6edd4e8edf860e19831beeea39e968`
- SHA-256 before the 2026-12-26 correction to `A_B_Test`: `278af022ddc2d8bbcb26efc77f5f865fa1b66e9c09a4dfcf048c1c30a042fb7b`
- Worksheets: 10
- Excel Tables: 1
- Defined names: 22
- Power Query connections: None found
- VBA project: None found
- External workbook links: None found

All 22 defined names are hidden system, filter-related, or chart-helper names. No user-defined business ranges were identified.

## Worksheet inventory

| Worksheet | OpenXML dimension | Verified role |
| --- | --- | --- |
| `Orders` | `A1:AD9995` | Authoritative transaction data with legacy helper columns |
| `Returns` | `A1:B297` | Return-status lookup |
| `People` | `A1:B5` | Regional manager lookup |
| `Descriptive_Correlation` | `B1:AG114` | Legacy descriptive and correlation analysis |
| `Histog_Box_Charts` | `A1:AG9995` | Copied measures, bin definitions, and charts |
| `Pivot_Analysis` | `A1:W126` | Legacy PivotTables and charts |
| `A_B_Test` | `A1:G6052` | Legacy t-test work area; corrected 2026-12-26, see `regional_comparison.md` |
| `ANOVA_Regression` | `A1:AA10022` | Legacy ANOVA and regression work area |
| `Forcasting` | `A1:O9995` | Legacy forecasting work area; source spelling retained |
| `Dashboard` | `A1` | Blank worksheet placeholder |

## Authoritative transaction object

- Worksheet: `Orders`
- Excel Table: `Table1`
- Table range: `A1:V9995`
- Data rows: 9,994
- Table columns: 22
- Core transaction fields: 21, from `Row ID` through `Profit`
- Source-derived field: `Profit Margin`
- Source formula for `Profit Margin`: `IFERROR(U2/R2,0)`
- Worksheet helper area outside the Excel Table: `W:AD`

The authoritative transaction grain is one row per order-line transaction.

## Supporting lookup sources

### Returns

- Worksheet range: `A1:B297`
- Data rows: 296
- Business key: `Order ID`
- Purpose: Identify returned orders

### People

- Worksheet range: `A1:B5`
- Data rows: 4
- Business key: `Region`
- Purpose: Assign a regional manager to each sales Region

## Approved staging treatment

- Preserve all 9,994 order lines.
- Retain source `Row ID` in staging.
- Rename `Row ID` to `SalesLineID` only when building the curated `FactSales` table.
- Retain repeated `Order ID + Product ID` combinations when their Row IDs differ.
- Rename source `Profit Margin` to `LegacyProfitMargin`.
- Use `LegacyProfitMargin` only for reconciliation.
- Convert Postal Code to text before applying other data types.
- Stage the sources in this order: Orders, Returns, and People.
- Leave the authoritative source data (`Orders`, `Returns`, `People`) unchanged.

Eight `Order ID + Product ID` combinations occur twice. Each occurrence has a distinct Row ID, so these records represent valid source lines and are not duplicates.

## Existing analytical and reporting assets

The legacy project contains:

- 8 PivotTables
- 12 standard Excel chart objects
- 4 extended chart parts
- 13 embedded Word-format objects
- 1 blank Excel worksheet named `Dashboard`
- 1 Tableau workbook containing 4 worksheets and 1 dashboard
- 1 Tableau dashboard image with dimensions of 2400 by 1600 pixels
- 1 profit-by-category image with dimensions of 445 by 354 pixels
- 1 PowerPoint presentation containing 11 slides
- 1 PDF distribution copy containing 11 pages

No embedded VBA project was found.

## Migration boundary

The legacy analytical worksheets and reporting assets are retained as reference material. They are not authoritative data sources for the new reporting system.

The legacy README is also reference material only. Its stated repository structure does not match the verified archive contents. It also refers to Power Query, although no Power Query connection or Data Mashup package was found in the authoritative workbook.
