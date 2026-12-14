# DAX reference

All measures live in a dedicated `_Measures` table, grouped into display folders.

## Calculated tables

```dax
-- Calendar covering every date in Sales and Returns.
-- The end date is dynamic so late returns (Jan 2026) still match a date.
Date =
ADDCOLUMNS (
    CALENDAR (
        DATE ( 2023, 1, 1 ),
        MAX ( MAX ( Returns[ReturnDate] ), MAX ( Sales[ShipDate] ) )
    ),
    "Year", YEAR ( [Date] ),
    "Quarter", "Q" & QUARTER ( [Date] ),
    "MonthNumber", MONTH ( [Date] ),
    "Month", FORMAT ( [Date], "mmm" ),
    "YearMonth", FORMAT ( [Date], "yyyy-mm" ),
    "MonthStart", DATE ( YEAR ( [Date] ), MONTH ( [Date] ), 1 ),
    "Weekday", FORMAT ( [Date], "ddd" ),
    "WeekdayNumber", WEEKDAY ( [Date], 2 ),
    "IsWeekend", IF ( WEEKDAY ( [Date], 2 ) > 5, "Weekend", "Weekday" )
)

-- Shared region dimension: filters Stores (and through it Sales/Returns) and Targets.
Region = DISTINCT ( Stores[Region] )
```

## Calculated columns

```dax
-- Customers: unique label (2,000 customers share only 508 distinct names)
Customer = Customers[CustomerName] & " (" & Customers[CustomerID] & ")"

-- Sales: discount bands, with a separate sort key
Discount Band =
SWITCH (
    TRUE (),
    Sales[Discount] = 0, "No discount",
    Sales[Discount] <= 0.10, "1–10%",
    Sales[Discount] <= 0.20, "11–20%",
    "Over 20%"
)

Discount Band Order =
SWITCH (
    TRUE (),
    Sales[Discount] = 0, 1,
    Sales[Discount] <= 0.10, 2,
    Sales[Discount] <= 0.20, 3,
    4
)
```

## 1 Sales

```dax
Total Revenue = SUMX ( Sales, Sales[Quantity] * Sales[UnitPrice] * ( 1 - Sales[Discount] ) )
Gross Revenue = SUM ( Sales[GrossAmount] )
Discount Amount = [Gross Revenue] - [Total Revenue]
Total Cost = SUMX ( Sales, Sales[Quantity] * RELATED ( Products[UnitCost] ) )
Gross Profit = [Total Revenue] - [Total Cost]
Profit Margin % = DIVIDE ( [Gross Profit], [Total Revenue] )
Units Sold = SUM ( Sales[Quantity] )
Orders = DISTINCTCOUNT ( Sales[OrderID] )
Average Order Value = DIVIDE ( [Total Revenue], [Orders] )
Avg Discount % = DIVIDE ( [Discount Amount], [Gross Revenue] )
```

## 2 Time

```dax
-- Prior-year measures return blank when the current period has no sales,
-- so periods past the last sale don't show a false -100%.
Revenue PY =
IF (
    NOT ISBLANK ( [Total Revenue] ),
    CALCULATE ( [Total Revenue], SAMEPERIODLASTYEAR ( 'Date'[Date] ) )
)

-- Growth only makes sense for one year at a time.
Revenue YoY % =
IF (
    HASONEVALUE ( 'Date'[Year] ),
    DIVIDE ( [Total Revenue] - [Revenue PY], [Revenue PY] )
)

Revenue YTD = TOTALYTD ( [Total Revenue], 'Date'[Date] )

Revenue PY YTD =
IF (
    NOT ISBLANK ( [Total Revenue] ),
    CALCULATE ( [Revenue YTD], SAMEPERIODLASTYEAR ( 'Date'[Date] ) )
)

Profit PY =
IF (
    NOT ISBLANK ( [Gross Profit] ),
    CALCULATE ( [Gross Profit], SAMEPERIODLASTYEAR ( 'Date'[Date] ) )
)

Profit YoY % =
IF (
    HASONEVALUE ( 'Date'[Year] ),
    DIVIDE ( [Gross Profit] - [Profit PY], [Profit PY] )
)

-- Average of the last three monthly totals.
-- REMOVEFILTERS clears the visual's Year/Month filters so the earlier
-- months in the window are not filtered out.
Revenue 3M Rolling Avg =
VAR Last3Months =
    DATESINPERIOD ( 'Date'[Date], MAX ( 'Date'[Date] ), -3, MONTH )
RETURN
    IF (
        NOT ISBLANK ( [Total Revenue] ),
        CALCULATE (
            AVERAGEX ( VALUES ( 'Date'[MonthStart] ), [Total Revenue] ),
            REMOVEFILTERS ( 'Date' ),
            Last3Months
        )
    )

-- Uses the inactive Sales[ShipDate] -> Date relationship.
Revenue by Ship Date =
CALCULATE ( [Total Revenue], USERELATIONSHIP ( 'Date'[Date], Sales[ShipDate] ) )
```

## 3 Targets

```dax
-- Targets exist per region and month only, so the target is hidden
-- whenever a product, customer or store filter is active.
Target Revenue =
IF (
    ISCROSSFILTERED ( Products ) || ISCROSSFILTERED ( Customers ) || ISFILTERED ( Stores ),
    BLANK (),
    SUM ( Targets[TargetRevenue] )
)

Variance to Target =
IF ( NOT ISBLANK ( [Target Revenue] ), [Total Revenue] - [Target Revenue] )

Target Attainment % = DIVIDE ( [Total Revenue], [Target Revenue] )

Target Status =
SWITCH (
    TRUE (),
    ISBLANK ( [Target Attainment %] ), BLANK (),
    [Target Attainment %] >= 1, "On target",
    [Target Attainment %] >= 0.97, "Close",
    "Behind"
)
```

## 4 Customers

```dax
Active Customers = DISTINCTCOUNT ( Sales[CustomerID] )
Revenue per Customer = DIVIDE ( [Total Revenue], [Active Customers] )
Orders per Customer = DIVIDE ( [Orders], [Active Customers] )

-- Customers whose first-ever purchase falls in the selected period.
New Customers =
VAR FirstPurchase =
    ADDCOLUMNS (
        VALUES ( Sales[CustomerID] ),
        "@First", CALCULATE ( MIN ( Sales[OrderDate] ), ALL ( 'Date' ) )
    )
RETURN
    COUNTROWS (
        FILTER (
            FirstPurchase,
            [@First] >= MIN ( 'Date'[Date] ) && [@First] <= MAX ( 'Date'[Date] )
        )
    )

Repeat Customer % =
VAR Repeaters =
    COUNTROWS ( FILTER ( VALUES ( Sales[CustomerID] ), CALCULATE ( [Orders] ) > 1 ) )
RETURN
    DIVIDE ( Repeaters, [Active Customers] )

-- ALLSELECTED ( Customers ) clears every row-level Customers filter
-- (e.g. LoyaltyTier in the same table), so customers rank against each other,
-- not within their tier, while slicers and cross-filters still apply.
Customer Revenue Rank =
IF (
    HASONEVALUE ( Customers[Customer] ),
    RANKX ( ALLSELECTED ( Customers ), [Total Revenue], , DESC, DENSE )
)
```

## 5 Returns

```dax
Units Returned = SUM ( Returns[QuantityReturned] )
Return Value = SUM ( Returns[ReturnValue] )
Return Rate % = DIVIDE ( [Units Returned], [Units Sold] )
Net Revenue After Returns = [Total Revenue] - [Return Value]
```
