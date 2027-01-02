# Get every official forecast of a series

The forecast of one series made at each Budget or similar event, from
the OBR's Historical Official Forecasts Database. The longest series
start in 1970. Forecasts before June 2010 were made by HM Treasury.

## Usage

``` r
get_forecasts(series = "PSNB", refresh = FALSE)
```

## Arguments

- series:

  The series, by default `"PSNB"` (public sector net borrowing in GBP
  billion).
  [`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md)
  lists them.

- refresh:

  If `TRUE`, download the file again even if there is a saved copy.

## Value

An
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

There is a warning if the file repeats one year's outturn for the next,
as the October 2026 edition does.

## Details

There is one row for each forecast and year. The last example turns them
into a table with one column for each year, as in the OBR's file: read
down a column to see how the forecast for one year changed.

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
Budget is labelled "July 1996" in the file; this is corrected. In
`"PSNB_pct"`, eight figures in the forecasts of November 1995, 2000 and
2008 belong to an earlier forecast. They are missing (`NA`) here, with a
warning: 2.9 per cent for 2009-10 in November 2008 should be 8.0. Divide
`"PSNB"` by `"GDP"` instead.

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

  # One row for each forecast, one column for each year
  panel <- reshape(as.data.frame(borrowing)[c("forecast_date", "period", "value")],
                   direction = "wide", idvar = "forecast_date", timevar = "period")
  tail(panel[c("forecast_date", "value.2025-26", "value.2026-27")])
})
#> ℹ Downloading the Historical Official Forecasts Database from the OBR.
#> Warning: The October 2026 forecasts database gives PSNB for 2025-26 the same value as
#> 2024-25 (149.8).
#> ℹ That is a mistake in the OBR's file. It affects the 2025-26 value of the
#>   newest forecast, which is outturn. `get_public_finances()` has the outturn.
#>     forecast_date value.2025-26 value.2026-27
#> 519    March 2024      77.48232      68.66064
#> 526  October 2024     105.57651      88.45967
#> 533    March 2025     117.68750      97.16124
#> 540 November 2025     138.27003     112.09563
#> 547    March 2026     132.73508     115.46142
#> 554  October 2026     149.76900     133.19601
options(op)
# }
```
