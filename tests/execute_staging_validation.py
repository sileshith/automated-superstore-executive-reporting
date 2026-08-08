#!/usr/bin/env python3
"""Execute the approved staging transformations and reconciliation checks.

This script is the reproducible, non-Excel validation harness for Phase 2. It
does not modify the source workbook. The generated JSON is an intermediate used
to build and verify the production Excel workbook.
"""

from __future__ import annotations

import argparse
import json
import math
import re
from collections import Counter, defaultdict
from datetime import date, datetime
from decimal import Decimal
from pathlib import Path
from typing import Any

from openpyxl import load_workbook


ORDER_SOURCE_COLUMNS = [
    "Row ID",
    "Order ID",
    "Order Date",
    "Ship Date",
    "Ship Mode",
    "Customer ID",
    "Customer Name",
    "Segment",
    "Country",
    "City",
    "State",
    "Postal Code",
    "Region",
    "Product ID",
    "Category",
    "Sub-Category",
    "Product Name",
    "Sales",
    "Quantity",
    "Discount",
    "Profit",
    "Profit Margin",
]

ORDER_STAGING_COLUMNS = ORDER_SOURCE_COLUMNS[:-1] + ["LegacyProfitMargin"]
RETURNS_SOURCE_COLUMNS = ["Returned", "Order ID"]
PEOPLE_SOURCE_COLUMNS = ["Person", "Region"]

BASELINES = {
    "source_rows": 9994,
    "source_business_columns": 21,
    "source_table_columns": 22,
    "total_sales": Decimal("2297200.8603"),
    "total_profit": Decimal("286397.0217"),
}


def decimal_value(value: Any) -> Decimal | None:
    if value is None or isinstance(value, bool):
        return None
    if isinstance(value, Decimal):
        return value
    if isinstance(value, (int, float)) and math.isfinite(float(value)):
        return Decimal(str(value))
    try:
        return Decimal(str(value).strip())
    except Exception:
        return None


def date_value(value: Any) -> date | None:
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    return None


def exact_text(value: Any) -> str | None:
    if value is None:
        return None
    if isinstance(value, bool):
        return "TRUE" if value else "FALSE"
    if isinstance(value, int):
        return str(value)
    if isinstance(value, float) and value.is_integer():
        return str(int(value))
    return str(value)


def cleaned_text(value: Any) -> str | None:
    text = exact_text(value)
    if text is None:
        return None
    cleaned = re.sub(r"\s+", " ", text).strip()
    return cleaned or None


def json_value(value: Any) -> Any:
    if isinstance(value, (datetime, date)):
        return value.isoformat()
    if isinstance(value, Decimal):
        return float(value)
    return value


def add_exception(
    exceptions: list[dict[str, Any]],
    source_row: int,
    row_id: Any,
    rule_code: str,
    field_name: str,
    source_value: Any,
    detail: str,
) -> None:
    exceptions.append(
        {
            "SourceRow": source_row,
            "Row ID": row_id,
            "RuleCode": rule_code,
            "FieldName": field_name,
            "SourceValue": json_value(source_value),
            "Detail": detail,
        }
    )


def analyze(source_path: Path) -> dict[str, Any]:
    values_book = load_workbook(source_path, read_only=True, data_only=True)
    formulas_book = load_workbook(source_path, read_only=True, data_only=False)

    orders_sheet = values_book["Orders"]
    source_headers = [cell.value for cell in orders_sheet[1][:22]]
    if source_headers != ORDER_SOURCE_COLUMNS:
        raise ValueError(
            "Orders schema mismatch. "
            f"Expected {ORDER_SOURCE_COLUMNS!r}, found {source_headers!r}."
        )

    staged_orders: list[list[Any]] = []
    source_postal_text: list[str | None] = []
    row_ids: list[Any] = []
    order_ids: list[Any] = []
    customer_ids: list[Any] = []
    product_ids: list[Any] = []
    source_order_product_pairs: list[tuple[Any, Any]] = []
    order_dates: list[date] = []
    ship_dates: list[date] = []
    sales_values: list[Decimal] = []
    profit_values: list[Decimal] = []
    legacy_margins: list[Decimal] = []
    row_margin_differences: list[Decimal] = []
    exceptions: list[dict[str, Any]] = []
    type_profiles: dict[str, Counter[str]] = {
        header: Counter() for header in ORDER_SOURCE_COLUMNS
    }

    raw_rows: list[tuple[int, list[Any]]] = []
    for source_row, row in enumerate(
        orders_sheet.iter_rows(min_row=2, max_col=22, values_only=True), start=2
    ):
        values = list(row)
        if all(value is None for value in values):
            continue
        raw_rows.append((source_row, values))
        for header, value in zip(ORDER_SOURCE_COLUMNS, values):
            if value is None:
                kind = "null"
            elif isinstance(value, bool):
                kind = "boolean"
            elif isinstance(value, datetime):
                kind = "datetime"
            elif isinstance(value, date):
                kind = "date"
            elif isinstance(value, int):
                kind = "integer"
            elif isinstance(value, float):
                kind = "decimal"
            elif isinstance(value, str):
                kind = "text"
            else:
                kind = type(value).__name__
            type_profiles[header][kind] += 1

        source_postal_text.append(exact_text(values[11]))
        staged_values = values[:21] + [values[21]]
        staged_values[11] = exact_text(staged_values[11])
        staged_orders.append([json_value(value) for value in staged_values])

        row_ids.append(values[0])
        order_ids.append(values[1])
        customer_ids.append(values[5])
        product_ids.append(values[13])
        source_order_product_pairs.append((values[1], values[13]))

    row_id_counts = Counter(value for value in row_ids if value is not None)
    duplicate_row_ids = {key for key, count in row_id_counts.items() if count > 1}

    for source_row, values in raw_rows:
        row_id = values[0]
        order_id = cleaned_text(values[1])
        customer_id = cleaned_text(values[5])
        product_id = cleaned_text(values[13])
        order_date = date_value(values[2])
        ship_date = date_value(values[3])
        sales = decimal_value(values[17])
        quantity = decimal_value(values[18])
        discount = decimal_value(values[19])
        profit = decimal_value(values[20])
        legacy_margin = decimal_value(values[21])

        if row_id is None:
            add_exception(
                exceptions,
                source_row,
                row_id,
                "MISSING_ROW_ID",
                "Row ID",
                values[0],
                "Row ID is required.",
            )
        elif row_id in duplicate_row_ids:
            add_exception(
                exceptions,
                source_row,
                row_id,
                "DUPLICATE_ROW_ID",
                "Row ID",
                values[0],
                "Row ID must be unique at order-line grain.",
            )
        if order_id is None:
            add_exception(
                exceptions,
                source_row,
                row_id,
                "MISSING_ORDER_ID",
                "Order ID",
                values[1],
                "Order ID is required.",
            )
        if customer_id is None:
            add_exception(
                exceptions,
                source_row,
                row_id,
                "MISSING_CUSTOMER_ID",
                "Customer ID",
                values[5],
                "Customer ID is required.",
            )
        if product_id is None:
            add_exception(
                exceptions,
                source_row,
                row_id,
                "MISSING_PRODUCT_ID",
                "Product ID",
                values[13],
                "Product ID is required.",
            )
        if order_date is None:
            add_exception(
                exceptions,
                source_row,
                row_id,
                "INVALID_ORDER_DATE",
                "Order Date",
                values[2],
                "Order Date must be a non-null date.",
            )
        else:
            order_dates.append(order_date)
        if ship_date is None:
            add_exception(
                exceptions,
                source_row,
                row_id,
                "INVALID_SHIP_DATE",
                "Ship Date",
                values[3],
                "Ship Date must be a non-null date.",
            )
        else:
            ship_dates.append(ship_date)
        if order_date is not None and ship_date is not None and ship_date < order_date:
            add_exception(
                exceptions,
                source_row,
                row_id,
                "SHIP_DATE_BEFORE_ORDER_DATE",
                "Ship Date",
                values[3],
                "Ship Date cannot be earlier than Order Date.",
            )
        if sales is None or sales <= 0:
            add_exception(
                exceptions,
                source_row,
                row_id,
                "INVALID_SALES",
                "Sales",
                values[17],
                "Sales must be numeric and greater than zero.",
            )
        else:
            sales_values.append(sales)
        if quantity is None or quantity <= 0 or quantity != quantity.to_integral_value():
            add_exception(
                exceptions,
                source_row,
                row_id,
                "INVALID_QUANTITY",
                "Quantity",
                values[18],
                "Quantity must be a positive whole number.",
            )
        if discount is None or discount < 0 or discount > 1:
            add_exception(
                exceptions,
                source_row,
                row_id,
                "INVALID_DISCOUNT",
                "Discount",
                values[19],
                "Discount must be between 0 and 1 inclusive.",
            )
        if profit is None:
            add_exception(
                exceptions,
                source_row,
                row_id,
                "INVALID_PROFIT",
                "Profit",
                values[20],
                "Profit must be numeric. Negative profit is valid and represents a loss.",
            )
        else:
            profit_values.append(profit)
        if legacy_margin is None:
            add_exception(
                exceptions,
                source_row,
                row_id,
                "INVALID_LEGACY_MARGIN",
                "Profit Margin",
                values[21],
                "The source legacy margin must be numeric for reconciliation.",
            )
        else:
            legacy_margins.append(legacy_margin)
        if sales not in (None, Decimal("0")) and profit is not None and legacy_margin is not None:
            row_margin_differences.append(abs(legacy_margin - (profit / sales)))

    staged_postal_text = [row[11] for row in staged_orders]
    postal_mismatch_count = sum(
        1 for source_value, staged_value in zip(source_postal_text, staged_postal_text)
        if source_value != staged_value
    )
    postal_05408_source = sum(1 for value in source_postal_text if value == "05408")
    postal_05408_staging = sum(1 for value in staged_postal_text if value == "05408")

    pair_counts = Counter(source_order_product_pairs)
    repeated_order_product_combinations = sum(1 for count in pair_counts.values() if count > 1)
    repeated_order_product_excess_rows = sum(count - 1 for count in pair_counts.values() if count > 1)

    total_sales = sum(sales_values, Decimal("0"))
    total_profit = sum(profit_values, Decimal("0"))
    governed_margin = total_profit / total_sales
    average_legacy_margin = sum(legacy_margins, Decimal("0")) / Decimal(len(legacy_margins))
    sales_weighted_legacy_margin = sum(
        decimal_value(row[17]) * decimal_value(row[21])
        for _, row in raw_rows
        if decimal_value(row[17]) is not None and decimal_value(row[21]) is not None
    ) / total_sales

    returns_sheet = values_book["Returns"]
    returns_headers = [cell.value for cell in returns_sheet[1][:2]]
    if returns_headers != RETURNS_SOURCE_COLUMNS:
        raise ValueError(
            f"Returns schema mismatch. Expected {RETURNS_SOURCE_COLUMNS!r}, found {returns_headers!r}."
        )
    staged_returns: list[list[Any]] = []
    return_source_rows = 0
    return_ids: list[str | None] = []
    invalid_return_indicators = 0
    return_order_ids_in_orders = set(cleaned_text(value) for value in order_ids if value is not None)
    for row in returns_sheet.iter_rows(min_row=2, max_col=2, values_only=True):
        if all(value is None for value in row):
            continue
        return_source_rows += 1
        returned_text = cleaned_text(row[0])
        order_id = cleaned_text(row[1])
        if returned_text is None:
            is_returned = None
            invalid_return_indicators += 1
        elif returned_text.casefold() in {"yes", "y", "true", "returned", "1"}:
            is_returned = True
        elif returned_text.casefold() in {"no", "n", "false", "0"}:
            is_returned = False
        else:
            is_returned = None
            invalid_return_indicators += 1
        return_ids.append(order_id)
        staged_returns.append([order_id, is_returned])
    return_id_counts = Counter(value for value in return_ids if value is not None)

    people_sheet = values_book["People"]
    people_headers = [cell.value for cell in people_sheet[1][:2]]
    if people_headers != PEOPLE_SOURCE_COLUMNS:
        raise ValueError(
            f"People schema mismatch. Expected {PEOPLE_SOURCE_COLUMNS!r}, found {people_headers!r}."
        )
    staged_people: list[list[Any]] = []
    regions: list[str | None] = []
    people_source_rows = 0
    for row in people_sheet.iter_rows(min_row=2, max_col=2, values_only=True):
        if all(value is None for value in row):
            continue
        people_source_rows += 1
        manager = cleaned_text(row[0])
        region = cleaned_text(row[1])
        regions.append(region)
        staged_people.append([region, manager])
    region_counts = Counter(value for value in regions if value is not None)
    sales_regions = set(cleaned_text(row[12]) for _, row in raw_rows if row[12] is not None)
    people_regions = set(value for value in regions if value is not None)

    validation = {
        "source": {
            "workbook": source_path.name,
            "orders_sheet": "Orders",
            "orders_table": "Table1",
            "orders_rows": len(raw_rows),
            "orders_source_columns": len(source_headers),
            "orders_business_columns": len(source_headers) - 1,
            "orders_headers": source_headers,
            "source_profit_margin_formula": formulas_book["Orders"]["V2"].value,
            "returns_rows": return_source_rows,
            "returns_headers": returns_headers,
            "people_rows": people_source_rows,
            "people_headers": people_headers,
        },
        "orders": {
            "staging_rows": len(staged_orders),
            "staging_columns": len(ORDER_STAGING_COLUMNS),
            "staging_headers": ORDER_STAGING_COLUMNS,
            "duplicate_row_id_excess_rows": len(row_ids) - len(set(row_ids)),
            "missing_row_id": sum(value is None for value in row_ids),
            "missing_order_id": sum(cleaned_text(value) is None for value in order_ids),
            "missing_customer_id": sum(cleaned_text(value) is None for value in customer_ids),
            "missing_product_id": sum(cleaned_text(value) is None for value in product_ids),
            "total_sales": float(total_sales),
            "total_profit": float(total_profit),
            "order_date_min": min(order_dates).isoformat(),
            "order_date_max": max(order_dates).isoformat(),
            "ship_date_min": min(ship_dates).isoformat(),
            "ship_date_max": max(ship_dates).isoformat(),
            "invalid_discount": sum(item["RuleCode"] == "INVALID_DISCOUNT" for item in exceptions),
            "invalid_quantity": sum(item["RuleCode"] == "INVALID_QUANTITY" for item in exceptions),
            "invalid_sales": sum(item["RuleCode"] == "INVALID_SALES" for item in exceptions),
            "invalid_profit": sum(item["RuleCode"] == "INVALID_PROFIT" for item in exceptions),
            "ship_date_before_order_date": sum(
                item["RuleCode"] == "SHIP_DATE_BEFORE_ORDER_DATE" for item in exceptions
            ),
            "postal_code_mismatch": postal_mismatch_count,
            "postal_code_05408_source": postal_05408_source,
            "postal_code_05408_staging": postal_05408_staging,
            "repeated_order_product_combinations": repeated_order_product_combinations,
            "repeated_order_product_excess_rows": repeated_order_product_excess_rows,
            "exception_count": len(exceptions),
        },
        "returns": {
            "staging_rows": len(staged_returns),
            "staging_columns": 2,
            "missing_order_id": sum(value is None for value in return_ids),
            "duplicate_order_id_excess_rows": len(return_ids) - len(set(return_ids)),
            "invalid_return_indicator": invalid_return_indicators,
            "order_ids_not_in_orders": sum(
                value is not None and value not in return_order_ids_in_orders for value in return_ids
            ),
            "returned_true_rows": sum(row[1] is True for row in staged_returns),
        },
        "people": {
            "staging_rows": len(staged_people),
            "staging_columns": 2,
            "missing_region": sum(value is None for value in regions),
            "duplicate_region_excess_rows": len(regions) - len(set(regions)),
            "missing_manager": sum(row[1] is None for row in staged_people),
            "sales_regions_not_mapped": sorted(sales_regions - people_regions),
            "people_regions_not_in_sales": sorted(people_regions - sales_regions),
        },
        "profit_margin": {
            "average_legacy_row_margin": float(average_legacy_margin),
            "sales_weighted_legacy_margin": float(sales_weighted_legacy_margin),
            "governed_aggregate_margin": float(governed_margin),
            "average_legacy_vs_governed_difference": float(average_legacy_margin - governed_margin),
            "max_abs_legacy_vs_row_profit_div_sales": float(max(row_margin_differences)),
        },
        "type_profiles": {
            header: dict(sorted(counter.items())) for header, counter in type_profiles.items()
        },
    }

    checks = [
        ("Orders row count", BASELINES["source_rows"], len(staged_orders), 0),
        ("Orders column count", BASELINES["source_table_columns"], len(ORDER_STAGING_COLUMNS), 0),
        ("Duplicate Row IDs", 0, validation["orders"]["duplicate_row_id_excess_rows"], 0),
        ("Missing Row IDs", 0, validation["orders"]["missing_row_id"], 0),
        ("Missing Order IDs", 0, validation["orders"]["missing_order_id"], 0),
        ("Missing Customer IDs", 0, validation["orders"]["missing_customer_id"], 0),
        ("Missing Product IDs", 0, validation["orders"]["missing_product_id"], 0),
        ("Postal Code character mismatches", 0, postal_mismatch_count, 0),
        ("Postal Code 05408 rows", postal_05408_source, postal_05408_staging, 0),
        ("Total Sales", float(BASELINES["total_sales"]), float(total_sales), 0.0000001),
        ("Total Profit", float(BASELINES["total_profit"]), float(total_profit), 0.0000001),
        ("Invalid discounts", 0, validation["orders"]["invalid_discount"], 0),
        ("Invalid quantities", 0, validation["orders"]["invalid_quantity"], 0),
        ("Invalid sales", 0, validation["orders"]["invalid_sales"], 0),
        ("Invalid profit values", 0, validation["orders"]["invalid_profit"], 0),
        ("Ship dates before order dates", 0, validation["orders"]["ship_date_before_order_date"], 0),
        ("Orders exception rows", 0, len(exceptions), 0),
        ("Returns missing Order IDs", 0, validation["returns"]["missing_order_id"], 0),
        ("Returns duplicate Order IDs", 0, validation["returns"]["duplicate_order_id_excess_rows"], 0),
        ("Returns invalid indicators", 0, invalid_return_indicators, 0),
        ("Returns unmatched Order IDs", 0, validation["returns"]["order_ids_not_in_orders"], 0),
        ("People missing Regions", 0, validation["people"]["missing_region"], 0),
        ("People duplicate Regions", 0, validation["people"]["duplicate_region_excess_rows"], 0),
        ("People missing managers", 0, validation["people"]["missing_manager"], 0),
        ("Sales Regions without manager", 0, len(validation["people"]["sales_regions_not_mapped"]), 0),
    ]
    validation["reconciliation_checks"] = [
        {
            "check": name,
            "source": source,
            "staging": staging,
            "variance": staging - source,
            "tolerance": tolerance,
            "status": "PASS" if abs(staging - source) <= tolerance else "FAIL",
        }
        for name, source, staging, tolerance in checks
    ]
    validation["overall_status"] = (
        "PASS"
        if all(item["status"] == "PASS" for item in validation["reconciliation_checks"])
        else "FAIL"
    )

    values_book.close()
    formulas_book.close()
    return {
        "order_headers": ORDER_STAGING_COLUMNS,
        "orders": staged_orders,
        "exception_headers": [
            "SourceRow",
            "Row ID",
            "RuleCode",
            "FieldName",
            "SourceValue",
            "Detail",
        ],
        "exceptions": [
            [item[key] for key in ["SourceRow", "Row ID", "RuleCode", "FieldName", "SourceValue", "Detail"]]
            for item in exceptions
        ],
        "returns_headers": ["Order ID", "IsReturned"],
        "returns": staged_returns,
        "people_headers": ["Region", "RegionalManager"],
        "people": staged_people,
        "validation": validation,
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    result = analyze(args.source)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, indent=2, ensure_ascii=False), encoding="utf-8")
    print(json.dumps(result["validation"], indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
