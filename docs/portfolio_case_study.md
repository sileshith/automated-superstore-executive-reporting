# Portfolio Case Study

## Automated Executive Sales, Profitability, and Operations Reporting System

### Situation

The source was a legacy Superstore workbook containing 9,994 order-line transactions across 2014-2017. It included useful analysis assets but lacked a controlled path from raw data to governed executive reporting.

### Business problem

Leadership needs more than a Sales total. The reporting system must answer:

- How are Sales and Profit changing over time?
- Which regions, categories, segments, shipping modes, and states drive performance?
- Which subcategories and discount levels are profitable or loss-making?
- Can every headline KPI be reconciled to the transaction-level source?

### Approach

The project was delivered as a layered Excel reporting system:

1. Inventory the source workbook and establish authoritative grain.
2. Stage Orders, Returns, and People through documented Power Query logic.
3. Reconcile schema, row counts, identifiers, data types, and financial totals.
4. Build fact, dimension, aggregation, and reporting layers compatible with Excel for Mac.
5. Define governed KPIs, including Profit Margin as Total Profit divided by Total Sales.
6. Build and validate PivotTables and formula-linked dashboard support tables.
7. Create complementary Executive and Profitability dashboards.
8. Add KPI validation, technical controls, navigation, filter guidance, and release testing.

### Technical architecture

```text
Source workbook
  -> Power Query staging
  -> Data-quality exceptions and reconciliation
  -> Fact and dimension layer
  -> Governed aggregations and KPI calculations
  -> Validated PivotTables
  -> Formula support layer
  -> Executive and Profitability dashboards
```

### Governed results

| Measure | Result |
| --- | ---: |
| Total Sales | $2,297,200.8603 |
| Total Profit | $286,397.0217 |
| Profit Margin | 12.4672% |
| Sales Lines | 9,994 |
| Distinct Orders | 5,009 |

All 11 workbook KPI validation controls return `PASS`.

### Key findings

1. **High-discount bands are the principal profitability risk.** Aggregate Profit becomes negative above the `>15-20%` band. The `>32-50%` and `>50%` bands generate approximately -$46,057 and -$76,559.
2. **No-discount orders fund most of the profit pool.** The 0% band contributes approximately $320,988 in Profit; the `>0-15%` band remains positive at approximately $10,448.
3. **Three subcategories report aggregate losses.** Tables (-$17,725.48), Bookcases (-$3,472.56), and Supplies (-$1,189.10) merit targeted pricing, cost, discount, and product-mix investigation.
4. **Technology leads category Sales.** Technology contributes $836,154.03, compared with $741,999.80 for Furniture and $719,047.03 for Office Supplies.
5. **Sales and Profit are geographically concentrated.** The West leads regional Sales at $725,457.82. California contributes $457,687.63 in Sales and $76,381.39 in Profit; New York contributes $310,876.27 in Sales and $74,038.55 in Profit.
6. **Profitability is uneven across business dimensions.** Region and customer-segment comparisons show that company-wide averages conceal meaningful differences.

### Recommendations

- Establish approval thresholds for discounts above 20%.
- Review loss-making subcategories by Region, Segment, and Order Year before changing pricing.
- Test reduced discounts on a controlled subset of affected orders.
- Monitor Profit, Profit Margin, order volume, and customer retention together to avoid optimizing margin at the expense of demand.
- Add targets and external benchmarks when business-approved thresholds become available.

These recommendations are hypotheses for controlled testing; the descriptive dataset does not establish causality.

### Quality controls

- 25 independent source-to-staging checks passed.
- Workbook reconciliation controls passed.
- Postal code `05408` retained its leading zero in all 11 rows.
- No invalid identifiers, dates, quantities, discounts, Sales, or Profit values were found.
- Seven protected profitability PivotTables passed controlled save and clean-reopen testing.
- Formula and chart-source scans returned zero errors.
- External content remained disabled throughout final publication testing.
- Release integrity testing was performed in Excel for Mac; Windows compatibility was not independently certified.

### Outcome

The final deliverable is a portfolio-ready Excel reporting system that demonstrates data preparation, dimensional thinking, KPI governance, data-quality validation, dashboard design, business interpretation, and release control in a single auditable project.

### Limitations

- The data ends in 2017 and is intended for portfolio demonstration.
- Findings are descriptive rather than causal.
- Business targets, product costs beyond recorded Profit, and external benchmarks were not provided.
- Excel for Mac constrained the modeling and automation options available.
