# Analysis Journal

## Phase 0: Workbook and Environment Confirmation

### Step 0.1: Production Workbook Opening-Integrity Check
- Date: 2026-08-06
- Platform: Excel for Mac
- Workbook: `excel/Automated_Superstore_Executive_Reporting.xlsx`
- Result: The workbook opened normally and displayed eight worksheets.
- Worksheets observed: `Control`, `Reconciliation`, `Margin Reconciliation`, `Query Catalog`, `stg_Orders`, `dq_OrdersExceptions`, `stg_Returns`, and `stg_People`.
- Repair, corruption, or removed-content warning: No.
- External-link or security warning: No.
- Workbook edited or saved during inspection: No.
- Status: Passed.

### Steps 0.2–0.4: Excel Environment Check
- Current computer: Mac.
- Excel for Windows access: No confirmed access.
- ASU MyApps provided Microsoft Office 365 downloads for macOS and Windows.
- ASU MyApps did not provide a remote Windows computer.
- Project effect: Power Pivot relationships and DAX authoring remain deferred until a Windows environment becomes available.
- Status: Completed.

### Steps 0.6–0.11: Excel for Mac and Power Query Check
- Excel version: 16.111.3.
- Build: 26080215.
- License: Microsoft 365 Subscription.
- Confirmed Data-ribbon commands: Get Data (Power Query), Queries & Connections, and Refresh All.
- Power Query Editor opened successfully.
- Embedded query count: 0.
- Query created, edited, loaded, or refreshed: No.
- Status: Passed.

### Step 0.12: Close Production Workbook Without Saving
- Result: The workbook closed normally.
- Save or confirmation prompt: No.
- Workbook saved or modified: No.
- Phase 0 conclusion: Passed.

## Phase 1: Documentation Foundation

### Steps 1.1–1.2: Repository and Documentation Inventory
- Project location: `/Users/sileshihirpa/Desktop/ASU/projects/automated-superstore-executive-reporting`
- Existing root folders observed: `config`, `data`, `docs`, `excel`, `exports`, `logs`, `power_query`, `references`, and `tests`.
- Existing documentation files observed before this setup: `acceptance_test_checklist.md`, `source_inventory.md`, `source_to_staging_reconciliation.md`, `Superstore_Migration_Inventory.xlsx`, and `validation_report.md`.
- Files changed during inspection: No.

### Steps 1.3–1.6: Documentation File Setup
- Created: `analysis_journal.md`
- Created: `decision_log.md`
- Created: `metric_catalog.md`
- Location: `docs/`
- Initial file contents: Empty.
- Verification: All three files exist in the correct folder.
- Status: Completed.

### Steps 1.7–1.10: Source and Power Query Verification
- Date: 2026-08-06
- Source workbook: `data/raw/Sample Superstore.xlsx`
- Source file status: Present and read-only.
- Source file SHA-256: `278af022ddc2d8bbcb26efc77f5f865fa1b66e9c09a4dfcf048c1c30a042fb7b`
- Workbook package integrity: Passed. No compressed-data errors detected.
- Required sheets verified: `Orders`, `Returns`, and `People`.
- Orders source object verified: Excel table `Table1`, reference `A1:V9995`.
- Returns headers verified: `Returned`, `Order ID`.
- People headers verified: `Person`, `Region`.
- Query alignment verified:
  - `stg_Orders` reads `Table1`.
  - `stg_Returns` reads the `Returns` sheet.
  - `stg_People` reads the `People` sheet.
- Result: The source structure is compatible with the supplied Power Query package.
- Workbook edited or saved during verification: No.
- Status: Completed.

### Step 1.11: Production Workbook Backup Before Power Query Embedding
- Date: 2026-08-06
- Production workbook: `excel/Automated_Superstore_Executive_Reporting.xlsx`
- Backup workbook: `excel/backups/Automated_Superstore_Executive_Reporting_pre_power_query_2026-08-06.xlsx`
- Production workbook SHA-256: `1720e47303bb435376078a20199f65ce5aaca3e1f9d2801959aaf2ab91b82189`
- Backup workbook SHA-256: `1720e47303bb435376078a20199f65ce5aaca3e1f9d2801959aaf2ab91b82189`
- Byte-for-byte comparison: Passed.
- Result: The backup exactly matches the verified production workbook before Power Query embedding.
- Status: Completed.

### Steps 1.12–1.15: Reported Power Query Editing Session
- Date: 2026-08-06
- Workbook: `excel/Automated_Superstore_Executive_Reporting.xlsx`
- Parameter verified: `pSourceWorkbookPath` persisted and points to the approved raw source workbook.
- `stg_Orders` embedded and validated in Power Query Editor.
  - Source: Excel table `Table1`
  - Expected structure: 22 fields, including `Profit Margin`
  - Preview: populated with Orders data and no visible query errors.
- `stg_Returns` embedded and validated in Power Query Editor.
  - Output fields: `Order ID`, `IsReturned`
  - Preview: populated and no visible query errors.
- `stg_People` embedded and validated in Power Query Editor.
  - Output fields: `Region`, `RegionalManager`
  - Preview: four complete regional records and no visible query errors.
- Workbook staging worksheet verified: `stg_Orders` displays populated Orders data.
- Scope control: No data-model relationships, DAX measures, PivotTables, or dashboard visuals were created in this phase.
- Note: Earlier cancelled load attempts produced failed connection-status messages. Query previews subsequently validated successfully; no connections or worksheets were deleted.
- Evidence boundary: These observations record the Excel session as originally reported. They do not independently prove that the M definitions remain embedded in the workbook's proprietary Data Mashup package or that the loaded worksheets match a successful `Refresh All`.
- Current status: Workbook-level embedding, refresh, and loaded-output validation remain unverified.

## Phase 2: Reproducible Source-to-Staging Validation

### Step 2.1: Python Validation Harness

- Date: 2026-08-08
- Authoritative source: `data/raw/Sample Superstore.xlsx`
- Validation script: `tests/execute_staging_validation.py`
- Output artifact: `logs/staging_validation_results.json`
- Purpose: Reproduce the approved staging transformations independently and reconcile the resulting data with the authoritative source.
- Reconciliation checks completed: 25.
- Checks passed: 25.
- Checks failed: 0.
- Validation status: `PASS`.

### Step 2.2: Orders Validation Results

- Source rows: 9,994.
- Reproduced staging rows: 9,994.
- Source columns: 22.
- Reproduced staging columns: 22.
- Duplicate Row IDs: 0.
- Missing required identifiers: 0.
- Data-quality exception rows: 0.
- Total Sales: $2,297,200.8603.
- Total Profit: $286,397.0217.
- Order Date range: January 3, 2014, through December 30, 2017.
- Ship Date range: January 7, 2014, through January 5, 2018.
- Postal Code treatment: Text, preserving all 11 occurrences of `05408`.
- Grain decision: Retain one record per unique Row ID.
- Duplicate-treatment decision: Retain the eight repeated `Order ID + Product ID` combinations because their Row IDs are distinct.

### Step 2.3: Returns and People Validation Results

- Returns rows: 296.
- Unique returned Order IDs: 296.
- Returned Order IDs absent from Orders: 0.
- People rows: 4.
- Unique People regions: 4.
- Sales regions without an assigned manager: 0.
- Return-measure rule: Count distinct Order IDs because return status will repeat across the sales lines of a returned order.

### Step 2.4: Governed Foundational Metrics

- Total Sales definition: Sum of Sales.
- Total Profit definition: Sum of Profit.
- Profit Margin definition: Total Profit divided by Total Sales.
- Governed Profit Margin baseline: 12.4672172403%.
- Unweighted average `LegacyProfitMargin`: 12.0313929721%.
- Decision: Do not use the unweighted average of `LegacyProfitMargin` as the executive aggregate margin.
- Implementation boundary: These metric definitions are approved, but the corresponding DAX measures have not been created or validated in Excel.

### Step 2.5: Technical Boundary and Outstanding Work

- The Python harness validates the reproduced transformation logic, data types, row counts, data-quality rules, and reconciliation totals.
- It does not independently verify the staging values loaded in the production Excel workbook.
- The exact Power Query M definitions remain available separately in `power_query/`.
- Their presence in the repository does not prove that they are embedded in the workbook's Data Mashup package.
- Outstanding work:
  - Inspect the production workbook's loaded staging values.
  - Import or confirm the supplied M definitions in desktop Excel.
  - Perform a true Excel `Refresh All`.
  - Verify refreshed query outputs and workbook reconciliation formulas.
  - Build the curated model, relationships, DAX measures, PivotTables, and dashboard only after the staging layer is confirmed.

### Step 2.6: Desktop Excel Refresh and Workbook Verification

- Date: 2026-08-08
- Platform: Microsoft Excel for Mac.
- Confirmed that the supplied Power Query M definitions are embedded in the production workbook.
- Confirmed that `pSourceWorkbookPath` points to the approved authoritative source.
- Performed a desktop Excel `Refresh All` with no reported query errors.
- Directly inspected the refreshed worksheet outputs.
- Verified 9,994 records in `stg_Orders`.
- Verified 296 records in `stg_Returns`.
- Verified four records in `stg_People`.
- Verified zero records in `dq_OrdersExceptions`.
- Confirmed that all 31 workbook reconciliation checks return `PASS`.
- Confirmed that the refreshed outputs match the independently validated source-to-staging baselines.
- Platform finding: Power Pivot and DAX authoring are unavailable in the installed Excel for Mac environment.
- Phase 3 implementation decision: Build fact and dimension tables with Power Query, use worksheet tables and standard PivotTables, and implement governed calculations through Power Query, worksheet formulas, and dedicated aggregation tables where required.
- Phase 2 status: Complete.
