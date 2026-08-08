// Query name: stg_People
// Verified source: Sample Superstore.xlsx > worksheet "People"
// Grain: one row per Region
let
    SourcePath = pSourceWorkbookPath,
    SourceWorkbook = Excel.Workbook(File.Contents(SourcePath), null, true),
    SourceSheet = SourceWorkbook{[Item = "People", Kind = "Sheet"]}[Data],
    PromotedHeaders = Table.PromoteHeaders(SourceSheet, [PromoteAllScalars = true]),
    RequiredColumns = {"Person", "Region"},
    ActualColumns = Table.ColumnNames(PromotedHeaders),
    MissingRequiredColumns = List.Difference(RequiredColumns, ActualColumns),
    UnexpectedColumns = List.Difference(ActualColumns, RequiredColumns),
    SchemaValidated =
        if not List.IsEmpty(MissingRequiredColumns) then
            error Error.Record("Schema validation failed", "Required People columns are missing.", [MissingColumns = MissingRequiredColumns])
        else if not List.IsEmpty(UnexpectedColumns) then
            error Error.Record("Schema validation failed", "Unexpected People columns were found.", [UnexpectedColumns = UnexpectedColumns])
        else
            PromotedHeaders,
    SelectedColumns = Table.SelectColumns(SchemaValidated, RequiredColumns, MissingField.Error),
    NormalizeText = (value as any) as nullable text =>
        if value = null then null
        else Text.Combine(List.Select(Splitter.SplitTextByWhitespace()(Text.Trim(Text.From(value))), each _ <> ""), " "),
    Standardized = Table.TransformColumns(
        SelectedColumns,
        {
            {"Person", each NormalizeText(_), type text},
            {"Region", each NormalizeText(_), type text}
        }
    ),
    Renamed = Table.RenameColumns(Standardized, {{"Person", "RegionalManager"}}, MissingField.Error),
    Staged = Table.ReorderColumns(Renamed, {"Region", "RegionalManager"}),
    MissingRegions = Table.RowCount(Table.SelectRows(Staged, each [Region] = null or [Region] = "")),
    MissingManagers = Table.RowCount(Table.SelectRows(Staged, each [RegionalManager] = null or [RegionalManager] = "")),
    DuplicateRegions = Table.RowCount(Staged) - Table.RowCount(Table.Distinct(Staged, {"Region"})),
    Validated =
        if MissingRegions > 0 then
            error Error.Record("Key validation failed", "People contains missing Regions.", [MissingRegions = MissingRegions])
        else if MissingManagers > 0 then
            error Error.Record("Attribute validation failed", "People contains missing manager names.", [MissingManagers = MissingManagers])
        else if DuplicateRegions > 0 then
            error Error.Record("Key validation failed", "People contains duplicate Regions.", [DuplicateRegions = DuplicateRegions])
        else
            Staged
in
    Validated
