// Query name: stg_Orders
// Verified source: Sample Superstore.xlsx > Excel Table "Table1"
// Verified source table size: 9,994 data rows and 22 columns
// Staging output: 22 columns, including source-derived LegacyProfitMargin
let
    SourcePath = pSourceWorkbookPath,
    SourceWorkbook = Excel.Workbook(File.Contents(SourcePath), null, true),
    SourceTable = SourceWorkbook{[Item = "Table1", Kind = "Table"]}[Data],
    RequiredColumns = {
        "Row ID", "Order ID", "Order Date", "Ship Date", "Ship Mode",
        "Customer ID", "Customer Name", "Segment", "Country", "City", "State",
        "Postal Code", "Region", "Product ID", "Category", "Sub-Category",
        "Product Name", "Sales", "Quantity", "Discount", "Profit",
        "Profit Margin"
    },
    ActualColumns = Table.ColumnNames(SourceTable),
    MissingRequiredColumns = List.Difference(RequiredColumns, ActualColumns),
    UnexpectedColumns = List.Difference(ActualColumns, RequiredColumns),
    SchemaValidated =
        if not List.IsEmpty(MissingRequiredColumns) then
            error Error.Record(
                "Schema validation failed",
                "Required columns are missing from Table1.",
                [MissingColumns = MissingRequiredColumns]
            )
        else if not List.IsEmpty(UnexpectedColumns) then
            error Error.Record(
                "Schema validation failed",
                "Unexpected columns were found in Table1.",
                [UnexpectedColumns = UnexpectedColumns]
            )
        else
            SourceTable,
    SelectedColumns = Table.SelectColumns(SchemaValidated, RequiredColumns, MissingField.Error),
    RenamedLegacyColumn = Table.RenameColumns(
        SelectedColumns,
        {{"Profit Margin", "LegacyProfitMargin"}},
        MissingField.Error
    ),
    PostalCodeAsText = Table.TransformColumns(
        RenamedLegacyColumn,
        {{"Postal Code", each if _ = null then null else Text.From(_, "en-US"), type text}}
    ),
    TypedColumns = Table.TransformColumnTypes(
        PostalCodeAsText,
        {
            {"Row ID", Int64.Type},
            {"Order ID", type text},
            {"Order Date", type date},
            {"Ship Date", type date},
            {"Ship Mode", type text},
            {"Customer ID", type text},
            {"Customer Name", type text},
            {"Segment", type text},
            {"Country", type text},
            {"City", type text},
            {"State", type text},
            {"Postal Code", type text},
            {"Region", type text},
            {"Product ID", type text},
            {"Category", type text},
            {"Sub-Category", type text},
            {"Product Name", type text},
            {"Sales", Currency.Type},
            {"Quantity", Int64.Type},
            {"Discount", type number},
            {"Profit", Currency.Type},
            {"LegacyProfitMargin", type number}
        },
        "en-US"
    )
in
    TypedColumns
