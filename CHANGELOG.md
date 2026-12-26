# Changelog

This file records material changes to the project in reverse chronological order.

## 2026-12-26

### East vs West test correction

- Corrected the legacy `A_B_Test` sheet, where the "West" group contained rows from all regions.
- Corrected result: no detectable difference in mean profit per order line (two-sided p = 0.76, previously shown as 0.49 from the wrong groups).
- Documented that this is an observational comparison, not a randomized A/B test.
- Added `docs/regional_comparison.md` and `tests/verify_regional_comparison.py`.
- Dashboards, KPIs, and Power Query outputs are unaffected.

## 2026-08-20

### Portfolio evidence and repository-hygiene refresh

- Added a polished executive dashboard and a focused loss-making subcategory visual to the recruiter-facing README.
- Added an independently reconciled decision-evidence table covering category, region, state, and subcategory results.
- Added the editable 12-slide PowerPoint source alongside the published visual case-study PDF.
- Clarified that release integrity testing was performed in Excel for Mac and that Windows compatibility was not independently certified.
- Removed redundant loose screenshots and standardized retained visual filenames under `assets/`.
- Re-ran the pinned 25-check source-to-staging validation harness with an overall result of `PASS`.
- Regenerated the release checksum manifest after the reviewed changes.

## 2026-08-14

### Visual case-study refresh

- Replaced the platform-specific LinkedIn carousel with a professionally named 12-page visual portfolio case study.
- Strengthened the discount and product-mix findings with responsible association language and controlled-testing recommendations.
- Added descriptive PDF metadata and a clickable repository link.

### Version 1.0 portfolio release

- Certified the final polished workbook after controlled save, close, full Excel quit, and clean reopen testing.
- Confirmed Total Sales of $2,297,200.8603, Total Profit of $286,397.0217, Profit Margin of 12.47%, 9,994 sales lines, and 5,009 distinct orders.
- Confirmed all 11 workbook KPI validation controls return PASS.
- Preserved and validated all seven protected profitability PivotTables.
- Finalized the Executive Dashboard, Profitability Dashboard, Portfolio Guide, KPI Validation, Profitability Filter Workspace, and Control presentation.
- Added a formula-linked Filtered Results versus Validated Baseline panel to the profitability filter workspace without restructuring the protected PivotTable.
- Cleared all slicers and filters for the release baseline.
- Confirmed zero formula errors, zero broken chart-series formulas, and no repair or recovery warning.
- Archived development workbooks outside the public repository and retained one certified Excel deliverable.
- Rewrote the repository README as a recruiter-facing project overview.
- Added the portfolio case study, final validation report, screenshots, reproducibility requirements, license, PDF report, and visual portfolio case study.

## 2026-08-08

### Phase 2 desktop refresh and workbook acceptance

- Confirmed that the supplied Power Query M definitions are embedded in the production workbook.
- Confirmed that `pSourceWorkbookPath` references the approved authoritative source workbook.
- Completed a desktop Excel `Refresh All` without reported errors.
- Directly verified 9,994 Orders rows, 296 Returns rows, four People rows, and zero Orders exception rows.
- Confirmed that all 31 workbook reconciliation checks return `PASS`.
- Confirmed that the refreshed worksheet outputs match the independently validated staging baselines.
- Verified that Power Pivot and DAX authoring are unavailable in the installed Excel for Mac environment.
- Adopted a Mac-compatible Phase 3 architecture using Power Query, worksheet tables, standard PivotTables, governed worksheet calculations, and dedicated aggregation tables.
- Marked all outstanding Phase 2 workbook acceptance tests complete.

### Phase 2 validation and documentation

- Executed the reproducible staging validation harness against the authoritative source workbook.
- Completed 25 source-to-staging reconciliation checks with an overall status of `PASS`.
- Confirmed 9,994 source rows and 9,994 transformed staging rows.
- Reconciled Total Sales at $2,297,200.8603 and Total Profit at $286,397.0217.
- Confirmed that all 11 occurrences of Postal Code `05408` retained the leading zero.
- Confirmed zero missing primary identifiers and zero invalid dates, quantities, discounts, sales values, or profit values.
- Confirmed 296 unique returned Order IDs, with no unmatched or duplicate return records.
- Confirmed four unique Regions, four assigned regional managers, and no unmatched sales Regions.
- Confirmed that eight repeated `Order ID + Product ID` combinations are valid source lines with distinct Row IDs.
- Added the final validation outcome and technical scope boundary to `docs/validation_report.md`.
- Revised `README.md` to document the business objective, current status, validation results, repository structure, and remaining work.
- Updated `.gitignore` to exclude locally generated validation output while retaining `logs/.gitkeep`.
- Verified that the Excel workbook package contains no compressed-data errors.
- Updated `docs/decision_log.md` to preserve the reported Excel session while marking workbook-level embedding and refresh as unverified.
- Expanded `docs/analysis_journal.md` with the independently verified Phase 2 results and the remaining Excel tests.
- Updated `docs/metric_catalog.md` with governed definitions for Total Sales, Total Profit, and Profit Margin.
- Revised `docs/acceptance_test_checklist.md` to distinguish completed Python validation from outstanding desktop Excel tests.

## 2026-08-06

### Phase 2 staging development

- Created `excel/Automated_Superstore_Executive_Reporting.xlsx` as the production staging workbook.
- Revised `stg_Orders` to preserve source `Profit Margin` as `LegacyProfitMargin`.
- Added Power Query M definitions for `dq_OrdersExceptions`, `stg_Returns`, `stg_People`, and `pSourceWorkbookPath`.
- Reproduced the approved staging logic against the authoritative source without modifying the source workbook.
- Added formula-driven reconciliation support to the production staging workbook.
- Documented the governed profit-margin calculation as total Profit divided by total Sales.
- Added the reproducible validation harness at `tests/execute_staging_validation.py`.
- Recorded that the M definitions are supplied separately and that their workbook-level embedding has not been independently verified.
- Recorded that a true desktop Excel `Refresh All` test remains outstanding.
- Updated `docs/Superstore_Migration_Inventory.xlsx` with confirmed design decisions and Phase 2 validation requirements.

### Phase 1 source assessment

- Safely extracted and inventoried the authoritative legacy project archive.
- Identified `Sample Superstore.xlsx` as the authoritative transaction source.
- Verified 10 worksheets, one Excel Table, 22 hidden defined names, PivotTables, and legacy visualization assets.
- Verified 9,994 transaction rows and the required business-key and financial baselines.
- Copied only the authoritative workbook into `data/raw/`.
- Added the initial Power Query staging specification for `stg_Orders`.
- Added migration documentation and the Phase 1 acceptance checklist.
