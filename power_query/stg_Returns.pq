// Query name: stg_Returns
// Verified source: Sample Superstore.xlsx > worksheet "Returns"
// Grain: one row per returned Order ID
let
    SourcePath = pSourceWorkbookPath,
    SourceWorkbook = Excel.Workbook(File.Contents(SourcePath), null, true),
    SourceSheet = SourceWorkbook{[Item = "Returns", Kind = "Sheet"]}[Data],
    PromotedHeaders = Table.PromoteHeaders(SourceSheet, [PromoteAllScalars = true]),
    RequiredColumns = {"Returned", "Order ID"},
    ActualColumns = Table.ColumnNames(PromotedHeaders),
    MissingRequiredColumns = List.Difference(RequiredColumns, ActualColumns),
    UnexpectedColumns = List.Difference(ActualColumns, RequiredColumns),
    SchemaValidated =
        if not List.IsEmpty(MissingRequiredColumns) then
            error Error.Record("Schema validation failed", "Required Returns columns are missing.", [MissingColumns = MissingRequiredColumns])
        else if not List.IsEmpty(UnexpectedColumns) then
            error Error.Record("Schema validation failed", "Unexpected Returns columns were found.", [UnexpectedColumns = UnexpectedColumns])
        else
            PromotedHeaders,
    SelectedColumns = Table.SelectColumns(SchemaValidated, RequiredColumns, MissingField.Error),
    TrimmedText = Table.TransformColumns(
        SelectedColumns,
        {
            {"Returned", each if _ = null then null else Text.Trim(Text.From(_)), type text},
            {"Order ID", each if _ = null then null else Text.Trim(Text.From(_)), type text}
        }
    ),
    AddedIsReturned = Table.AddColumn(
        TrimmedText,
        "IsReturned",
        each
            let Value = if [Returned] = null then null else Text.Lower([Returned])
            in
                if List.Contains({"yes", "y", "true", "returned", "1"}, Value) then true
                else if List.Contains({"no", "n", "false", "0"}, Value) then false
                else error Error.Record("Invalid returned indicator", "Returned must be a recognized Boolean value.", [OrderID = [#"Order ID"], Returned = [Returned]]),
        type logical
    ),
    Staged = Table.SelectColumns(AddedIsReturned, {"Order ID", "IsReturned"}),
    MissingOrderIDs = Table.RowCount(Table.SelectRows(Staged, each [#"Order ID"] = null or [#"Order ID"] = "")),
    DuplicateOrderIDs = Table.RowCount(Staged) - Table.RowCount(Table.Distinct(Staged, {"Order ID"})),
    Validated =
        if MissingOrderIDs > 0 then
            error Error.Record("Key validation failed", "Returns contains missing Order IDs.", [MissingOrderIDs = MissingOrderIDs])
        else if DuplicateOrderIDs > 0 then
            error Error.Record("Key validation failed", "Returns contains duplicate Order IDs.", [DuplicateOrderIDs = DuplicateOrderIDs])
        else
            Staged
in
    Validated
