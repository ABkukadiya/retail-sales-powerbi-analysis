// Stores and Targets are clean in the source; these queries only set types.
// Each block below is a separate query in Power BI.

// ---- Stores ----
let
    Source = Excel.Workbook(File.Contents("C:\PBI\Retail_Sales_Data.xlsx"), null, true),
    Raw = Source{[Item="Stores",Kind="Sheet"]}[Data],
    Promoted = Table.PromoteHeaders(Raw, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Promoted, {
        {"StoreID", type text}, {"StoreName", type text}, {"City", type text},
        {"Region", type text}, {"StoreType", type text},
        {"OpenDate", type date}, {"SquareMetres", Int64.Type}})
in
    Typed

// ---- Targets (one row per region per month) ----
let
    Source = Excel.Workbook(File.Contents("C:\PBI\Retail_Sales_Data.xlsx"), null, true),
    Raw = Source{[Item="Targets",Kind="Sheet"]}[Data],
    Promoted = Table.PromoteHeaders(Raw, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Promoted, {
        {"MonthStart", type date}, {"Region", type text}, {"TargetRevenue", Currency.Type}})
in
    Typed
