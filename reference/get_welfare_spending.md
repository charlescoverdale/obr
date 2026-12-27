# Get working-age welfare spending

Annual working-age welfare spending as a share of GDP, split into
incapacity benefits and other spending, from Chart 1.3 of the OBR's
October 2024 Welfare Trends Report.

## Usage

``` r
get_welfare_spending(refresh = FALSE)
```

## Arguments

- refresh:

  Logical. If `TRUE`, re-download even if a cached copy exists. Defaults
  to `FALSE`.

## Value

An `obr_tbl` with columns `period`, `period_type`, `series`,
`metric_type`, `value` and `unit`. Values are per cent of GDP
(`metric_type` and `unit` are `"pct"`).

## Details

The data run from 1978-79 to 2028-29, so the last years are forecasts,
made in 2024. That report is the OBR's latest on incapacity benefits.
Later ones cover other subjects and do not update the chart.

## See also

Other welfare:
[`get_incapacity_caseloads()`](https://charlescoverdale.github.io/obr/reference/get_incapacity_caseloads.md),
[`get_incapacity_spending()`](https://charlescoverdale.github.io/obr/reference/get_incapacity_spending.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  welfare <- get_welfare_spending()
  welfare[welfare$series == "Working-age incapacity benefits spending" &
            welfare$period >= "2000-01", ]
})
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> # obr_tbl: 29 rows x 6 cols
#> # Source:       OBR Welfare Trends Report, October 2024
#> # URL:          https://obr.uk/download/welfare-trends-report-october-2024-charts-and-tables/
#> # Retrieved:    2026-12-27 07:29:27 UTC
#> # File MD5:     c587017c08a1
#> # Package:      obr 0.6.3.9000
#> # Note:         Per cent of GDP
#> 
#>     period period_type                                   series metric_type
#> 23 2000-01 fiscal_year Working-age incapacity benefits spending         pct
#> 24 2001-02 fiscal_year Working-age incapacity benefits spending         pct
#> 25 2002-03 fiscal_year Working-age incapacity benefits spending         pct
#> 26 2003-04 fiscal_year Working-age incapacity benefits spending         pct
#> 27 2004-05 fiscal_year Working-age incapacity benefits spending         pct
#> 28 2005-06 fiscal_year Working-age incapacity benefits spending         pct
#> 29 2006-07 fiscal_year Working-age incapacity benefits spending         pct
#> 30 2007-08 fiscal_year Working-age incapacity benefits spending         pct
#> 31 2008-09 fiscal_year Working-age incapacity benefits spending         pct
#> 32 2009-10 fiscal_year Working-age incapacity benefits spending         pct
#>        value unit
#> 23 1.0914588  pct
#> 24 1.0812179  pct
#> 25 1.0345429  pct
#> 26 0.9930008  pct
#> 27 0.9203422  pct
#> 28 0.8546259  pct
#> 29 0.8089978  pct
#> 30 0.8035180  pct
#> 31 0.7741892  pct
#> 32 0.7877039  pct
#> # ... with 19 more rows
options(op)
# }
```
