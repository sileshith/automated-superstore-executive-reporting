let
    Source = Table.RenameColumns(
        stg_Orders,
        {
            {"Row ID", "RowID"},
            {"Order ID", "OrderID"},
            {"Order Date", "OrderDate"},
            {"Ship Date", "ShipDate"},
            {"Ship Mode", "ShipMode"},
            {"Customer ID", "CustomerID"},
            {"Customer Name", "CustomerName"},
            {"Postal Code", "PostalCode"},
            {"Product ID", "ProductID"},
            {"Sub-Category", "SubCategory"},
            {"Product Name", "ProductName"}
        },
        MissingField.Error
    ),
    ReturnsSource = Table.RenameColumns(
        stg_Returns,
        {{"Order ID", "OrderID"}},
        MissingField.Error
    ),
    RenameSalesLineID = Table.RenameColumns(
        Source,
        {{"RowID", "SalesLineID"}}
    ),
    MergeReturns = Table.NestedJoin(
        RenameSalesLineID,
        {"OrderID"},
        ReturnsSource,
        {"OrderID"},
        "ReturnData",
        JoinKind.LeftOuter
    ),
    ExpandReturnStatus = Table.ExpandTableColumn(
        MergeReturns,
        "ReturnData",
        {"IsReturned"},
        {"IsReturned"}
    ),
    ReplaceMissingReturnStatus = Table.ReplaceValue(
        ExpandReturnStatus,
        null,
        false,
        Replacer.ReplaceValue,
        {"IsReturned"}
    ),
    MergePeople = Table.NestedJoin(
        ReplaceMissingReturnStatus,
        {"Region"},
        stg_People,
        {"Region"},
        "PeopleData",
        JoinKind.LeftOuter
    ),
    ExpandRegionalManager = Table.ExpandTableColumn(
        MergePeople,
        "PeopleData",
        {"RegionalManager"},
        {"RegionalManager"}
    ),
    AddOrderYear = Table.AddColumn(
        ExpandRegionalManager,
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
    AddShippingDays = Table.AddColumn(
        AddYearMonth,
        "ShippingDays",
        each Duration.Days([ShipDate] - [OrderDate]),
        Int64.Type
    ),
    AddLossFlag = Table.AddColumn(
        AddShippingDays,
        "IsLoss",
        each [Profit] < 0,
        type logical
    ),
    SortedRows = Table.Sort(
        AddLossFlag,
        {{"SalesLineID", Order.Ascending}}
    )
in
    SortedRows
