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
    MinimumDate = Date.StartOfYear(List.Min(Source[OrderDate])),
    MaximumDate = Date.EndOfYear(List.Max(Source[OrderDate])),
    DateCount = Duration.Days(MaximumDate - MinimumDate) + 1,
    DateList = List.Dates(MinimumDate, DateCount, #duration(1, 0, 0, 0)),
    ToTable = Table.FromList(DateList, Splitter.SplitByNothing(), {"Date"}),
    TypedDate = Table.TransformColumnTypes(ToTable, {{"Date", type date}}),
    AddDateKey = Table.AddColumn(
        TypedDate,
        "DateKey",
        each Date.Year([Date]) * 10000 + Date.Month([Date]) * 100 + Date.Day([Date]),
        Int64.Type
    ),
    AddYear = Table.AddColumn(AddDateKey, "Year", each Date.Year([Date]), Int64.Type),
    AddQuarterNumber = Table.AddColumn(AddYear, "QuarterNumber", each Date.QuarterOfYear([Date]), Int64.Type),
    AddQuarter = Table.AddColumn(AddQuarterNumber, "Quarter", each "Q" & Text.From([QuarterNumber]), type text),
    AddYearQuarter = Table.AddColumn(
        AddQuarter,
        "YearQuarter",
        each Text.From([Year]) & "-Q" & Text.From([QuarterNumber]),
        type text
    ),
    AddMonthNumber = Table.AddColumn(AddYearQuarter, "MonthNumber", each Date.Month([Date]), Int64.Type),
    AddMonth = Table.AddColumn(AddMonthNumber, "Month", each Date.MonthName([Date]), type text),
    AddMonthShort = Table.AddColumn(AddMonth, "MonthShort", each Text.Start([Month], 3), type text),
    AddYearMonth = Table.AddColumn(
        AddMonthShort,
        "YearMonth",
        each Text.From([Year]) & "-" & Text.PadStart(Text.From([MonthNumber]), 2, "0"),
        type text
    ),
    AddWeekOfYear = Table.AddColumn(AddYearMonth, "WeekOfYear", each Date.WeekOfYear([Date]), Int64.Type),
    AddDayOfMonth = Table.AddColumn(AddWeekOfYear, "DayOfMonth", each Date.Day([Date]), Int64.Type),
    AddDayOfWeekNumber = Table.AddColumn(
        AddDayOfMonth,
        "DayOfWeekNumber",
        each Date.DayOfWeek([Date], Day.Monday) + 1,
        Int64.Type
    ),
    AddDayName = Table.AddColumn(AddDayOfWeekNumber, "DayName", each Date.DayOfWeekName([Date]), type text),
    AddIsWeekend = Table.AddColumn(AddDayName, "IsWeekend", each [DayOfWeekNumber] >= 6, type logical),
    ReorderedColumns = Table.ReorderColumns(
        AddIsWeekend,
        {
            "DateKey", "Date", "Year", "QuarterNumber", "Quarter", "YearQuarter",
            "MonthNumber", "Month", "MonthShort", "YearMonth", "WeekOfYear",
            "DayOfMonth", "DayOfWeekNumber", "DayName", "IsWeekend"
        }
    )
in
    ReorderedColumns
