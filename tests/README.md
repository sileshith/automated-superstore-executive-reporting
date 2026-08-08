# Tests

`execute_staging_validation.py` is the reproducible Phase 2 staging harness. It reads the authoritative workbook without modifying it, executes the approved staging rules, and writes a JSON intermediate for workbook construction and reconciliation.

The harness checks:

- exact schemas and row counts
- source and staging column counts
- duplicate and missing business keys
- Postal Code character preservation
- Sales and Profit totals
- date ranges and ship-date order
- discount, quantity, sales, and profit validity
- legacy margin reconciliation
- Returns uniqueness, indicator standardization, and unmatched Order IDs
- People Region uniqueness, manager completeness, and Region coverage

The workbook and documentation record the results. A true Power Query Refresh All test remains pending until the M definitions are embedded in desktop Excel.
