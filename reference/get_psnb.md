# Get Public Sector Net Borrowing (PSNB)

Downloads (and caches) the OBR's Public Finances Databank and returns
annual public sector net borrowing in GBP billion, outturn and forecast.
A positive value is a deficit and a negative value a surplus.

## Usage

``` r
get_psnb(refresh = FALSE)
```

## Arguments

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

## Value

An `obr_tbl` with the columns described in
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md).
`series` is `"PSNB"` and `unit` is `"gbp_bn"`. Rows with `is_forecast`
`TRUE` are OBR forecasts.

## See also

Other public finances:
[`get_expenditure()`](https://charlescoverdale.github.io/obr/reference/get_expenditure.md),
[`get_psnd()`](https://charlescoverdale.github.io/obr/reference/get_psnd.md),
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md),
[`get_receipts()`](https://charlescoverdale.github.io/obr/reference/get_receipts.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  psnb <- get_psnb()
  # Outturn only
  tail(psnb[!psnb$is_forecast, ])
})
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> # obr_tbl: 6 rows x 7 cols
#> # Source:       OBR Public Finances Databank, November 2026
#> # URL:          https://obr.uk/download/public-finances-databank-november-2026/
#> # Retrieved:    2026-12-27 07:29:25 UTC
#> # File MD5:     810ca33dbad2
#> # Package:      obr 0.6.3.9000
#> 
#>     period period_type series metric_type   value   unit is_forecast
#> 75 2020-21 fiscal_year   PSNB       level 310.834 gbp_bn       FALSE
#> 76 2021-22 fiscal_year   PSNB       level 115.978 gbp_bn       FALSE
#> 77 2022-23 fiscal_year   PSNB       level 123.816 gbp_bn       FALSE
#> 78 2023-24 fiscal_year   PSNB       level 135.234 gbp_bn       FALSE
#> 79 2024-25 fiscal_year   PSNB       level 149.849 gbp_bn       FALSE
#> 80 2025-26 fiscal_year   PSNB       level 134.327 gbp_bn       FALSE
options(op)
# }
```
