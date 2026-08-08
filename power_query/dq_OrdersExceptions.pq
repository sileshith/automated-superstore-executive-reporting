// Query name: dq_OrdersExceptions
// Load destination: worksheet table for visible exception quarantine
let
    Source = stg_Orders,
    WithSourceRow = Table.AddIndexColumn(Source, "SourceRow", 2, 1, Int64.Type),
    DuplicateRowIDs = List.Buffer(
        Table.SelectRows(
            Table.Group(WithSourceRow, {"Row ID"}, {{"RowCount", each Table.RowCount(_), Int64.Type}}),
            each [#"Row ID"] <> null and [RowCount] > 1
        )[#"Row ID"]
    ),
    ValueText = (value as any) as nullable text =>
        if value = null then null else Text.From(value, "en-US"),
    WithExceptions = Table.AddColumn(
        WithSourceRow,
        "Exceptions",
        each List.RemoveNulls({
            if [#"Row ID"] = null then
                [RuleCode = "MISSING_ROW_ID", FieldName = "Row ID", SourceValue = null, Detail = "Row ID is required."]
            else null,
            if [#"Row ID"] <> null and List.Contains(DuplicateRowIDs, [#"Row ID"]) then
                [RuleCode = "DUPLICATE_ROW_ID", FieldName = "Row ID", SourceValue = ValueText([#"Row ID"]), Detail = "Row ID must be unique at order-line grain."]
            else null,
            if [#"Order ID"] = null or Text.Trim([#"Order ID"]) = "" then
                [RuleCode = "MISSING_ORDER_ID", FieldName = "Order ID", SourceValue = ValueText([#"Order ID"]), Detail = "Order ID is required."]
            else null,
            if [#"Customer ID"] = null or Text.Trim([#"Customer ID"]) = "" then
                [RuleCode = "MISSING_CUSTOMER_ID", FieldName = "Customer ID", SourceValue = ValueText([#"Customer ID"]), Detail = "Customer ID is required."]
            else null,
            if [#"Product ID"] = null or Text.Trim([#"Product ID"]) = "" then
                [RuleCode = "MISSING_PRODUCT_ID", FieldName = "Product ID", SourceValue = ValueText([#"Product ID"]), Detail = "Product ID is required."]
            else null,
            if [#"Order Date"] = null then
                [RuleCode = "INVALID_ORDER_DATE", FieldName = "Order Date", SourceValue = null, Detail = "Order Date must be a non-null date."]
            else null,
            if [#"Ship Date"] = null then
                [RuleCode = "INVALID_SHIP_DATE", FieldName = "Ship Date", SourceValue = null, Detail = "Ship Date must be a non-null date."]
            else null,
            if [#"Order Date"] <> null and [#"Ship Date"] <> null and [#"Ship Date"] < [#"Order Date"] then
                [RuleCode = "SHIP_DATE_BEFORE_ORDER_DATE", FieldName = "Ship Date", SourceValue = ValueText([#"Ship Date"]), Detail = "Ship Date cannot be earlier than Order Date."]
            else null,
            if [Sales] = null or [Sales] <= 0 then
                [RuleCode = "INVALID_SALES", FieldName = "Sales", SourceValue = ValueText([Sales]), Detail = "Sales must be numeric and greater than zero."]
            else null,
            if [Quantity] = null or [Quantity] <= 0 or Number.RoundDown([Quantity]) <> [Quantity] then
                [RuleCode = "INVALID_QUANTITY", FieldName = "Quantity", SourceValue = ValueText([Quantity]), Detail = "Quantity must be a positive whole number."]
            else null,
            if [Discount] = null or [Discount] < 0 or [Discount] > 1 then
                [RuleCode = "INVALID_DISCOUNT", FieldName = "Discount", SourceValue = ValueText([Discount]), Detail = "Discount must be between 0 and 1 inclusive."]
            else null,
            if [Profit] = null then
                [RuleCode = "INVALID_PROFIT", FieldName = "Profit", SourceValue = null, Detail = "Profit must be numeric. Negative profit is valid and represents a loss."]
            else null,
            if [LegacyProfitMargin] = null then
                [RuleCode = "INVALID_LEGACY_MARGIN", FieldName = "LegacyProfitMargin", SourceValue = null, Detail = "LegacyProfitMargin must be numeric for reconciliation."]
            else null,
            if [#"Postal Code"] = null or Text.Trim([#"Postal Code"]) = "" then
                [RuleCode = "MISSING_POSTAL_CODE", FieldName = "Postal Code", SourceValue = ValueText([#"Postal Code"]), Detail = "Postal Code is required for geography mapping."]
            else null
        }),
        type list
    ),
    ExpandedList = Table.ExpandListColumn(WithExceptions, "Exceptions"),
    ExpandedRecords = Table.ExpandRecordColumn(
        ExpandedList,
        "Exceptions",
        {"RuleCode", "FieldName", "SourceValue", "Detail"},
        {"RuleCode", "FieldName", "SourceValue", "Detail"}
    ),
    SelectedColumns = Table.SelectColumns(
        ExpandedRecords,
        {"SourceRow", "Row ID", "RuleCode", "FieldName", "SourceValue", "Detail"}
    )
in
    SelectedColumns
