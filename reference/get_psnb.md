# Get public sector net borrowing, net debt or total spending

Three headline series from the Public Finances Databank, by financial
year to the end of the latest forecast, in GBP billion. Borrowing and
spending start in 1946-47, and debt in 1974-75.

- `get_psnb()`: public sector net borrowing, known as the deficit. A
  negative number is a surplus.

- `get_psnd()`: public sector net debt at the end of March.

- `get_expenditure()`: total managed expenditure, the broadest measure
  of government spending.

## Usage

``` r
get_psnb(refresh = FALSE)

get_psnd(refresh = FALSE)

get_expenditure(refresh = FALSE)
```

## Arguments

- refresh:

  If `TRUE`, download the file again even if there is a saved copy.

## Value

An
[obr_tbl](https://charlescoverdale.github.io/obr/reference/obr_tbl.md)
with the columns described in
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md).
`series` is `"PSNB"`, `"PSND"` or `"TME"`, in GBP billion. In
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md),
`"PSND"` is a share of GDP.

## See also

Other public finances:
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md),
[`get_receipts()`](https://charlescoverdale.github.io/obr/reference/get_receipts.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  borrowing <- get_psnb()
  # The latest years that are not a forecast
  tail(borrowing[!borrowing$is_forecast, ])
})
#> ℹ Downloading the Public Finances Databank from the OBR.
#> # obr_tbl: 6 rows x 7 cols
#> # Source:     OBR Public Finances Databank, November 2026
#> # Address:    https://obr.uk/download/public-finances-databank-november-2026/
#> # Downloaded: 2026-12-30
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
