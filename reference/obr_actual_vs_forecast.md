# Compare OBR forecasts with outturn

Matches every forecast of a fiscal series
([`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md))
with what happened, from the OBR's Public Finances Databank
([`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md)),
and works out the error.

## Usage

``` r
obr_actual_vs_forecast(
  series = c("PSNB", "PSNB_pct", "PSND", "receipts", "receipts_pct", "expenditure",
    "expenditure_pct", "GDP"),
  refresh = FALSE
)
```

## Arguments

- series:

  The series: `"PSNB"` (the default), `"PSNB_pct"`, `"PSND"`,
  `"receipts"`, `"receipts_pct"`, `"expenditure"`, `"expenditure_pct"`
  or `"GDP"` (nominal).
  [`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md)
  says what each is. The databank has no outturn for `"real_GDP"` and
  `"CPI"`.

- refresh:

  Logical. If `TRUE`, download again even if cached copies exist.
  Defaults to `FALSE`.

## Value

An `obr_tbl`, earliest forecast first, with columns:

- forecast_date:

  When the forecast was published

- period,period_type:

  The fiscal year forecast

- series,unit:

  The series, and `"gbp_bn"` or `"pct"` (of GDP)

- horizon:

  Fiscal years between the forecast and the year

- value_forecast,value_actual:

  Forecast and outturn

- error:

  `value_forecast - value_actual`

The provenance is that of the forecasts, with the databank in the
`notes`.

## Details

Only real forecasts of years that have since ended are returned. A
forecast for a year that was already over when it was published is left
out, because the database holds the outturn of the time there. So are
years the databank still marks as forecast.

`horizon` counts fiscal years from the one the forecast was made in: 0
is the year in progress, 1 the next. A March 2024 forecast of 2024-25
has horizon 1 and an October 2024 one horizon 0.

Outturn is on today's definitions and each forecast on those of its day.
For a series that has been redefined, part of the error is
reclassification.

## See also

Other forecasts:
[`get_forecast_revisions()`](https://charlescoverdale.github.io/obr/reference/get_forecast_revisions.md),
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md),
[`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md),
[`obr_compare_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_compare_vintages.md),
[`obr_forecast_panel()`](https://charlescoverdale.github.io/obr/reference/obr_forecast_panel.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  errors <- obr_actual_vs_forecast("PSNB")

  # How the forecast for 2024-25 moved towards the outturn
  errors[errors$period == "2024-25", ]

  # Average size of the year-ahead error since 2010
  ahead <- errors[errors$horizon == 1 & errors$period >= "2010-11", ]
  mean(abs(ahead$error))
})
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> [1] 27.77247
options(op)
# }
```
