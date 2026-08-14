# Metric Catalog

## Status

This catalog records the governed metric definitions implemented and validated through Phase 4.

The Excel for Mac implementation uses Power Query tables, worksheet formulas, and standard PivotTables. Equivalent DAX definitions are retained as future migration specifications for Power Pivot or Power BI.

All 11 executive KPIs were validated on the `KPI_Validation` worksheet. Each calculated value reconciled with its independently established expected value and received a `PASS` result.

## Total Sales

| Attribute               | Definition                                                             |
| ----------------------- | ---------------------------------------------------------------------- |
| Metric name             | Total Sales                                                            |
| Business purpose        | Measure total revenue generated from sales lines                       |
| Definition              | Sum of `Sales`                                                         |
| Current Excel formula   | `=SUM(rpt_SalesAnalysis[Sales])`                                       |
| Future DAX equivalent   | `SUM(fact_Sales[Sales])`                                               |
| Source                  | `rpt_SalesAnalysis[Sales]`, derived from `stg_Orders[Sales]`           |
| Filter and date logic   | Responds to the active report and date-filter context                  |
| Format and unit         | Currency                                                               |
| Reconciliation baseline | $2,297,200.8603                                                        |
| Validation method       | Compare the unfiltered calculation with the authoritative source total |
| Implementation status   | Implemented and validated in Phase 4                                   |
| Report location         | `KPI_Validation` worksheet                                             |
| Notes and limitations   | Refund adjustments are not represented separately in the source data   |

## Total Profit

| Attribute               | Definition                                                             |
| ----------------------- | ---------------------------------------------------------------------- |
| Metric name             | Total Profit                                                           |
| Business purpose        | Measure total profit generated from sales lines                        |
| Definition              | Sum of `Profit`                                                        |
| Current Excel formula   | `=SUM(rpt_SalesAnalysis[Profit])`                                      |
| Future DAX equivalent   | `SUM(fact_Sales[Profit])`                                              |
| Source                  | `rpt_SalesAnalysis[Profit]`, derived from `stg_Orders[Profit]`         |
| Filter and date logic   | Responds to the active report and date-filter context                  |
| Format and unit         | Currency                                                               |
| Reconciliation baseline | $286,397.0217                                                          |
| Validation method       | Compare the unfiltered calculation with the authoritative source total |
| Implementation status   | Implemented and validated in Phase 4                                   |
| Report location         | `KPI_Validation` worksheet                                             |
| Notes and limitations   | Negative values represent loss-making sales lines                      |

## Profit Margin

| Attribute               | Definition                                                                                                                |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| Metric name             | Profit Margin                                                                                                             |
| Business purpose        | Measure profit as a percentage of sales                                                                                   |
| Definition              | Total Profit divided by Total Sales                                                                                       |
| Current Excel formula   | `=IFERROR(Total Profit/Total Sales,0)`                                                                                    |
| Future DAX equivalent   | `DIVIDE([Total Profit], [Total Sales])`                                                                                   |
| Source                  | Governed Total Profit and Total Sales calculations                                                                        |
| Filter and date logic   | Responds to the active report and date-filter context                                                                     |
| Format and unit         | Percentage                                                                                                                |
| Reconciliation baseline | 12.4672172403%                                                                                                            |
| Validation method       | Compare Total Profit divided by Total Sales with the independently established baseline                                   |
| Implementation status   | Implemented and validated in Phase 4                                                                                      |
| Report location         | `KPI_Validation` worksheet                                                                                                |
| Notes and limitations   | Do not average `LegacyProfitMargin`. The governed aggregate margin is calculated from total profit divided by total sales |

## Sales-Line Count

| Attribute               | Definition                                                                                         |
| ----------------------- | -------------------------------------------------------------------------------------------------- |
| Metric name             | Sales-Line Count                                                                                   |
| Business purpose        | Measure the number of individual product-level transaction records                                 |
| Definition              | Count the rows in the reporting-ready sales table                                                  |
| Current Excel formula   | `=ROWS(rpt_SalesAnalysis[SalesLineID])`                                                            |
| Future DAX equivalent   | `COUNTROWS(fact_Sales)`                                                                            |
| Source                  | `rpt_SalesAnalysis[SalesLineID]`                                                                   |
| Filter and date logic   | Responds to the active report and date-filter context                                              |
| Format and unit         | Whole-number sales lines                                                                           |
| Reconciliation baseline | 9,994                                                                                              |
| Validation method       | Compare the reporting-table row count with the authoritative source row count                      |
| Implementation status   | Implemented and validated in Phase 4                                                               |
| Report location         | `KPI_Validation` worksheet                                                                         |
| Notes and limitations   | A sales line represents one product line within an order. It does not represent one complete order |

## Unique Order Count

| Attribute               | Definition                                                                          |
| ----------------------- | ----------------------------------------------------------------------------------- |
| Metric name             | Unique Order Count                                                                  |
| Business purpose        | Measure the number of distinct customer orders                                      |
| Definition              | Sum `OrderCount` from the order-level table, where each order appears once          |
| Current Excel formula   | `=SUM(agg_OrderMetrics[OrderCount])`                                                |
| Future DAX equivalent   | `DISTINCTCOUNT(fact_Sales[OrderID])`                                                |
| Source                  | `agg_OrderMetrics[OrderCount]`                                                      |
| Filter and date logic   | Responds to the active report and order-date filter context                         |
| Format and unit         | Whole-number orders                                                                 |
| Reconciliation baseline | 5,009                                                                               |
| Validation method       | Compare the calculated value with the number of rows in the one-row-per-order table |
| Implementation status   | Implemented and validated in Phase 4                                                |
| Report location         | `KPI_Validation` worksheet                                                          |
| Notes and limitations   | Orders must be counted distinctly because one order can contain several sales lines |

## Returned Order Count

| Attribute               | Definition                                                                                 |
| ----------------------- | ------------------------------------------------------------------------------------------ |
| Metric name             | Returned Order Count                                                                       |
| Business purpose        | Measure how many distinct orders were identified as returned                               |
| Definition              | Sum `ReturnedOrderCount` from the order-level table                                        |
| Current Excel formula   | `=SUM(agg_OrderMetrics[ReturnedOrderCount])`                                               |
| Future DAX equivalent   | `CALCULATE(DISTINCTCOUNT(fact_Sales[OrderID]), fact_Sales[IsReturned] = TRUE())`           |
| Source                  | `agg_OrderMetrics[ReturnedOrderCount]`, derived by matching orders with the Returns source |
| Filter and date logic   | Responds to the active report and order-date filter context                                |
| Format and unit         | Whole-number returned orders                                                               |
| Reconciliation baseline | 296                                                                                        |
| Validation method       | Compare the result with the 296 unique returned Order IDs in the source                    |
| Implementation status   | Implemented and validated in Phase 4                                                       |
| Report location         | `KPI_Validation` worksheet                                                                 |
| Notes and limitations   | This metric counts returned orders, not returned sales lines or returned units             |

## Return Rate

| Attribute               | Definition                                                                                          |
| ----------------------- | --------------------------------------------------------------------------------------------------- |
| Metric name             | Return Rate                                                                                         |
| Business purpose        | Measure the percentage of distinct orders identified as returned                                    |
| Definition              | Returned Order Count divided by Unique Order Count                                                  |
| Current Excel formula   | `=IFERROR(Returned Order Count/Unique Order Count,0)`                                               |
| Future DAX equivalent   | `DIVIDE([Returned Order Count], [Unique Order Count])`                                              |
| Source                  | Governed Returned Order Count and Unique Order Count calculations                                   |
| Filter and date logic   | Responds to the active report and order-date filter context                                         |
| Format and unit         | Percentage                                                                                          |
| Reconciliation baseline | 5.909363146%                                                                                        |
| Validation method       | Divide 296 returned orders by 5,009 unique orders and compare with the expected value               |
| Implementation status   | Implemented and validated in Phase 4                                                                |
| Report location         | `KPI_Validation` worksheet                                                                          |
| Notes and limitations   | The rate is order-based. It is not calculated from the percentage of sales lines marked as returned |

## Average Order Value

| Attribute               | Definition                                                                                       |
| ----------------------- | ------------------------------------------------------------------------------------------------ |
| Metric name             | Average Order Value                                                                              |
| Business purpose        | Measure the average sales revenue generated by a distinct order                                  |
| Definition              | Average of `OrderSales` in the one-row-per-order table                                           |
| Current Excel formula   | `=AVERAGE(agg_OrderMetrics[OrderSales])`                                                         |
| Future DAX equivalent   | `DIVIDE([Total Sales], [Unique Order Count])`                                                    |
| Source                  | `agg_OrderMetrics[OrderSales]`                                                                   |
| Filter and date logic   | Responds to the active report and order-date filter context                                      |
| Format and unit         | Currency per order                                                                               |
| Reconciliation baseline | $458.6146657                                                                                     |
| Validation method       | Compare the average of order-level sales with Total Sales divided by Unique Order Count          |
| Implementation status   | Implemented and validated in Phase 4                                                             |
| Report location         | `KPI_Validation` worksheet                                                                       |
| Notes and limitations   | This metric must be calculated at the order level because orders can contain several sales lines |

## Average Shipping Time

| Attribute               | Definition                                                                                    |
| ----------------------- | --------------------------------------------------------------------------------------------- |
| Metric name             | Average Shipping Time                                                                         |
| Business purpose        | Measure the average number of days between order placement and shipment                       |
| Definition              | Average of `ShippingDays` in the one-row-per-order table                                      |
| Current Excel formula   | `=AVERAGE(agg_OrderMetrics[ShippingDays])`                                                    |
| Future DAX equivalent   | `AVERAGEX(agg_OrderMetrics, agg_OrderMetrics[ShippingDays])`                                  |
| Source                  | `agg_OrderMetrics[ShippingDays]`, derived from `ShipDate - OrderDate`                         |
| Filter and date logic   | Responds to the active report and order-date filter context                                   |
| Format and unit         | Days, displayed with two decimal places                                                       |
| Reconciliation baseline | 3.957476542 days                                                                              |
| Validation method       | Compare the average order-level shipping duration with the independently established baseline |
| Implementation status   | Implemented and validated in Phase 4                                                          |
| Report location         | `KPI_Validation` worksheet                                                                    |
| Notes and limitations   | The metric measures elapsed calendar days and does not exclude weekends or holidays           |

## Units Sold

| Attribute               | Definition                                                                                 |
| ----------------------- | ------------------------------------------------------------------------------------------ |
| Metric name             | Units Sold                                                                                 |
| Business purpose        | Measure the total quantity of products sold                                                |
| Definition              | Sum of `Quantity` across all sales lines                                                   |
| Current Excel formula   | `=SUM(rpt_SalesAnalysis[Quantity])`                                                        |
| Future DAX equivalent   | `SUM(fact_Sales[Quantity])`                                                                |
| Source                  | `rpt_SalesAnalysis[Quantity]`, derived from `stg_Orders[Quantity]`                         |
| Filter and date logic   | Responds to the active report and date-filter context                                      |
| Format and unit         | Whole-number units                                                                         |
| Reconciliation baseline | 37,873                                                                                     |
| Validation method       | Compare the calculated quantity with the authoritative source total                        |
| Implementation status   | Implemented and validated in Phase 4                                                       |
| Report location         | `KPI_Validation` worksheet                                                                 |
| Notes and limitations   | Units Sold measures product quantity. It does not measure distinct products or sales lines |

## Unique Customer Count

| Attribute               | Definition                                                                                                                                                         |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Metric name             | Unique Customer Count                                                                                                                                              |
| Business purpose        | Measure the number of distinct customers represented in the sales data                                                                                             |
| Definition              | Count the customer records in the governed customer dimension                                                                                                      |
| Current Excel formula   | `=ROWS(dim_Customer[CustomerKey])`                                                                                                                                 |
| Future DAX equivalent   | `DISTINCTCOUNT(fact_Sales[CustomerKey])`                                                                                                                           |
| Source                  | `dim_Customer[CustomerKey]`                                                                                                                                        |
| Filter and date logic   | The current unfiltered worksheet validation measures all customers in the model. Dashboard implementations should count customers within the active report context |
| Format and unit         | Whole-number customers                                                                                                                                             |
| Reconciliation baseline | 793                                                                                                                                                                |
| Validation method       | Compare the customer-dimension row count with the established distinct-customer count                                                                              |
| Implementation status   | Implemented and validated in Phase 4                                                                                                                               |
| Report location         | `KPI_Validation` worksheet                                                                                                                                         |
| Notes and limitations   | The dimension contains one governed record for each distinct customer identity                                                                                     |

## Legacy Profit Margin

`LegacyProfitMargin` is a source-derived row-level field calculated as `Profit / Sales`. It is retained for reconciliation and historical reference, but it is not an approved executive aggregate measure.

Its unweighted source average is 12.0313929721%. This differs from the governed Profit Margin of 12.4672172403% because a simple average gives every sales line equal influence regardless of its sales value.

The approved Profit Margin is calculated as total profit divided by total sales.

## Phase 4 Validation Summary

The following 11 KPIs were implemented and validated on the `KPI_Validation` worksheet:

| KPI                   | Validated baseline | Status |
| --------------------- | -----------------: | ------ |
| Total Sales           |      $2,297,200.86 | PASS   |
| Total Profit          |        $286,397.02 | PASS   |
| Profit Margin         |             12.47% | PASS   |
| Sales-Line Count      |              9,994 | PASS   |
| Unique Order Count    |              5,009 | PASS   |
| Returned Order Count  |                296 | PASS   |
| Return Rate           |              5.91% | PASS   |
| Average Order Value   |            $458.61 | PASS   |
| Average Shipping Time |          3.96 days | PASS   |
| Units Sold            |             37,873 | PASS   |
| Unique Customer Count |                793 | PASS   |

The validation confirms that the KPI layer preserves the governed business rules established during data preparation and modeling. Order-based measures use the one-row-per-order table, while transaction-based measures use the sales-line reporting table.

## Metrics Reserved for Later Phases

The following metrics remain candidates for later development and require additional time-series or business-rule validation:

* Sales per Customer
* Average Discount Rate
* Year-over-Year Sales Growth
* Year-over-Year Profit Growth
* Sales Target Variance
* Profit Target Variance

These metrics must be documented in this catalog before they are used in the executive dashboard.
