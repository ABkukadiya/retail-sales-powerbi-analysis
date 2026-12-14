// Sales: cleans the raw order lines.
// Fixes: 150 duplicate rows, inconsistent Channel casing/spaces,
// 25 blank PaymentMethod values, 40 blank Quantity values.
// Result: 61,061 rows.
let
    Source = Excel.Workbook(File.Contents("C:\PBI\Retail_Sales_Data.xlsx"), null, true),
    Raw = Source{[Item="Sales",Kind="Sheet"]}[Data],
    Promoted = Table.PromoteHeaders(Raw, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Promoted, {
        {"OrderID", type text}, {"OrderLine", Int64.Type}, {"OrderDate", type date},
        {"ShipDate", type date}, {"CustomerID", type text}, {"StoreID", type text},
        {"ProductID", type text}, {"Quantity", Int64.Type}, {"UnitPrice", Currency.Type},
        {"Discount", type number}, {"Channel", type text}, {"PaymentMethod", type text}}),
    RemovedDuplicates = Table.Distinct(Typed),
    CleanChannel = Table.TransformColumns(RemovedDuplicates,
        {{"Channel", each Text.Proper(Text.Trim(_)), type text}}),
    FixInStore = Table.ReplaceValue(CleanChannel, "In-store", "In-Store", Replacer.ReplaceValue, {"Channel"}),
    FilledPayment = Table.ReplaceValue(FixInStore, null, "Unknown", Replacer.ReplaceValue, {"PaymentMethod"}),
    RemovedBlankQty = Table.SelectRows(FilledPayment, each [Quantity] <> null),
    AddedGross = Table.AddColumn(RemovedBlankQty, "GrossAmount",
        each [Quantity] * [UnitPrice], Currency.Type),
    AddedShipDays = Table.AddColumn(AddedGross, "DaysToShip",
        each Duration.Days([ShipDate] - [OrderDate]), Int64.Type)
in
    AddedShipDays
