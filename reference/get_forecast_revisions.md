# Get OBR forecast revisions

Downloads (and caches) the OBR's Forecast Revisions Database. For every
forecast since November 2010, it splits the change in public sector net
borrowing from the forecast before into policy measures, classification
changes and one-offs, and everything else ("underlying": the economy,
new outturn data and the OBR's own judgements).

## Usage

``` r
get_forecast_revisions(unit = c("gbp_bn", "pct_gdp"), refresh = FALSE)
```

## Arguments

- unit:

  Character. Either `"gbp_bn"` (GBP billion, the default) or `"pct_gdp"`
  (per cent of GDP).

- refresh:

  Logical. If `TRUE`, re-download even if a cached copy exists. Defaults
  to `FALSE`.

## Value

An `obr_tbl` with columns:

- forecast_date:

  The forecast that made the change, e.g. `"November 2025"` (character).

- component:

  `"Total"`, `"Policy"`, `"Classifications and one-offs"` or
  `"Underlying"`, or a part of one of these, such as
  `"of which: receipts"` (character).

- parent:

  For a part, the component it belongs to: `"Policy"` or `"Underlying"`.
  `NA` for the four components (character).

- fiscal_year:

  The year whose forecast changed, e.g. `"2024-25"` (character).

- value:

  The change, in GBP billion or per cent of GDP (numeric). Positive
  means more borrowing: higher spending or lower receipts.

## Details

The policy rows include the indirect effects of policy that the OBR has
identified, so they differ from the sums in
[`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md),
which has only the direct cost of each measure.

The first year of a revision is sometimes the one that has just ended,
with a total and no components. The last often has policy rows and no
total, because no earlier forecast went that far; the OBR measures those
policy changes against departmental spending that keeps its share of
GDP.

`"July 2020"` is the forecast in that month's *Fiscal sustainability
report*, updated for the Summer Economic Update. The database calls it
"FSR+SEU 2020". It is not an *Economic and fiscal outlook*, so
[`obr_efo_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_efo_vintages.md)
does not list it.

## See also

Other forecasts:
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md),
[`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md),
[`obr_actual_vs_forecast()`](https://charlescoverdale.github.io/obr/reference/obr_actual_vs_forecast.md),
[`obr_compare_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_compare_vintages.md),
[`obr_forecast_panel()`](https://charlescoverdale.github.io/obr/reference/obr_forecast_panel.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  rev <- get_forecast_revisions()
  # The components, without their parts
  rev[rev$forecast_date == "November 2025" & is.na(rev$parent), ]
  # How much underlying changes in receipts added to borrowing
  rev[rev$forecast_date == "November 2025" &
        rev$component == "of which: receipts" &
        rev$parent %in% "Underlying", ]
})
#> ℹ Downloading the Forecast Revisions Database from the OBR...
#> ✔ Saved to cache.
#> ! The database has only zeros for the parts of these changes, so they are left
#>   out: "March 2026 policy".
#> # obr_tbl: 5 rows x 5 cols
#> # Source:       OBR Forecast Revisions Database, October 2026
#> # URL:          https://obr.uk/download/forecast-revisions-database-october-2026/
#> # Retrieved:    2026-12-26 10:15:03 UTC
#> # File MD5:     402ca3f0af75
#> # Package:      obr 0.6.3.9000
#> # Note:         Change in net borrowing from the forecast before, GBP billion. Positive is more borrowing.
#> 
#>      forecast_date          component     parent fiscal_year      value
#> 1570 November 2025 of which: receipts Underlying     2025-26  -1.443906
#> 1571 November 2025 of which: receipts Underlying     2026-27 -12.449313
#> 1572 November 2025 of which: receipts Underlying     2027-28 -16.006323
#> 1573 November 2025 of which: receipts Underlying     2028-29 -15.046142
#> 1574 November 2025 of which: receipts Underlying     2029-30 -14.021597
options(op)
# }
```
