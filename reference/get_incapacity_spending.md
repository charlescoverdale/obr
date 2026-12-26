# Get incapacity benefits spending by type

Annual spending on each incapacity benefit as a share of GDP, from Chart
1.1 of the OBR's October 2024 Welfare Trends Report.

## Usage

``` r
get_incapacity_spending(refresh = FALSE)
```

## Arguments

- refresh:

  Logical. If `TRUE`, re-download even if a cached copy exists. Defaults
  to `FALSE`.

## Value

An `obr_tbl` with columns `period`, `period_type`, `series` (the
benefit), `metric_type`, `value` and `unit`. Values are per cent of GDP
(`metric_type` and `unit` are `"pct"`).

## Details

The data run from 1978-79 to 2028-29, so the last years are forecasts,
made in 2024. The seven benefits are sickness benefit, invalidity
benefit, severe disablement allowance, incapacity benefit, income
support for incapacity, employment and support allowance, and the health
part of universal credit. An eighth series,
`"Incapacity benefits (total)"`, is their sum, so leave it out before
adding up.

## See also

Other welfare:
[`get_incapacity_caseloads()`](https://charlescoverdale.github.io/obr/reference/get_incapacity_caseloads.md),
[`get_welfare_spending()`](https://charlescoverdale.github.io/obr/reference/get_welfare_spending.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  ib <- get_incapacity_spending()
  unique(ib$series)
})
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> [1] "Employment and support allowance (excluding assessment phase)"
#> [2] "Incapacity benefit"                                           
#> [3] "Invalidity benefit"                                           
#> [4] "Sickness benefit"                                             
#> [5] "Severe disablement allowance"                                 
#> [6] "Universal credit health (excluding assessment phase)"         
#> [7] "Income support (incapacity/sick and disabled)"                
#> [8] "Incapacity benefits (total)"                                  
options(op)
# }
```
