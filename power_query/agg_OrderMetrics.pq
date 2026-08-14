let
    Source = rpt_SalesAnalysis,
    GroupedOrders = Table.Group(
        Source,
        {"OrderID"},
        {
            {"OrderDate", each List.Min([OrderDate]), type date},
            {"ShipDate", each List.Max([ShipDate]), type date},
            {"CustomerID", each List.First([CustomerID]), type text},
            {"CustomerName", each List.First([CustomerName]), type text},
            {"Segment", each List.First([Segment]), type text},
            {"Country", each List.First([Country]), type text},
            {"City", each List.First([City]), type text},
            {"State", each List.First([State]), type text},
            {"PostalCode", each List.First([PostalCode]), type text},
            {"Region", each List.First([Region]), type text},
            {"RegionalManager", each List.First([RegionalManager]), type text},
            {"ShipMode", each List.First([ShipMode]), type text},
            {"OrderLineCount", each Table.RowCount(_), Int64.Type},
            {"QuantitySold", each List.Sum([Quantity]), Int64.Type},
            {"OrderSales", each List.Sum([Sales]), type number},
            {"OrderProfit", each List.Sum([Profit]), type number},
            {"IsReturned", each List.AnyTrue([IsReturned]), type logical}
        }
    ),
    AddOrderCount = Table.AddColumn(
        GroupedOrders,
        "OrderCount",
        each 1,
        Int64.Type
    ),
    AddReturnedOrderCount = Table.AddColumn(
        AddOrderCount,
        "ReturnedOrderCount",
        each if [IsReturned] then 1 else 0,
        Int64.Type
    ),
    AddOrderProfitMargin = Table.AddColumn(
        AddReturnedOrderCount,
        "OrderProfitMargin",
        each if [OrderSales] = 0 then null else [OrderProfit] / [OrderSales],
        Percentage.Type
    ),
    AddShippingDays = Table.AddColumn(
        AddOrderProfitMargin,
        "ShippingDays",
        each Duration.Days([ShipDate] - [OrderDate]),
        Int64.Type
    ),
    AddOrderYear = Table.AddColumn(
        AddShippingDays,
        "OrderYear",
        each Date.Year([OrderDate]),
        Int64.Type
    ),
    AddOrderQuarter = Table.AddColumn(
        AddOrderYear,
        "OrderQuarter",
        each "Q" & Text.From(Date.QuarterOfYear([OrderDate])),
        type text
    ),
    AddOrderMonthNumber = Table.AddColumn(
        AddOrderQuarter,
        "OrderMonthNumber",
        each Date.Month([OrderDate]),
        Int64.Type
    ),
    AddOrderMonth = Table.AddColumn(
        AddOrderMonthNumber,
        "OrderMonth",
        each Date.MonthName([OrderDate]),
        type text
    ),
    AddYearMonth = Table.AddColumn(
        AddOrderMonth,
        "YearMonth",
        each Text.From([OrderYear]) & "-"
            & Text.PadStart(Text.From([OrderMonthNumber]), 2, "0"),
        type text
    ),
    SortedRows = Table.Sort(
        AddYearMonth,
        {{"OrderID", Order.Ascending}}
    )
in
    SortedRows
