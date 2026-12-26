# Working with EFO forecasts

The OBR publishes its forecast in the *Economic and Fiscal Outlook*
(EFO), at each Budget and at the Spring forecast. The detailed numbers
are in Excel workbooks. This guide shows how to read them and how to
pick out the series you want.

## Finding a table

[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md)
lists the tables the package can read: 17 on the public finances and 22
on the economy.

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
reads one of them from the newest EFO.

``` r

get_efo_table("6.5")
#> # obr_tbl: 48 rows x 7 cols
#> # Source:       OBR Economic and Fiscal Outlook, October 2026
#> # URL:          https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Retrieved:    2026-12-26 09:37:27 GMT
#> # File MD5:     09851806b48f
#> # Package:      obr 0.6.3.9000
#> # Note:         OBR table 6.5 Components of net borrowing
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

[`get_efo_fiscal()`](https://charlescoverdale.github.io/obr/reference/get_efo_fiscal.md)
is a shortcut for this table.
[`get_efo_economy()`](https://charlescoverdale.github.io/obr/reference/get_efo_economy.md)
is one for inflation, the labour market and the output gap.

## The columns

| Column | What it holds |
|----|----|
| `period` | `"2026-27"`, `"2026Q4"`, `"2026"` or `"2026-10"` |
| `period_type` | `"fiscal_year"`, `"quarter"`, `"calendar_year"`, `"month"` and a few rarer ones |
| `series` | The name of the row or column in the OBR’s table |
| `metric_type` | `"level"`, `"index"`, `"yoy_pct"` (growth on a year earlier), `"pct"`, `"pct_pts"` |
| `value` | The number |
| `unit` | `"gbp_bn"`, `"gbp_mn"`, `"pct"`, `"index"`, `"count_k"` (thousands) and others |
| `heading` | The headings the series sits under in the table, or `""` |

[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md),
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md)
and the welfare functions use the same columns without `heading`.

## One name, several series

Many of the OBR’s tables use the same name more than once. In the
inflation table, “CPI” is both a rate and an index:

``` r

inflation <- get_efo_economy("inflation")
inflation[inflation$series == "CPI" & inflation$period == "2027Q4", ]
#> # obr_tbl: 2 rows x 7 cols
#> # Source:       OBR Economic and Fiscal Outlook, October 2026
#> # URL:          https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-economy/
#> # Retrieved:    2026-12-26 09:37:27 GMT
#> # File MD5:     bd587076a435
#> # Package:      obr 0.6.3.9000
#> # Note:         OBR table 1.7 Inflation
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
#> # Source:       OBR Economic and Fiscal Outlook, October 2026
#> # URL:          https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-economy/
#> # Retrieved:    2026-12-26 09:37:27 GMT
#> # File MD5:     bd587076a435
#> # Package:      obr 0.6.3.9000
#> # Note:         OBR table 1.7 Inflation
#> 
#>     period    value unit
#> 261 2026Q4 3.523087  pct
#> 265 2027Q4 2.890205  pct
#> 269 2028Q4 1.913753  pct
```

In the fiscal tables the same thing happens with sub-sectors. Table 6.1
has several rows called “Consumption”, told apart by `heading`:

``` r

spending <- get_efo_table("6.1")
spending[spending$series == "Consumption" & spending$period == "2026-27",
         c("series", "heading", "value")]
#> # obr_tbl: 3 rows x 3 cols
#> # Source:       OBR Economic and Fiscal Outlook, October 2026
#> # URL:          https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Retrieved:    2026-12-26 09:37:27 GMT
#> # File MD5:     09851806b48f
#> # Package:      obr 0.6.3.9000
#> # Note:         OBR table 6.1 Breakdown of expenditure forecast by sector and economic category
#> 
#>          series                      heading       value
#> 7   Consumption Central Government > Current 486.5142359
#> 103 Consumption   Local Government > Current 199.3873856
#> 295 Consumption    Bank of England > Current   0.1368274
```

## Quarters and years

The economy tables hold quarterly, calendar-year and fiscal-year
figures. You get the quarterly ones unless you ask for others. The
annual figures are the OBR’s own.

``` r

annual <- get_efo_economy("inflation", period_type = "fiscal_year")
annual[annual$series == "CPI" & annual$metric_type == "yoy_pct" & annual$period >= "2025-26",
       c("period", "value")]
#> # obr_tbl: 7 rows x 2 cols
#> # Source:       OBR Economic and Fiscal Outlook, October 2026
#> # URL:          https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-economy/
#> # Retrieved:    2026-12-26 09:37:27 GMT
#> # File MD5:     bd587076a435
#> # Package:      obr 0.6.3.9000
#> # Note:         OBR table 1.7 Inflation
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

## Joining the forecast to the past

The EFO tables start in the current year or the one before. The Public
Finances Databank has the long run of outturn, followed by the same
forecast, and its `is_forecast` column tells them apart.

``` r

borrowing <- get_psnb()
borrowing[borrowing$period >= "2023-24", c("period", "value", "is_forecast")]
#> # obr_tbl: 9 rows x 3 cols
#> # Source:       OBR Public Finances Databank, November 2026
#> # URL:          https://obr.uk/download/public-finances-databank-november-2026/
#> # Retrieved:    2026-12-26 09:42:10 GMT
#> # File MD5:     810ca33dbad2
#> # Package:      obr 0.6.3.9000
#> 
#>     period     value is_forecast
#> 78 2023-24 135.23400       FALSE
#> 79 2024-25 149.84900       FALSE
#> 80 2025-26 134.32700       FALSE
#> 81 2026-27 133.19601        TRUE
#> 82 2027-28 111.98047        TRUE
#> 83 2028-29  99.53613        TRUE
#> 84 2029-30  73.78046        TRUE
#> 85 2030-31  66.90011        TRUE
#> 86 2031-32  68.33916        TRUE
```

## Comparing two editions

[`obr_compare_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_compare_vintages.md)
lines up the same table in two editions. It says which series are in
only one of them.

``` r

change <- obr_compare_vintages("October 2024", "March 2026")
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> Some series are not in both editions, so are left out:
#> • only in October 2024 (1): "surplus on current budget"
#> • only in March 2026 (1): "current budget deficit"
change[change$series == "Net borrowing", c("period", "value_a", "value_b", "revision")]
#> # obr_tbl: 5 rows x 4 cols
#> # Source:       OBR Economic and Fiscal Outlook, March 2026
#> # URL:          https://obr.uk/download/march-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Retrieved:    2026-12-26 09:37:27 GMT
#> # File MD5:     5b5eeaf79b96
#> # Package:      obr 0.6.3.9000
#> # Note:         value_a is October 2024 (https://obr.uk/download/october-2024-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/), value_b is March 2026; revision = value_b - value_a.
#> 
#>     period   value_a   value_b  revision
#> 31 2025-26 105.57651 132.73508 27.158562
#> 32 2026-27  88.45967 115.46142 27.001754
#> 33 2027-28  72.16790  96.46737 24.299469
#> 34 2028-29  71.90672  86.01563 14.108919
#> 35 2029-30  70.58379  63.40344 -7.180343
```

The economy tables can be read from March 2020 onwards and the fiscal
tables from March 2024. Earlier editions did not have them in this form.
[`vignette("vintages")`](https://charlescoverdale.github.io/obr/articles/vintages.md)
has more on editions.
