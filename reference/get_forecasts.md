# Get every official forecast of a series

Downloads (and caches) the OBR's Historical Official Forecasts Database
and returns the forecast of one series made at each fiscal event, in
tidy long format: one row per event and year. The longest series start
in 1970. Forecasts before June 2010 were made by HM Treasury.

## Usage

``` r
get_forecasts(series = "PSNB", refresh = FALSE)
```

## Arguments

- series:

  Character. The series to return, by default `"PSNB"` (public sector
  net borrowing in GBP billion).
  [`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md)
  lists them.

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

## Value

An `obr_tbl` with columns:

- forecast_date:

  When the forecast was published, e.g. `"March 2024"`

- period:

  The year being forecast: a fiscal year such as `"2024-25"`, or a
  calendar year for `"real_GDP"` and `"CPI"`

- period_type:

  `"fiscal_year"` or `"calendar_year"`

- series:

  Series name as supplied

- metric_type:

  `"level"` for amounts, `"pct"` for shares of GDP and `"yoy_pct"` for
  real GDP growth and CPI inflation

- value:

  The forecast (numeric)

- unit:

  `"gbp_bn"` or `"pct"`

## Details

Each forecast is on the definitions of its day, so a change between two
events can be a reclassification rather than a new judgement.

The first year or two of a forecast are often already over when it is
published, and hold the outturn or estimate of the time.
[`obr_actual_vs_forecast()`](https://charlescoverdale.github.io/obr/reference/obr_actual_vs_forecast.md)
leaves these out.

The OBR also lists a restated March 2019 forecast and a supplementary
March 2020 one as memo items under some series. They are not returned.
The database labels the July 1997 Budget "July 1996"; this is corrected.

## See also

Other forecasts:
[`get_forecast_revisions()`](https://charlescoverdale.github.io/obr/reference/get_forecast_revisions.md),
[`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md),
[`obr_actual_vs_forecast()`](https://charlescoverdale.github.io/obr/reference/obr_actual_vs_forecast.md),
[`obr_compare_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_compare_vintages.md),
[`obr_forecast_panel()`](https://charlescoverdale.github.io/obr/reference/obr_forecast_panel.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  psnb <- get_forecasts("PSNB")

  # Every forecast of borrowing in 2024-25
  psnb[psnb$period == "2024-25", ]
})
#> ℹ Downloading the Historical Official Forecasts Database from the OBR...
#> ✔ Saved to cache.
#> Warning: The October 2026 forecasts database gives PSNB for 2025-26 the same value as
#> 2024-25 (149.8).
#> ℹ That is a mistake in the OBR's file. It affects the 2025-26 value of the
#>   newest forecast, which is outturn. `get_public_finances()` has the outturn.
#> # obr_tbl: 13 rows x 7 cols
#> # Source:       OBR Historical Official Forecasts Database, October 2026
#> # URL:          https://obr.uk/download/historical-official-forecasts-database-october-2026/
#> # Retrieved:    2026-12-27 07:29:27 UTC
#> # File MD5:     0b76f81d7985
#> # Package:      obr 0.6.3.9000
#> 
#>     forecast_date  period period_type series metric_type     value   unit
#> 469    March 2020 2024-25 fiscal_year   PSNB       level  57.92369 gbp_bn
#> 475 November 2020 2024-25 fiscal_year   PSNB       level  99.57407 gbp_bn
#> 482    March 2021 2024-25 fiscal_year   PSNB       level  74.43927 gbp_bn
#> 488  October 2021 2024-25 fiscal_year   PSNB       level  46.32206 gbp_bn
#> 495    March 2022 2024-25 fiscal_year   PSNB       level  36.52329 gbp_bn
#> 501 November 2022 2024-25 fiscal_year   PSNB       level  84.32658 gbp_bn
#> 508    March 2023 2024-25 fiscal_year   PSNB       level  85.39792 gbp_bn
#> 514 November 2023 2024-25 fiscal_year   PSNB       level  84.57033 gbp_bn
#> 521    March 2024 2024-25 fiscal_year   PSNB       level  87.22658 gbp_bn
#> 527  October 2024 2024-25 fiscal_year   PSNB       level 127.49186 gbp_bn
#> # ... with 3 more rows
options(op)
# }
```
