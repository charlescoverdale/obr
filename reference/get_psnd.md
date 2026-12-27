# Get Public Sector Net Debt (PSND)

Downloads (and caches) the OBR's Public Finances Databank and returns
annual public sector net debt at the end of March in GBP billion,
outturn and forecast.

## Usage

``` r
get_psnd(refresh = FALSE)
```

## Arguments

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

## Value

An `obr_tbl` with the columns described in
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md).
`series` is `"PSND"` and `unit` is `"gbp_bn"`. Rows with `is_forecast`
`TRUE` are OBR forecasts.

## See also

Other public finances:
[`get_expenditure()`](https://charlescoverdale.github.io/obr/reference/get_expenditure.md),
[`get_psnb()`](https://charlescoverdale.github.io/obr/reference/get_psnb.md),
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md),
[`get_receipts()`](https://charlescoverdale.github.io/obr/reference/get_receipts.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  psnd <- get_psnd()
  # Outturn only
  tail(psnd[!psnd$is_forecast, ])
})
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> # obr_tbl: 6 rows x 7 cols
#> # Source:       OBR Public Finances Databank, November 2026
#> # URL:          https://obr.uk/download/public-finances-databank-november-2026/
#> # Retrieved:    2026-12-27 07:29:25 UTC
#> # File MD5:     810ca33dbad2
#> # Package:      obr 0.6.3.9000
#> 
#>     period period_type series metric_type  value   unit is_forecast
#> 47 2020-21 fiscal_year   PSND       level 2157.7 gbp_bn       FALSE
#> 48 2021-22 fiscal_year   PSND       level 2379.7 gbp_bn       FALSE
#> 49 2022-23 fiscal_year   PSND       level 2542.7 gbp_bn       FALSE
#> 50 2023-24 fiscal_year   PSND       level 2684.1 gbp_bn       FALSE
#> 51 2024-25 fiscal_year   PSND       level 2806.7 gbp_bn       FALSE
#> 52 2025-26 fiscal_year   PSND       level 2916.8 gbp_bn       FALSE
options(op)
# }
```
