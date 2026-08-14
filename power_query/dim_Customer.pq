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
        {"CustomerID", "CustomerName", "Segment"}
    ),
    DistinctRows = Table.Distinct(SelectedColumns),
    SortedRows = Table.Sort(
        DistinctRows,
        {{"CustomerID", Order.Ascending}}
    ),
    AddCustomerKey = Table.AddIndexColumn(
        SortedRows,
        "CustomerKey",
        1,
        1,
        Int64.Type
    ),
    ReorderedColumns = Table.ReorderColumns(
        AddCustomerKey,
        {"CustomerKey", "CustomerID", "CustomerName", "Segment"}
    )
in
    ReorderedColumns
