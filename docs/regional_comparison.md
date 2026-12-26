# East vs West profit comparison: correction

**Result: no detectable difference between East and West in mean profit per order line (two-sided p = 0.76).**

| | East | West |
| --- | ---: | ---: |
| Order lines | 2,848 | 3,203 |
| Mean profit per line | $32.14 | $33.85 |

The difference (East minus West) is -$1.71, with a 95% confidence interval from -$12.52 to $9.10. The test is an equal-variance two-sample t-test: t = -0.31, df = 6,049. Without assuming equal variances, p is also 0.76.

## What was wrong

The legacy `A_B_Test` sheet in `data/raw/Sample Superstore.xlsx` labelled 9,992 rows as "West". Those rows came from all four regions, including East. The sheet therefore compared East with almost the whole dataset (t = 0.69, p = 0.49).

On 2026-12-26 the West rows, group labels and test output were replaced with values recomputed from `Orders`. No other sheet in the workbook changed. The dashboards, KPIs and Power Query tables do not use this sheet, so they are unaffected.

## How to read it

- This is an observational comparison, not an A/B test. Orders were not randomly assigned to regions. The sheet name is kept only to match the source inventory.
- West leads in total Sales and total Profit because it has more order lines. This test found no evidence that its average line is more profitable.
- "No detectable difference" does not prove the regions are equal. The interval still allows a gap of several dollars either way.
- Lines within one order are related. Comparing profit per order gives the same conclusion (p = 0.87).
- An older project README, not published here, cited a "+23% West lift" and "ANOVA p = 0.0003" for regions. Neither figure could be reproduced, and they should not be used.

## Reproduce

```bash
python tests/verify_regional_comparison.py "data/raw/Sample Superstore.xlsx"
```
