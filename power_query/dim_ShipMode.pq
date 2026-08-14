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
    SelectedColumns = Table.SelectColumns(Source, {"ShipMode"}),
    DistinctRows = Table.Distinct(SelectedColumns),
    SortedRows = Table.Sort(DistinctRows, {{"ShipMode", Order.Ascending}}),
    AddShipModeKey = Table.AddIndexColumn(
        SortedRows,
        "ShipModeKey",
        1,
        1,
        Int64.Type
    ),
    ReorderedColumns = Table.ReorderColumns(
        AddShipModeKey,
        {"ShipModeKey", "ShipMode"}
    )
in
    ReorderedColumns
