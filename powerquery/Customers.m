// Customers: fixes ALL-CAPS names and blank segments, adds age band
// and a sort key for loyalty tiers.
// TierOrder is built here, not in DAX: a DAX column derived from
// LoyaltyTier cannot be used to sort LoyaltyTier (circular dependency).
let
    Source = Excel.Workbook(File.Contents("C:\PBI\Retail_Sales_Data.xlsx"), null, true),
    Raw = Source{[Item="Customers",Kind="Sheet"]}[Data],
    Promoted = Table.PromoteHeaders(Raw, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Promoted, {
        {"CustomerID", type text}, {"CustomerName", type text}, {"Gender", type text},
        {"BirthDate", type date}, {"Segment", type text}, {"Region", type text},
        {"LoyaltyTier", type text}, {"SignupDate", type date}}),
    ProperNames = Table.TransformColumns(Typed, {{"CustomerName", Text.Proper, type text}}),
    FilledSegment = Table.ReplaceValue(ProperNames, null, "Unassigned", Replacer.ReplaceValue, {"Segment"}),
    // Renamed so it is not confused with the store Region table.
    RenamedRegion = Table.RenameColumns(FilledSegment, {{"Region", "CustomerRegion"}}),
    AddedAge = Table.AddColumn(RenamedRegion, "Age",
        each Number.RoundDown(Duration.Days(#date(2025,12,31) - [BirthDate]) / 365.25), Int64.Type),
    AddedAgeBand = Table.AddColumn(AddedAge, "AgeBand", each
        if [Age] < 25 then "18-24" else if [Age] < 35 then "25-34"
        else if [Age] < 45 then "35-44" else if [Age] < 55 then "45-54"
        else if [Age] < 65 then "55-64" else "65+", type text),
    AddedTierOrder = Table.AddColumn(AddedAgeBand, "TierOrder", each
        if [LoyaltyTier] = "Bronze" then 1
        else if [LoyaltyTier] = "Silver" then 2
        else if [LoyaltyTier] = "Gold" then 3
        else 4, Int64.Type)
in
    AddedTierOrder
