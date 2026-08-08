# Acceptance-Test Checklist

## Phase 1: Source Discovery and Baseline Validation

- [x] Uploaded ZIP passed integrity and unsafe-path checks.
- [x] All seven files were extracted and hashed.
- [x] The authoritative workbook was identified without relying on the original macOS path.
- [x] Worksheets, Excel Tables, defined names, source columns, and dashboard assets were inventoried.
- [x] The 9,994-row source baseline was independently verified.
- [x] Required source columns and explicit staging types were documented.
- [x] Duplicate Row IDs and missing business keys were checked.
- [x] Total Sales and Total Profit were reconciled.
- [x] The first Power Query staging specification was created.
- [x] The legacy source workbook was preserved unchanged.

## Phase 2: Reproduced Source-to-Staging Validation

- [x] Created the initial production staging workbook.
- [x] Reproduced the `stg_Orders` transformation logic independently.
- [x] Reconciled 9,994 Orders rows and 22 staging columns.
- [x] Preserved and renamed `LegacyProfitMargin` in the reproduced staging transformation.
- [x] Reproduced the Orders exception-rule set.
- [x] Verified zero Orders exception rows.
- [x] Reproduced `stg_Returns` with 296 unique Order IDs.
- [x] Reproduced `stg_People` with four unique Regions.
- [x] Reconciled schema, data types, keys, Postal Code values, Sales, Profit, dates, discounts, quantities, and ship-date sequence.
- [x] Confirmed that all 25 checks of the reproduced source-to-staging transformation passed.
- [x] Added source-to-staging and profit-margin reconciliation documentation.
- [x] Updated the migration inventory and `CHANGELOG.md`.
- [x] Stopped before dimensions, relationships, DAX, PivotTables, or dashboard construction.

## Outstanding Excel Workbook Tests

- [ ] Independently inspect the staging values loaded in the production workbook.
- [ ] Import or confirm the supplied M definitions in desktop Excel Power Query.
- [ ] Confirm that `pSourceWorkbookPath` points to the approved local raw workbook.
- [ ] Perform a true desktop Excel `Refresh All`.
- [ ] Confirm that every query refreshes without errors.
- [ ] Verify that the refreshed query outputs match the validated source-to-staging baselines.
- [ ] Verify that the workbook reconciliation formulas return the expected results.

## Later Phases

- [ ] Build the fact and dimension tables.
- [ ] Create and validate model relationships.
- [ ] Create and validate governed DAX measures.
- [ ] Build PivotTables and the executive dashboard.
- [ ] Add targets, scenarios, automation, logging, and PDF export.
- [ ] Complete source-to-model reconciliation after every refresh.

## Evidence Boundary

The completed Phase 2 checks apply to the independently reproduced transformation executed by `tests/execute_staging_validation.py`. They do not prove that the production workbook contains the supplied M definitions or that its loaded staging worksheets result from a successful desktop Excel `Refresh All`.
