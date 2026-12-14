// Products: fixes 5 Category values in lower case with trailing spaces.
let
    Source = Excel.Workbook(File.Contents("C:\PBI\Retail_Sales_Data.xlsx"), null, true),
    Raw = Source{[Item="Products",Kind="Sheet"]}[Data],
    Promoted = Table.PromoteHeaders(Raw, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Promoted, {
        {"ProductID", type text}, {"ProductName", type text}, {"Category", type text},
        {"SubCategory", type text}, {"Brand", type text},
        {"UnitPrice", Currency.Type}, {"UnitCost", Currency.Type}}),
    CleanCategory = Table.TransformColumns(Typed,
        {{"Category", each Text.Proper(Text.Trim(_)), type text}})
in
    CleanCategory
