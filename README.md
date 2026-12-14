# Retail Sales Performance Analysis | Power BI

An end-to-end data analysis project for a fictional UK retailer, **Northwind Retail**: raw Excel data is cleaned in Power Query, modelled as a star schema, analysed with 32 DAX measures, and presented in a five-page interactive Power BI report with written recommendations.

![Executive Summary](screenshots/01_executive_summary.png)

## Business problem

Revenue grew every year from 2023 to 2025, but leadership could not see what was driving it. The report answers five questions:

1. How are revenue, profit and margin trending, month by month and year over year?
2. Which regions and stores are above or below target?
3. Which categories and products drive profit, and does discounting erode it?
4. Who are the most valuable customers, and does the loyalty programme change spending?
5. What is the return rate, why are items returned, and what does it cost?

## Key insights

| # | Finding | Recommendation |
| --- | --- | --- |
| 1 | Revenue grew 9.6% in 2024 and 8.2% in 2025 (to £5.97M), but profit margin stayed flat at about 36.7%. | Set margin targets alongside revenue targets. |
| 2 | November and December bring 23% of annual revenue; February is the weakest month (5.7%). | Plan Q4 stock and staffing early; test a February promotion. |
| 3 | In 2025 five of six regions missed target (98.9% overall). Only Online beat it (101.4%); Scotland was furthest behind (97.5%). | Review Scotland's stores; shift investment towards online. |
| 4 | Full-price sales earn a 40.9% margin; discounts of 11–20% cut it to 28.4%, and over 20% to 18.7%. | Cap routine discounts at 10%; keep deeper cuts for planned events. |
| 5 | Revenue per customer is about £8,100–£8,300 in every loyalty tier; Platinum is the lowest (£8,144). | Redesign tier rewards or review how tiers are assigned. |
| 6 | 4.6% of units are returned (£773K). "Changed Mind" is 34% of returns, and every category sits between 4.3% and 4.8%. | Shorten the change-of-mind window; staff the returns desk for January. |

![Key Insights](screenshots/02_key_insights.png)

## Report pages

| Page | What it shows |
| --- | --- |
| Executive Summary | KPI cards, monthly revenue vs last year, target attainment by region, channel split, profit by category |
| Key Insights | Six findings with evidence and a recommendation each |
| Sales Performance | Revenue vs target by region and store (drill-down matrix), year-on-year monthly trend, margin by discount level, decomposition tree |
| Customer Insights | Customer KPIs, spending by loyalty tier, segment mix, age and gender profile, Top 20 customers |
| Returns Analysis | Returns KPIs, reasons, return rate by category and over time, region × reason heatmap |

<details>
<summary><b>More screenshots</b></summary>

![Sales Performance](screenshots/03_sales_performance.png)
![Customer Insights](screenshots/04_customer_insights.png)
![Returns Analysis](screenshots/05_returns_analysis.png)

</details>

## Tools

Power BI Desktop · Power Query (M) · DAX · Excel

## Dataset

`data/Retail_Sales_Data.xlsx`, six sheets covering January 2023 to December 2025. The data is synthetic and was generated for this project.

| Table | Type | Rows (after cleaning) |
| --- | --- | --- |
| Sales | Fact (order lines) | 61,061 |
| Returns | Fact (returned lines) | 3,661 |
| Targets | Fact (region × month) | 216 |
| Customers | Dimension | 2,000 |
| Products | Dimension | 60 |
| Stores | Dimension | 16 |

## Process

### 1. Data cleaning (Power Query)

The raw data contained deliberate quality issues, all fixed before loading:

- 150 exact duplicate sales rows removed
- 80 `Channel` values with inconsistent casing and spaces standardised ("online", "IN-STORE", " In-Store ")
- 40 sales rows with a blank `Quantity` removed (0.07% of rows; revenue unknown, so not imputed)
- 25 blank payment methods set to "Unknown"; 30 blank customer segments set to "Unassigned"
- 60 customer names in ALL CAPS converted to proper case
- 5 product categories with wrong casing and trailing spaces fixed
- Returns enriched with store, customer and price by merging on `OrderID` + `OrderLine`

Code: [`powerquery/`](powerquery)

### 2. Data model

A star schema with one-to-many, single-direction relationships. A DAX `Date` table drives all time intelligence, and a shared `Region` table lets one slicer filter both sales (through Stores) and targets. An inactive `ShipDate` relationship is activated with `USERELATIONSHIP` where needed.

![Data model](screenshots/00_data_model.png)

### 3. DAX measures

32 measures in five display folders (Sales, Time, Targets, Customers, Returns), each with a description. Full code: [`dax/measures.md`](dax/measures.md)

### 4. Problems solved along the way

- **Rolling average showed single-month values.** The visual's Month filter stayed active inside the measure. Fixed with `REMOVEFILTERS('Date')` before applying the three-month window.
- **Customer rank restarted for each loyalty tier.** `ALL(Customers[Customer])` left the LoyaltyTier filter in place. Fixed with `ALLSELECTED(Customers)`.
- **Blank row in date visuals.** December purchases returned in January 2026 had no matching date. Fixed by making the Date table's end date dynamic.
- **Targets misleading at store and product level.** Targets exist only per region and month, so the target measure returns blank under store, product or customer filters.
- **Circular dependency when sorting loyalty tiers.** A DAX sort column derived from the same column creates a loop. Fixed by building the sort key in Power Query.
- **Duplicate customer names.** 2,000 customers share 508 names, so a unique `Name (ID)` label is used in visuals to stop customers being merged.

## Limitations

- The dataset is synthetic. Repeat-customer rate (100%) and new-customer counts are unrealistic because of how it was generated.
- Return rate by month divides returns dated that month by units sold that month, so January includes returns of December purchases. The January spikes are a timing effect.
- Targets are set at region × month level, so store-level attainment cannot be measured.

## How to open the report

1. Download or clone this repository.
2. Open `report/Retail_Sales_Performance.pbix` in [Power BI Desktop](https://www.microsoft.com/power-bi/desktop) (free, Windows).
3. If prompted, point the data source to `data/Retail_Sales_Data.xlsx` on your machine (*Transform data → Data source settings → Change source*), then click **Refresh**.

No Power BI Desktop? See the PDF export: [`report/Retail_Sales_Performance.pdf`](report/Retail_Sales_Performance.pdf).

## Repository structure

```
├── README.md
├── data/
│   └── Retail_Sales_Data.xlsx          Source data (6 sheets)
├── powerquery/                          M code for every query
├── dax/
│   └── measures.md                      All DAX tables, columns and measures
├── report/
│   ├── Retail_Sales_Performance.pbix    Power BI report
│   └── Retail_Sales_Performance.pdf     PDF export
├── assets/
│   ├── Northwind_Retail_Theme.json      Report colour theme
│   └── Key_Insights_Background.png      Background for the Key Insights page
└── screenshots/                         Images used in this README
```

## Author

**[Your Name]** · [LinkedIn](https://www.linkedin.com/in/your-profile) · [Portfolio](https://your-portfolio-link)
