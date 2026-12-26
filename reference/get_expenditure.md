# Get Total Managed Expenditure

Downloads (and caches) the OBR's Public Finances Databank and returns
annual total managed expenditure (TME), the broadest measure of UK
government spending, in GBP billion, outturn and forecast.

## Usage

``` r
get_expenditure(refresh = FALSE)
```

## Arguments

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

## Value

An `obr_tbl` with the columns described in
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md).
`series` is `"TME"` and `unit` is `"gbp_bn"`. Rows with `is_forecast`
`TRUE` are OBR forecasts.

## See also

Other public finances:
[`get_psnb()`](https://charlescoverdale.github.io/obr/reference/get_psnb.md),
[`get_psnd()`](https://charlescoverdale.github.io/obr/reference/get_psnd.md),
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md),
[`get_receipts()`](https://charlescoverdale.github.io/obr/reference/get_receipts.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  tme <- get_expenditure()
  # Outturn only
  tail(tme[!tme$is_forecast, ])
})
#> ℹ Downloading the Public Finances Databank from the OBR...
#> ✔ Saved to cache.
#> # obr_tbl: 6 rows x 7 cols
#> # Source:       OBR Public Finances Databank, November 2026
#> # URL:          https://obr.uk/download/public-finances-databank-november-2026/
#> # Retrieved:    2026-12-26 10:15:03 UTC
#> # File MD5:     810ca33dbad2
#> # Package:      obr 0.6.3.9000
#> 
#>     period period_type series metric_type    value   unit is_forecast
#> 75 2020-21 fiscal_year    TME       level 1103.793 gbp_bn       FALSE
#> 76 2021-22 fiscal_year    TME       level 1038.195 gbp_bn       FALSE
#> 77 2022-23 fiscal_year    TME       level 1158.392 gbp_bn       FALSE
#> 78 2023-24 fiscal_year    TME       level 1231.793 gbp_bn       FALSE
#> 79 2024-25 fiscal_year    TME       level 1290.348 gbp_bn       FALSE
#> 80 2025-26 fiscal_year    TME       level 1365.598 gbp_bn       FALSE
options(op)
# }
```
