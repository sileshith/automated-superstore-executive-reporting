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
        {"PostalCode", "City", "State", "Country", "Region"}
    ),
    DistinctRows = Table.Distinct(SelectedColumns),
    SortedRows = Table.Sort(
        DistinctRows,
        {
            {"Country", Order.Ascending},
            {"State", Order.Ascending},
            {"City", Order.Ascending},
            {"PostalCode", Order.Ascending}
        }
    ),
    AddGeographyKey = Table.AddIndexColumn(
        SortedRows,
        "GeographyKey",
        1,
        1,
        Int64.Type
    ),
    ReorderedColumns = Table.ReorderColumns(
        AddGeographyKey,
        {"GeographyKey", "PostalCode", "City", "State", "Country", "Region"}
    )
in
    ReorderedColumns
