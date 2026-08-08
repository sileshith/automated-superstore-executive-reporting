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
- Outstanding work: Inspect the production workbook's loaded staging values, import or confirm the supplied M definitions in desktop Excel, perform `Refresh All`, and verify the refreshed outputs and reconciliation formulas.
