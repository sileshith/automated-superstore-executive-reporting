# Metric Catalog

## Status

This catalog records the governed metric definitions approved during Phase 2.

The definitions and source fields below are established, but the corresponding DAX measures have not yet been created or validated in the production Excel workbook. Additional metrics will be added after the curated model, relationships, and reporting requirements are confirmed.

## Total Sales

| Attribute | Definition |
| --- | --- |
| Metric name | Total Sales |
| Business purpose | Measure total revenue generated from sales lines |
| Definition | Sum of `Sales` |
| Intended DAX | `SUM(FactSales[Sales])` |
| Source | Future `FactSales[Sales]`, derived from `stg_Orders[Sales]` |
| Filter and date logic | Responds to the active report and date-filter context |
| Format and unit | Currency |
| Source reconciliation baseline | $2,297,200.8603 |
| Validation method | Compare the unfiltered measure with the authoritative source total |
| Implementation status | Defined, not yet created or validated in Excel |
| Notes and limitations | Refund adjustments are not represented in the source data |

## Total Profit

| Attribute | Definition |
| --- | --- |
| Metric name | Total Profit |
| Business purpose | Measure total profit generated from sales lines |
| Definition | Sum of `Profit` |
| Intended DAX | `SUM(FactSales[Profit])` |
| Source | Future `FactSales[Profit]`, derived from `stg_Orders[Profit]` |
| Filter and date logic | Responds to the active report and date-filter context |
| Format and unit | Currency |
| Source reconciliation baseline | $286,397.0217 |
| Validation method | Compare the unfiltered measure with the authoritative source total |
| Implementation status | Defined, not yet created or validated in Excel |
| Notes and limitations | Negative values represent loss-making sales lines |

## Profit Margin

| Attribute | Definition |
| --- | --- |
| Metric name | Profit Margin |
| Business purpose | Measure profit as a percentage of Sales |
| Definition | Total Profit divided by Total Sales |
| Intended DAX | `DIVIDE([Total Profit], [Total Sales])` |
| Source | Governed measures `[Total Profit]` and `[Total Sales]` |
| Filter and date logic | Responds to the active report and date-filter context |
| Format and unit | Percentage |
| Source reconciliation baseline | 12.4672172403% |
| Validation method | Compare the unfiltered measure with Total Profit divided by Total Sales and the sales-weighted legacy result |
| Implementation status | Defined, not yet created or validated in Excel |
| Notes and limitations | Do not average `LegacyProfitMargin`. That field is retained only for reconciliation |

## Legacy Profit Margin

`LegacyProfitMargin` is a source-derived row-level field calculated as `Profit / Sales`. It is not an approved executive aggregate measure.

Its unweighted source average is 12.0313929721%. This value differs from the governed aggregate Profit Margin because a simple average gives every sales line equal influence regardless of its Sales value.

## Metrics awaiting model and business-rule confirmation

The following candidate metrics must not be finalized until the curated model and reporting rules are approved:

- Order Count
- Returned Order Count
- Return Rate
- Average Order Value
- Sales per Customer
- Quantity Sold
- Discount Rate
- Year-over-Year Sales Growth
- Year-over-Year Profit Growth

Returned-order measures must count distinct `Order ID` values because the future `IsReturned` field will repeat across all sales lines belonging to the same returned order.

## Required entry format for future metrics

For every additional metric, record:

- Metric name
- Business purpose
- Definition
- Intended DAX formula
- Source table and fields
- Filter and date logic
- Format and unit
- Reconciliation baseline, when available
- Validation method
- Implementation status
- Owner or report location
- Notes and limitations
