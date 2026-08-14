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
    SelectedColumns = Table.SelectColumns(
        Source,
        {"ProductID", "ProductName", "Category", "SubCategory"}
    ),
    DistinctRows = Table.Distinct(SelectedColumns),
    SortedRows = Table.Sort(
        DistinctRows,
        {{"ProductID", Order.Ascending}}
    ),
    AddProductKey = Table.AddIndexColumn(
        SortedRows,
        "ProductKey",
        1,
        1,
        Int64.Type
    ),
    ReorderedColumns = Table.ReorderColumns(
        AddProductKey,
        {"ProductKey", "ProductID", "ProductName", "Category", "SubCategory"}
    )
in
    ReorderedColumns
