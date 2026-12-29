# Get every official forecast of a series

The forecast of one series made at each Budget or similar event, from
the OBR's Historical Official Forecasts Database. The longest series
start in 1970. Forecasts before June 2010 were made by HM Treasury.

## Usage

``` r
get_forecasts(series = "PSNB", refresh = FALSE)

obr_forecast_panel(
  series = "PSNB",
  refresh = FALSE,
  order_chronologically = TRUE
)
```

## Arguments

- series:

  The series, by default `"PSNB"` (public sector net borrowing in GBP
  billion).
  [`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md)
  lists them.

- refresh:

  If `TRUE`, download the file again even if there is a saved copy.

- order_chronologically:

  If `TRUE`, the rows run from the earliest forecast to the latest. If
  `FALSE`, they are in the order of the OBR's sheet.

## Value

`get_forecasts()` returns an
[obr_tbl](https://charlescoverdale.github.io/obr/reference/obr_tbl.md)
with columns:

- forecast_date:

  When the forecast was published, such as `"March 2024"`.

- period:

  The year being forecast: a financial year such as `"2024-25"`, or a
  calendar year for `"real_GDP"` and `"CPI"`.

- period_type:

  `"fiscal_year"` or `"calendar_year"`.

- series:

  The series asked for.

- metric_type:

  `"level"` for amounts, `"pct"` for shares of GDP, and `"yoy_pct"` for
  real GDP growth and CPI inflation.

- value:

  The forecast.

- unit:

  `"gbp_bn"` (GBP billion) or `"pct"`.

`obr_forecast_panel()` returns an
[obr_tbl](https://charlescoverdale.github.io/obr/reference/obr_tbl.md)
with `forecast_date` and a numeric column for each year. `NA` means that
the forecast did not cover the year.

There is a warning if the file repeats one year's outturn for the next,
as the October 2026 edition does.

## Details

`get_forecasts()` has one row for each forecast and year.
`obr_forecast_panel()` has one row for each forecast and one column for
each year, as in the OBR's file: read down a column to see how the
forecast for one year changed.

Two things to know before comparing forecasts:

- Each is on the definitions of its day, so a change can come from how
  something is counted and not from a new view. Before November 1994,
  borrowing is the public sector borrowing requirement, and receipts and
  spending are the cash totals of general government. Before 1998, real
  GDP is at factor cost.

- The first year or two of a forecast are often over by the time it is
  published, and hold the outturn or estimate of the time.

The OBR also lists a restated March 2019 forecast and a supplementary
March 2020 one under some series; they are left out. The July 1997
Budget is labelled "July 1996" in the file; this is corrected.

## See also

Other forecasts:
[`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  # Every forecast of borrowing in 2024-25
  borrowing <- get_forecasts("PSNB")
  borrowing[borrowing$period == "2024-25", ]

  panel <- obr_forecast_panel("PSNB")
  tail(panel[c("forecast_date", "2024-25", "2025-26", "2026-27")])
})
#> ℹ Downloading the Historical Official Forecasts Database from the OBR.
#> Warning: The October 2026 forecasts database gives PSNB for 2025-26 the same value as
#> 2024-25 (149.8).
#> ℹ That is a mistake in the OBR's file. It affects the 2025-26 value of the
#>   newest forecast, which is outturn. `get_public_finances()` has the outturn.
#> ℹ Using the Historical Official Forecasts Database saved on 2026-12-29.
#> Warning: The October 2026 forecasts database gives PSNB for 2025-26 the same value as
#> 2024-25 (149.8).
#> ℹ That is a mistake in the OBR's file. It affects the 2025-26 value of the
#>   newest forecast, which is outturn. `get_public_finances()` has the outturn.
#> # obr_tbl: 6 rows x 4 cols
#> # Source:     OBR Historical Official Forecasts Database, October 2026
#> # Address:    https://obr.uk/download/historical-official-forecasts-database-october-2026/
#> # Downloaded: 2026-12-29
#> # Note:       Forecasts of PSNB
#> 
#>     forecast_date   2024-25   2025-26   2026-27
#> 101    March 2024  87.22658  77.48232  68.66064
#> 102  October 2024 127.49186 105.57651  88.45967
#> 103    March 2025 137.32912 117.68750  97.16124
#> 104 November 2025 149.45600 138.27003 112.09563
#> 105    March 2026 152.74200 132.73508 115.46142
#> 106  October 2026        NA 149.76900 133.19601
options(op)
# }
```
