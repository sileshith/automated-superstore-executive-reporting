# Validation harness

`execute_staging_validation.py` independently reproduces the approved staging rules and validates source schema, row counts, identifiers, data types, financial totals, date logic, Postal Code preservation, Returns, and People coverage.

## Run

From the repository root:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python tests/execute_staging_validation.py \
  "data/raw/Sample Superstore.xlsx" \
  "logs/staging_validation_results.json"
```

Expected result: all 25 checks pass and `overall_status` is `PASS`.

To check the East vs West comparison against `Orders`:

```bash
python tests/verify_regional_comparison.py "data/raw/Sample Superstore.xlsx"
```

Expected result: all 11 checks pass.

The harness does not replace desktop Excel testing of Power Query refresh behavior, PivotTables, slicers, charts, formatting, or save/reopen integrity. Those results are documented in `docs/final_validation_report.md`.
