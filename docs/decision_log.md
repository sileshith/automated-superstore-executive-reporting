# Decision Log

## D-001: Use Excel for Mac for Mac-Compatible Phases
- Date: 2026-08-06
- Decision: Continue with Excel for Mac for workbook inspection and Power Query work that is supported on macOS.
- Reason: Excel for Mac 16.111.3 is installed, and Power Query Editor opened successfully.
- Effect: Power Query preparation may proceed after the planned documentation and source checks.

## D-002: Defer Power Pivot and DAX Authoring
- Date: 2026-08-06
- Decision: Do not begin Power Pivot relationships or DAX authoring until a Windows Excel environment is available.
- Reason: No Windows computer or remote Windows environment has been confirmed.
- Effect: These tasks remain a future project dependency.

## D-003: Preserve the Production Workbook Until a Controlled Change Phase
- Date: 2026-08-06
- Decision: Keep the production workbook unchanged during environment checks and documentation setup.
- Reason: The workbook opened without warnings and must remain a verified baseline.
- Effect: No query refresh, workbook save, or structural edit has occurred.

## D-004: Approve the Supplied Source-to-Query Mapping
- Date: 2026-08-06
- Decision: Treat the supplied Power Query definitions as structurally compatible with the verified raw source workbook.
- Evidence: `Table1` contains the expected Orders fields, and the Returns and People sheet headers match their respective query requirements.
- Effect: The next controlled phase may prepare a workbook backup and then embed the approved queries through Excel for Mac.

## D-005: Use the Production Workbook for Controlled Power Query Embedding
- Date: 2026-08-06
- Decision: Use `Automated_Superstore_Executive_Reporting.xlsx` for the approved Power Query embedding phase.
- Safeguard: The identical pre-embedding backup is retained in `excel/backups/`.
- Scope: Embed and validate only the approved staging queries. Do not begin the data model, DAX, PivotTables, or dashboard work.

## D-006: Preserve the Existing Staging Worksheets
- Date: 2026-08-06
- Decision: Retain the existing `stg_Orders`, `stg_Returns`, and `stg_People` worksheets as the controlled staging layer.
- Evidence: The `stg_Orders` sheet contains populated Orders data, and all three embedded query definitions preview successfully in Power Query Editor.
- Effect: The next phase will inspect the existing workbook controls and reconciliation sheets before creating any data model or dashboard object.
- Status note: This earlier observation is retained as project history, but workbook-level embedding and refresh remain unverified under D-007.

## D-007: Correct the Verified Boundary Between the Workbook and Validation Harness

- Date: 2026-08-08
- Decision: Treat the Python validation harness as the verified evidence for the reproduced source-to-staging transformation.
- Evidence: The harness completed 25 reconciliation checks, and all 25 checks passed.
- Boundary: The validation harness did not independently inspect the staging values loaded in the production workbook.
- Clarification: The exact Power Query M definitions are retained separately in `power_query/`. Their presence in the repository does not prove that they are embedded in the workbook's proprietary Data Mashup package.
- Effect: Earlier statements about successful query embedding or workbook-level staging validation must not be treated as verified unless confirmed through direct workbook inspection and a true desktop Excel `Refresh All` test.
- Resolution: Completed on 2026-08-08. Direct workbook inspection confirmed the embedded queries, approved source path, successful desktop `Refresh All`, matching staging outputs, and 31 passing workbook reconciliation checks.

## D-008: Adopt a Mac-Compatible Hybrid Star Architecture

- Date: 2026-08-08
- Decision: Build reusable dimensions, a transaction-level sales fact, a flattened reporting table, and a separate order-level aggregation table.
- Reason: Excel for Mac supports Power Query and standard PivotTables but does not provide Power Pivot relationships or DAX authoring.
- Transaction grain: One row per unique source `Row ID`, renamed `SalesLineID`.
- Order grain: One row per unique `Order ID` in the dedicated order aggregation.
- Dimensions: Date, Customer, Product, Geography, and Ship Mode.
- Fact table: `fact_Sales`.
- Flattened PivotTable source: `rpt_SalesAnalysis`.
- Order-level metric source: `agg_OrderMetrics`.
- Return rule: Returned Order Count must count unique orders, not sales lines.
- Margin rule: Aggregate Profit Margin equals Total Profit divided by Total Sales.
- Compatibility rule: Standard PivotTables will use prepared worksheet tables without relying on Data Model relationships.
- Future migration: The reusable dimensions and fact table may be loaded into Power Pivot and governed with DAX when Windows Excel becomes available.

## 2026-08-08: Use a Composite Product Dimension Key

**Decision:** Identify a product-dimension row using the combination of `ProductID`, `ProductName`, `Category`, and `SubCategory`.

**Reason:** The source data reuses some `ProductID` values for different product names. Thirty-two product IDs do not uniquely identify a single product-dimension row. A join using only `ProductID` could therefore duplicate sales lines and overstate reported sales and profit.

**Implementation:** `fact_Sales` joins to `dim_Product` using all four governed product fields. `ProductKey` remains the surrogate key stored in the fact table.

**Validation:** The composite key produced 1,894 unique product rows, preserved all 9,994 sales lines, assigned every sales line a `ProductKey`, and preserved the original sales and profit totals.

## 2026-12-26: Correct the Legacy East vs West Test

**Decision:** Replace the contents of the legacy `A_B_Test` sheet in the source workbook instead of only documenting the error.

**Reason:** The "West" group held 9,992 rows from all regions. Anyone opening the workbook would have seen an invalid comparison.

**Implementation:** Only that worksheet was changed. All other workbook parts are byte-identical to the previous version, which remains in Git history.

**Validation:** `tests/verify_regional_comparison.py` recomputes the test from `Orders`, and all 25 source-to-staging checks still pass.
