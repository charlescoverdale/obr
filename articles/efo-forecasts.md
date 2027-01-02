# Working with the detailed forecast

The OBR publishes its forecast in the *Economic and Fiscal Outlook*
(EFO), at each Budget and each spring forecast. The detailed numbers are
in Excel workbooks. This guide shows how to find a table, pick out the
series you want, and compare editions.

## Finding a table

[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md)
lists the tables that the package can read: 17 on the public finances
and 22 on the economy.

``` r

library(obr)

tables <- obr_efo_catalogue()
tables[tables$section %in% c("Aggregates", "Inflation"), c("table_id", "title")]
#>    table_id                                                          title
#> 7       1.7                                                      Inflation
#> 20     1.19                                         CPI category inflation
#> 21    1.19b                                           CPI category weights
#> 25      6.3           General government transactions by economic category
#> 26      6.4 Public sector transactions by sub-sector and economic category
#> 27      6.5                                    Components of net borrowing
```

[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
reads one of them. Name the edition with `vintage`, or leave it out for
the newest.

``` r

get_efo_table("6.5", vintage = "October 2026")
#> # obr_tbl: 48 rows x 7 cols
#> # Source:     OBR Economic and Fiscal Outlook, October 2026
#> # Address:    https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Downloaded: 2026-12-25
#> # Note:       Table 6.5 Components of net borrowing
#> 
#>     period period_type              series metric_type    value   unit        heading
#> 1  2026-27 fiscal_year    Current receipts       level 1315.971 gbp_bn Current budget
#> 2  2027-28 fiscal_year    Current receipts       level 1392.025 gbp_bn Current budget
#> 3  2028-29 fiscal_year    Current receipts       level 1448.986 gbp_bn Current budget
#> 4  2029-30 fiscal_year    Current receipts       level 1513.185 gbp_bn Current budget
#> 5  2030-31 fiscal_year    Current receipts       level 1571.493 gbp_bn Current budget
#> 6  2031-32 fiscal_year    Current receipts       level 1629.320 gbp_bn Current budget
#> 7  2026-27 fiscal_year Current expenditure       level 1278.433 gbp_bn Current budget
#> 8  2027-28 fiscal_year Current expenditure       level 1326.805 gbp_bn Current budget
#> 9  2028-29 fiscal_year Current expenditure       level 1370.322 gbp_bn Current budget
#> 10 2029-30 fiscal_year Current expenditure       level 1408.826 gbp_bn Current budget
#> # ... with 38 more rows
```

The lines at the top say which file the numbers came from. They stay
with the table if you take part of it.

## The columns

| Column | What it holds |
|----|----|
| `period` | `"2026-27"`, `"2026Q4"` or `"2026"` |
| `period_type` | `"fiscal_year"`, `"quarter"`, `"calendar_year"`, and rarer ones in two tables |
| `series` | The name of the row or column in the OBR’s table |
| `metric_type` | `"level"`, `"index"`, `"yoy_pct"` (growth on a year earlier), `"pct"`, `"pct_pts"` and, in older editions of Table 1.15, `"qoq_pct"` (growth on the quarter before) |
| `value` | The number |
| `unit` | `"gbp_bn"`, `"pct"`, `"index"`, `"count_k"` (thousands) and others |
| `heading` | The headings the series sits under in the table, or `""` |

[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md)
and
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md)
use the same columns without `heading`.

## One name, several series

Many of the OBR’s tables use the same name more than once. In the
inflation table, “CPI” is both a rate and an index:

``` r

inflation <- get_efo_table("1.7", vintage = "October 2026")
inflation[inflation$series == "CPI" & inflation$period == "2027Q4", ]
#> # obr_tbl: 2 rows x 7 cols
#> # Source:     OBR Economic and Fiscal Outlook, October 2026
#> # Address:    https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-economy/
#> # Downloaded: 2026-12-25
#> # Note:       Table 1.7 Inflation
#> 
#>      period period_type series metric_type      value  unit             heading
#> 265  2027Q4     quarter    CPI     yoy_pct   2.890205   pct Year-on-year growth
#> 1218 2027Q4     quarter    CPI       index 148.934407 index            2015=100
```

So filter on `metric_type`, `unit` or `heading` as well as `series`:

``` r

cpi <- inflation[inflation$series == "CPI" & inflation$metric_type == "yoy_pct", ]
cpi[cpi$period %in% c("2026Q4", "2027Q4", "2028Q4"), c("period", "value", "unit")]
#> # obr_tbl: 3 rows x 3 cols
#> # Source:     OBR Economic and Fiscal Outlook, October 2026
#> # Address:    https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-economy/
#> # Downloaded: 2026-12-25
#> # Note:       Table 1.7 Inflation
#> 
#>     period    value unit
#> 261 2026Q4 3.523087  pct
#> 265 2027Q4 2.890205  pct
#> 269 2028Q4 1.913753  pct
```

The fiscal tables do the same with parts of the public sector. Table 6.1
has several rows called “Consumption”, told apart by `heading`:

``` r

spending <- get_efo_table("6.1", vintage = "October 2026")
spending[spending$series == "Consumption" & spending$period == "2026-27",
         c("series", "heading", "value")]
#> # obr_tbl: 3 rows x 3 cols
#> # Source:     OBR Economic and Fiscal Outlook, October 2026
#> # Address:    https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Downloaded: 2026-12-25
#> # Note:       Table 6.1 Breakdown of expenditure forecast by sector and economic category
#> 
#>          series                      heading       value
#> 7   Consumption Central Government > Current 486.5142359
#> 103 Consumption   Local Government > Current 199.3873856
#> 295 Consumption    Bank of England > Current   0.1368274
```

## Quarters and years

Most economy tables hold figures for quarters, calendar years and
financial years. You get the quarters unless you ask for others. The
annual figures are the OBR’s own.

``` r

annual <- get_efo_table("1.7", vintage = "October 2026", period_type = "fiscal_year")
annual[annual$series == "CPI" & annual$metric_type == "yoy_pct" & annual$period >= "2025-26",
       c("period", "value")]
#> # obr_tbl: 7 rows x 2 cols
#> # Source:     OBR Economic and Fiscal Outlook, October 2026
#> # Address:    https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-economy/
#> # Downloaded: 2026-12-25
#> # Note:       Table 1.7 Inflation
#> 
#>     period    value
#> 63 2025-26 3.445116
#> 64 2026-27 3.285005
#> 65 2027-28 3.064808
#> 66 2028-29 2.013576
#> 67 2029-30 2.127539
#> 68 2030-31 1.982192
#> 69 2031-32 1.999932
```

## Comparing two editions

Read the table twice and match the rows on `period`, `heading` and
`series`:

``` r

before <- get_efo_table("6.5", vintage = "October 2024")
after  <- get_efo_table("6.5", vintage = "October 2026")

both <- merge(before, after, by = c("period", "heading", "series"), suffixes = c("_2024", "_2026"))
both$change <- both$value_2026 - both$value_2024
both[both$series == "Net borrowing", c("period", "value_2024", "value_2026", "change")]
#>     period value_2024 value_2026    change
#> 1  2026-27   88.45967  133.19601 44.736336
#> 8  2027-28   72.16790  111.98047 39.812572
#> 15 2028-29   71.90672   99.53613 27.629411
#> 22 2029-30   70.58379   73.78046  3.196675
```

For 2026-27 the forecast rose by GBP 44.7bn in two years.

Check what [`merge()`](https://rdrr.io/r/base/merge.html) left out. The
OBR sometimes renames a series, and a renamed one matches nothing:

``` r

setdiff(before$series, after$series)
#> [1] "Surplus on current budget"
setdiff(after$series, before$series)
#> [1] "Current budget deficit"
```

Here the surplus on the current budget became a deficit, so the sign
changed as well as the name.
[`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md)
allows for that.

The numbers of the tables move too. `table_id` means the same table in
every edition, except for Table 6.6, where the OBR changed the contents
(see
[`?get_efo_table`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)).
A message says when the OBR’s own number was different:

``` r

income <- get_efo_table("1.12", vintage = "October 2024")
#> ℹ Downloading the October 2024 EFO economy tables from the OBR.
#> ℹ Household disposable income (table 1.12) is on sheet 1.13 in the October 2024 edition.
```

## Joining the forecast to the past

The EFO tables on the public finances start in the current year or a
little before. The Public Finances Databank has the past since 1946,
followed by the same forecast. `is_forecast` tells them apart.

``` r

finances <- get_public_finances()
borrowing <- finances[finances$series == "Public sector net borrowing", ]
borrowing[borrowing$period >= "2023-24", c("period", "value", "is_forecast")]
#> # obr_tbl: 9 rows x 3 cols
#> # Source:     OBR Public Finances Databank, November 2026
#> # Address:    https://obr.uk/download/public-finances-databank-november-2026/
#> # Downloaded: 2026-12-29
#> 
#>      period     value is_forecast
#> 937 2023-24 135.23400       FALSE
#> 938 2024-25 149.84900       FALSE
#> 939 2025-26 134.32700       FALSE
#> 940 2026-27 133.19601        TRUE
#> 941 2027-28 111.98047        TRUE
#> 942 2028-29  99.53613        TRUE
#> 943 2029-30  73.78046        TRUE
#> 944 2030-31  66.90011        TRUE
#> 945 2031-32  68.33916        TRUE
```

## Making it repeatable

Three things help an analysis give the same numbers next year:

1.  **Name the edition** with `vintage`. The databank, the forecasts
    database and the policy measures have no such argument, because the
    OBR replaces those files. Save the numbers you used.
2.  **Record the source.** `attr(x, "source")` has the edition, the
    address, when the file was downloaded, and its MD5 fingerprint,
    which changes if the OBR changes the file.
3.  **Keep the files.**
    `options(obr.cache_dir = "data/obr", obr.cache_ttl = Inf)` saves
    them in a folder of your project, and an edition that you name is
    not downloaded again. Without a name you still get a new edition
    when there is one.

``` r

attr(after, "source")[c("publication", "vintage", "file_md5")]
#> $publication
#> [1] "Economic and Fiscal Outlook"
#> 
#> $vintage
#> [1] "October 2026"
#> 
#> $file_md5
#> [1] "09851806b48ffa5381c120a94d390634"
```

The economy tables can be read from March 2020 and the fiscal tables
from March 2024. All the editions are listed at <https://obr.uk/efo/>.
For earlier forecasts of the main series, use
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md),
which goes back to 1970 for borrowing.
