// Returns: looks up each return's original sales line (on OrderID + OrderLine)
// to add store, customer and price, then calculates the refund value.
// 5 returns point at sales lines removed during cleaning; they are dropped.
// Result: 3,661 rows.
let
    Source = Excel.Workbook(File.Contents("C:\PBI\Retail_Sales_Data.xlsx"), null, true),
    Raw = Source{[Item="Returns",Kind="Sheet"]}[Data],
    Promoted = Table.PromoteHeaders(Raw, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Promoted, {
        {"ReturnID", type text}, {"OrderID", type text}, {"OrderLine", Int64.Type},
        {"ProductID", type text}, {"ReturnDate", type date},
        {"QuantityReturned", Int64.Type}, {"ReturnReason", type text}}),
    MergedSales = Table.NestedJoin(Typed, {"OrderID", "OrderLine"},
        Sales, {"OrderID", "OrderLine"}, "SalesLine", JoinKind.LeftOuter),
    ExpandedSales = Table.ExpandTableColumn(MergedSales, "SalesLine",
        {"StoreID", "CustomerID", "UnitPrice", "Discount"},
        {"StoreID", "CustomerID", "UnitPrice", "Discount"}),
    RemovedOrphans = Table.SelectRows(ExpandedSales, each [StoreID] <> null),
    AddedReturnValue = Table.AddColumn(RemovedOrphans, "ReturnValue",
        each [QuantityReturned] * [UnitPrice] * (1 - [Discount]), Currency.Type)
in
    AddedReturnValue
