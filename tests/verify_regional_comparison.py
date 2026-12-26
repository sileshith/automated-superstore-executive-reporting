"""Check the East vs West sheet against the Orders source.

Usage: python tests/verify_regional_comparison.py "data/raw/Sample Superstore.xlsx"

Recomputes the equal-variance two-sample t-test from `Orders` and compares it with
the values stored in `A_B_Test`. Exits with status 1 on any mismatch.
"""
import math
import sys
from collections import defaultdict

from openpyxl import load_workbook


def two_sided_p(t, df, steps=20000):
    """Two-sided Student t p-value by Simpson integration."""
    t = abs(t)
    c = math.exp(math.lgamma((df + 1) / 2) - math.lgamma(df / 2)) / math.sqrt(df * math.pi)
    h = t / steps
    total = sum((1 if i in (0, steps) else 4 if i % 2 else 2) * (1 + (i * h) ** 2 / df) ** (-(df + 1) / 2)
                for i in range(steps + 1))
    return 1 - 2 * c * total * h / 3


def summary(values):
    n = len(values)
    mean = math.fsum(values) / n
    return n, mean, math.fsum((v - mean) ** 2 for v in values) / (n - 1)


def main(path):
    book = load_workbook(path, read_only=True, data_only=True)
    rows = book["Orders"].iter_rows(values_only=True)
    header = next(rows)
    region, profit = header.index("Region"), header.index("Profit")
    source = defaultdict(list)
    for row in rows:
        if row[region]:
            source[row[region]].append(row[profit])

    sheet, label, stored = defaultdict(list), None, {}
    for i, row in enumerate(book["A_B_Test"].iter_rows(min_row=2, max_col=7, values_only=True)):
        label = row[0] or label
        if row[1] is not None:
            sheet[label].append(row[1])
        if len(row) > 5 and row[5] is not None:
            stored[row[4]] = row[5:7]

    n1, m1, v1 = summary(source["East"])
    n2, m2, v2 = summary(source["West"])
    df = n1 + n2 - 2
    pooled = ((n1 - 1) * v1 + (n2 - 1) * v2) / df
    t = (m1 - m2) / math.sqrt(pooled * (1 / n1 + 1 / n2))
    p = two_sided_p(t, df)

    def same_rows(a, b):
        """Equal to within floating-point noise, in the same order."""
        return len(a) == len(b) and all(abs(x - y) < 1e-9 for x, y in zip(a, b))

    def close(a, b):
        return math.isclose(a, b, rel_tol=1e-6, abs_tol=1e-9)

    checks = {
        "East rows match Orders": same_rows(sheet["East"], source["East"]),
        "West rows match Orders": same_rows(sheet["West"], source["West"]),
        "Only East and West are present": set(sheet) == {"East", "West"},
        "Means": close(stored["Mean"][0], m1) and close(stored["Mean"][1], m2),
        "Variances": close(stored["Variance"][0], v1) and close(stored["Variance"][1], v2),
        "Observations": tuple(stored["Observations"]) == (n1, n2),
        "Pooled variance": close(stored["Pooled Variance"][0], pooled),
        "Degrees of freedom": stored["df"][0] == df,
        "t statistic": close(stored["t Stat"][0], t),
        "One-tail p": close(stored["P(T<=t) one-tail"][0], p / 2),
        "Two-tail p": close(stored["P(T<=t) two-tail"][0], p),
    }
    for name, ok in checks.items():
        print(("PASS" if ok else "FAIL"), name)
    print(f"East n={n1} mean={m1:.4f}; West n={n2} mean={m2:.4f}; t={t:.4f}; two-sided p={p:.4f}")
    return 0 if all(checks.values()) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
