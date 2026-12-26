# Automated Executive Sales, Profitability, and Operations Reporting System

An Excel-based reporting system that transforms 9,994 Superstore order lines into governed executive KPIs, profitability diagnostics, interactive filters, and reproducible validation evidence.

![Executive dashboard showing validated KPIs, annual performance, state, category, region, segment, and shipping-mode results](assets/executive-dashboard-portfolio.png)

## Executive summary

This project goes beyond a static Excel dashboard. It implements a controlled reporting workflow with documented source grain, Power Query transformations, source-to-staging reconciliation, governed KPI definitions, validated PivotTables, formula-linked dashboards, and release-level integrity testing.

The final workbook supports two complementary decisions:

- **Executive performance:** How are Sales and Profit changing, and which regions, categories, segments, shipping modes, and states drive performance?
- **Profitability risk:** Which subcategories and discount bands create or destroy Profit, and where should management investigate?

## Headline results

| KPI | Validated result |
| --- | ---: |
| Total Sales | $2,297,200.8603 |
| Total Profit | $286,397.0217 |
| Profit Margin | 12.47% |
| Sales Lines | 9,994 |
| Distinct Orders | 5,009 |
| KPI controls | 11 of 11 PASS |

Profit Margin is governed as **Total Profit / Total Sales**, not as an unweighted average of row-level percentages.

## Key business findings

- Discount bands above 20% are associated with negative aggregate Profit in this dataset.
- The `>32-50%` and `>50%` discount bands generate the largest losses, approximately -$46,057 and -$76,559.
- The 0% and `>0-15%` bands remain profitable, approximately $320,988 and $10,448.
- Tables, Supplies, and Bookcases are loss-making subcategories and warrant pricing, cost, and discount-policy review.
- Profitability varies materially across regions and customer segments, making filtered diagnosis more useful than a company-wide average alone.
- East and West show no detectable difference in mean profit per order line ($32.14 vs $33.85, two-sided p = 0.76). See the [regional comparison](docs/regional_comparison.md).

These are descriptive associations, not causal claims. Recommended next steps are controlled pricing and discount tests, followed by monitoring of Profit, Profit Margin, and order volume.

### Decision evidence

| Business lens | Validated result |
| --- | ---: |
| Leading category by Sales | Technology — $836,154.03 |
| Leading region by Sales | West — $725,457.82 |
| Leading state by Sales | California — $457,687.63 Sales / $76,381.39 Profit |
| Second-leading state by Sales | New York — $310,876.27 Sales / $74,038.55 Profit |
| Largest positive subcategory | Copiers — $55,617.82 Profit |
| Largest loss-making subcategory | Tables — -$17,725.48 Profit |

![Loss-making subcategories: Tables, Bookcases, and Supplies](assets/loss-making-subcategories.png)

The loss chart deliberately shows aggregate Profit rather than implying causal product performance. Tables, Bookcases, and Supplies should be investigated by discount, region, segment, and cost-to-serve before any assortment decision.

## Dashboard views

### Executive dashboard

The executive view combines headline KPIs with annual trends and performance by category, region, subcategory, customer segment, ship mode, and top states. Region, Segment, Category, and Order Date controls provide interactive analysis.

### Profitability dashboard

![Profitability dashboard - KPI and diagnostic view](assets/profitability-dashboard-top.png)

![Profitability dashboard - regional, segment, and discount analysis](assets/profitability-dashboard-analysis.png)

The profitability view focuses on margin quality, discount exposure, loss-making subcategories, region, and customer segment. A dedicated filter workspace preserves a clean dashboard while supporting Region, Segment, Category, and Order Year selections.

## Architecture

```mermaid
flowchart LR
    A["Raw Superstore workbook"] --> B["Power Query staging"]
    B --> C["Quality and reconciliation controls"]
    C --> D["Fact and dimension layer"]
    D --> E["Governed KPI and aggregation layer"]
    E --> F["Validated PivotTables"]
    F --> G["Executive dashboard"]
    F --> H["Profitability dashboard"]
    C --> I["KPI Validation: 11/11 PASS"]
```

The implementation uses a Mac-compatible Excel architecture: Power Query, worksheet tables, standard PivotTables, formula-linked support tables, and explicit validation controls.

Release testing was performed in Excel for Mac. Windows compatibility was not independently certified.

## Workbook organization

Visible worksheets appear in presentation order:

1. `00_Portfolio_Guide`
2. `dash_Executive`
3. `dash_Profitability`
4. `KPI_Validation`
5. `pvt_Profitability`
6. `Control`

Technical staging, calculation, query, fact, dimension, aggregation, and supporting PivotTable sheets remain hidden but auditable.

## Data-quality and integrity controls

- Source and staging row counts reconcile at 9,994.
- Total Sales and Total Profit reconcile exactly within documented numerical tolerance.
- Source `Row ID` is unique and becomes the sales-line identifier.
- All 11 occurrences of postal code `05408` preserve the leading zero.
- No missing primary business identifiers were found.
- No invalid dates, quantities, discounts, Sales, or Profit values were found.
- All Returns order identifiers match the Orders source.
- Every sales region has an assigned regional manager.
- All 11 workbook KPI controls pass.
- All seven protected profitability PivotTables survived save, close, full Excel quit, and clean reopen testing.
- The final workbook opened without repair, recovery, or unreadable-content warnings.

See [final validation report](docs/final_validation_report.md) and [metric catalog](docs/metric_catalog.md).

## Reproduce the source validation

Requirements:

- Python 3.11+
- Dependencies in `requirements.txt`

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python tests/execute_staging_validation.py \
  "data/raw/Sample Superstore.xlsx" \
  "logs/staging_validation_results.json"
```

Expected result: `overall_status` equals `PASS` and all 25 source-to-staging checks pass.

The Python harness independently validates source schema, transformation rules, data types, data-quality conditions, and reconciliation totals. Desktop Excel is required to inspect embedded Power Query behavior, PivotTables, slicers, charts, and workbook presentation.

## Final deliverables

- [Certified Excel workbook](excel/Automated_Superstore_Executive_Reporting_PORTFOLIO_FINAL_POLISHED_2026-08-12.xlsx)
- [Portfolio case study](docs/portfolio_case_study.md)
- [Professional PDF report](reports/Automated_Superstore_Portfolio_Case_Study.pdf)
- [Visual portfolio case study](reports/Automated_Superstore_Executive_Reporting_Visual_Case_Study.pdf)
- [Editable visual case-study source](reports/Automated_Superstore_Executive_Reporting_Case_Study.pptx)
- [Final validation report](docs/final_validation_report.md)
- [Power Query definitions](power_query/)
- [Reproducible validation harness](tests/execute_staging_validation.py)
- [East vs West comparison and correction note](docs/regional_comparison.md)

## Limitations

- The dataset covers 2014-2017 and does not represent current operating performance.
- The analysis is descriptive; it does not establish that discounts cause losses.
- Business targets and external benchmarks were not supplied.
- External content is intentionally disabled when opening the portfolio workbook.
- Excel for Mac shaped the technical design and available automation surface.

## Repository map

```text
assets/       Portfolio screenshots
data/raw/     Authoritative source workbook
docs/         Case study, metrics, reconciliation, and validation evidence
excel/        Certified portfolio workbook
power_query/  Power Query M definitions
reports/      Professional report and visual portfolio case study
tests/        Reproducible validation harness
```

## License and data attribution

Project code and original documentation are released under the MIT License. The Sample Superstore workbook is included as demonstration data and remains subject to the terms of its original provider; the project license does not relicense third-party data.
