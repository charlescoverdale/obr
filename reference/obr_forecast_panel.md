# Build a wide real-time panel of OBR forecasts

Turns the output of
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md)
into a table with one row per forecast (e.g. `"March 2024"`) and one
column per year being forecast (e.g. `"2024-25"`). This is how the OBR's
own database is laid out: read down a column to see how the forecast for
one year changed.

## Usage

``` r
obr_forecast_panel(
  series = "PSNB",
  refresh = FALSE,
  order_chronologically = TRUE
)
```

## Arguments

- series:

  Character. Series to return; see
  [`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md).
  Defaults to `"PSNB"`.

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

- order_chronologically:

  Logical. If `TRUE` (the default), rows run from the earliest forecast
  to the latest. If `FALSE`, they are in the order of the OBR's sheet.

## Value

An `obr_tbl` whose first column, `forecast_date`, is character and whose
other columns are numeric, one per year. `NA` means that forecast did
not cover that year.

## See also

Other forecasts:
[`get_forecast_revisions()`](https://charlescoverdale.github.io/obr/reference/get_forecast_revisions.md),
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md),
[`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md),
[`obr_actual_vs_forecast()`](https://charlescoverdale.github.io/obr/reference/obr_actual_vs_forecast.md),
[`obr_compare_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_compare_vintages.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  panel <- obr_forecast_panel("PSNB")
  # Every forecast of borrowing in 2024-25
  panel[, c("forecast_date", "2024-25")]
})
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> Warning: The October 2026 forecasts database gives PSNB for 2025-26 the same value as
#> 2024-25 (149.8).
#> ℹ That is a mistake in the OBR's file. It affects the 2025-26 value of the
#>   newest forecast, which is outturn. `get_public_finances()` has the outturn.
#> # obr_tbl: 106 rows x 2 cols
#> # Source:       OBR Historical Official Forecasts Database, October 2026
#> # URL:          https://obr.uk/download/historical-official-forecasts-database-october-2026/
#> # Retrieved:    2026-12-26 10:15:04 UTC
#> # File MD5:     0b76f81d7985
#> # Package:      obr 0.6.3.9000
#> # Note:         Forecasts of PSNB, one row per forecast and one column per year.
#> 
#>    forecast_date 2024-25
#> 1     April 1970      NA
#> 2     March 1971      NA
#> 3     March 1972      NA
#> 4     March 1973      NA
#> 5     March 1974      NA
#> 6     April 1975      NA
#> 7     April 1976      NA
#> 8   January 1977      NA
#> 9     March 1977      NA
#> 10 November 1977      NA
#> # ... with 96 more rows
options(op)
# }
```
