# stg_Orders Power Query staging specification

Status: revised and execution-tested against the authoritative source.

## Verified source

- Workbook: `data/raw/Sample Superstore.xlsx`
- Worksheet: `Orders`
- Excel Table: `Table1`
- Source table range: `A1:V9995`
- Source rows: 9,994 data rows
- Table columns: 22
- Staging output columns: 22
- Original transaction fields: 21, from `Row ID` through `Profit`
- Preserved legacy calculation: source `Profit Margin`, renamed `LegacyProfitMargin`

## Required parameter

Create a Power Query text parameter named `pSourceWorkbookPath`. Do not store a personal absolute path in Git.

## Transformation

1. Open the workbook through the parameter.
2. Select the verified Excel Table `Table1`.
3. Fail if any of the 22 verified columns is missing or if an unexpected column is added.
4. Rename source `Profit Margin` to `LegacyProfitMargin`.
5. Preserve all 21 original fields in their verified order.
6. Apply explicit types. Convert Postal Code to text before other typing so `05408` is preserved.
7. Retain `LegacyProfitMargin` in staging only. Do not use it in executive reporting.

## Baseline validation

- Row count: 9,994
- Required source columns: 22 of 22 present
- Staging columns: 22
- Duplicate Row IDs: 0
- Missing Row ID, Order ID, Customer ID, or Product ID: 0
- Total Sales: 2,297,200.8603
- Total Profit: 286,397.0217

## Profit-margin governance

`LegacyProfitMargin` is a source-derived row calculation equal to `Profit / Sales` for an individual order line. Its unweighted average answers what the average line-level margin is when every line receives equal weight.

The future governed analytical measure is:

```DAX
Profit Margin % :=
DIVIDE(
    [Total Profit],
    [Total Sales]
)
```

This aggregate ratio weights each line by Sales and is the correct executive reporting margin. Do not average `LegacyProfitMargin`.

The query text is in `stg_Orders.pq`.
