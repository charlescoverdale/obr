# Get incapacity benefit caseloads

How many people claim an incapacity benefit, in thousands and as a share
of the working-age population, for 2008-09 to 2023-24. From Chart 3.1 of
the OBR's October 2024 Welfare Trends Report.

## Usage

``` r
get_incapacity_caseloads(refresh = FALSE)
```

## Arguments

- refresh:

  Logical. If `TRUE`, re-download even if a cached copy exists. Defaults
  to `FALSE`.

## Value

An `obr_tbl` with columns `period`, `period_type`, `series`,
`metric_type`, `value` and `unit`. `"Claimants"` is in thousands (`unit`
is `"count_k"`) and `"Share of working age population"` is a percentage
(`"pct"`).

## See also

Other welfare:
[`get_incapacity_spending()`](https://charlescoverdale.github.io/obr/reference/get_incapacity_spending.md),
[`get_welfare_spending()`](https://charlescoverdale.github.io/obr/reference/get_welfare_spending.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  cases <- get_incapacity_caseloads()
  cases[cases$series == "Claimants", ]
})
#> ℹ Downloading the Welfare Trends Report (October 2024) from the OBR...
#> ✔ Saved to cache.
#> # obr_tbl: 16 rows x 6 cols
#> # Source:       OBR Welfare Trends Report, October 2024
#> # URL:          https://obr.uk/download/welfare-trends-report-october-2024-charts-and-tables/
#> # Retrieved:    2026-12-26 10:15:04 UTC
#> # File MD5:     c587017c08a1
#> # Package:      obr 0.6.3.9000
#> 
#>     period period_type    series metric_type    value    unit
#> 1  2008-09 fiscal_year Claimants       level 2588.000 count_k
#> 2  2009-10 fiscal_year Claimants       level 2350.000 count_k
#> 3  2010-11 fiscal_year Claimants       level 2253.000 count_k
#> 4  2011-12 fiscal_year Claimants       level 2179.000 count_k
#> 5  2012-13 fiscal_year Claimants       level 1959.000 count_k
#> 6  2013-14 fiscal_year Claimants       level 1864.000 count_k
#> 7  2014-15 fiscal_year Claimants       level 1880.001 count_k
#> 8  2015-16 fiscal_year Claimants       level 2012.076 count_k
#> 9  2016-17 fiscal_year Claimants       level 2047.989 count_k
#> 10 2017-18 fiscal_year Claimants       level 2032.168 count_k
#> # ... with 6 more rows
options(op)
# }
```
