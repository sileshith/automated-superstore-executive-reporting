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
    AddOrderDateKey = Table.AddColumn(
        RenameSalesLineID,
        "OrderDateKey",
        each Date.Year([OrderDate]) * 10000
            + Date.Month([OrderDate]) * 100
            + Date.Day([OrderDate]),
        Int64.Type
    ),
    AddShipDateKey = Table.AddColumn(
        AddOrderDateKey,
        "ShipDateKey",
        each Date.Year([ShipDate]) * 10000
            + Date.Month([ShipDate]) * 100
            + Date.Day([ShipDate]),
        Int64.Type
    ),
    MergeCustomer = Table.NestedJoin(
        AddShipDateKey,
        {"CustomerID"},
        dim_Customer,
        {"CustomerID"},
        "CustomerDimension",
        JoinKind.LeftOuter
    ),
    ExpandCustomerKey = Table.ExpandTableColumn(
        MergeCustomer,
        "CustomerDimension",
        {"CustomerKey"},
        {"CustomerKey"}
    ),
    MergeProduct = Table.NestedJoin(
        ExpandCustomerKey,
        {"ProductID", "ProductName", "Category", "SubCategory"},
        dim_Product,
        {"ProductID", "ProductName", "Category", "SubCategory"},
        "ProductDimension",
        JoinKind.LeftOuter
    ),
    ExpandProductKey = Table.ExpandTableColumn(
        MergeProduct,
        "ProductDimension",
        {"ProductKey"},
        {"ProductKey"}
    ),
    MergeGeography = Table.NestedJoin(
        ExpandProductKey,
        {"PostalCode", "City", "State", "Country", "Region"},
        dim_Geography,
        {"PostalCode", "City", "State", "Country", "Region"},
        "GeographyDimension",
        JoinKind.LeftOuter
    ),
    ExpandGeographyKey = Table.ExpandTableColumn(
        MergeGeography,
        "GeographyDimension",
        {"GeographyKey"},
        {"GeographyKey"}
    ),
    MergeShipMode = Table.NestedJoin(
        ExpandGeographyKey,
        {"ShipMode"},
        dim_ShipMode,
        {"ShipMode"},
        "ShipModeDimension",
        JoinKind.LeftOuter
    ),
    ExpandShipModeKey = Table.ExpandTableColumn(
        MergeShipMode,
        "ShipModeDimension",
        {"ShipModeKey"},
        {"ShipModeKey"}
    ),
    MergeReturns = Table.NestedJoin(
        ExpandShipModeKey,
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
    SelectedColumns = Table.SelectColumns(
        ReplaceMissingReturnStatus,
        {
            "SalesLineID", "OrderID", "OrderDateKey", "ShipDateKey",
            "CustomerKey", "ProductKey", "GeographyKey", "ShipModeKey",
            "Quantity", "Discount", "Sales", "Profit",
            "LegacyProfitMargin", "IsReturned"
        }
    ),
    SortedRows = Table.Sort(
        SelectedColumns,
        {{"SalesLineID", Order.Ascending}}
    )
in
    SortedRows
