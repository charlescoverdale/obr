# Compare two EFO vintages

Gets the same EFO table from two editions and returns the values side by
side with the revision, `value_b - value_a`.

## Usage

``` r
obr_compare_vintages(
  vintage_a,
  vintage_b,
  what = "fiscal",
  refresh = FALSE,
  period_type = NULL
)
```

## Arguments

- vintage_a, vintage_b:

  EFO editions, e.g. `"October 2024"` and `"March 2026"`.
  [`obr_efo_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_efo_vintages.md)
  shows which edition has which tables.

- what:

  The table to compare: `"fiscal"` (Table 6.5, the default),
  `"inflation"` (1.7), `"labour"` (1.6), `"output_gap"` (1.14), or any
  `table_id` from
  [`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md),
  e.g. `"6.13"`.

- refresh:

  Logical. If `TRUE`, download again even if cached copies exist.
  Defaults to `FALSE`.

- period_type:

  Which rows to compare, as in
  [`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md).
  By default the quarterly rows if the table has any and every row if
  not.

## Value

An `obr_tbl` with columns `period`, `period_type`, `series`,
`metric_type`, `unit`, `heading`, `value_a`, `value_b` and `revision`
(`value_b - value_a`), plus `sub_sector` for Table 6.4. Labels are those
of `vintage_b`. The provenance is that of `vintage_b`, with the other
edition in the `notes`.

## Details

Rows are matched on period, series, heading and unit, ignoring capitals.
Only rows in both editions are returned. Series that are in one edition
and not the other, because the OBR added, dropped or renamed them, are
counted in a message. For instance the current budget balance is
"Surplus on current budget" up to November 2025 and "Current budget
deficit" since;
[`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md)
gives it on one basis.

An index is only matched with an index on the same base. When the OBR
moves its base year, compare the growth rates.

## See also

Other forecasts:
[`get_forecast_revisions()`](https://charlescoverdale.github.io/obr/reference/get_forecast_revisions.md),
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md),
[`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md),
[`obr_actual_vs_forecast()`](https://charlescoverdale.github.io/obr/reference/obr_actual_vs_forecast.md),
[`obr_forecast_panel()`](https://charlescoverdale.github.io/obr/reference/obr_forecast_panel.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  change <- obr_compare_vintages("March 2026", "October 2026")
  change[change$series == "Net borrowing", ]

  # Annual inflation forecasts
  obr_compare_vintages("March 2026", "October 2026",
                       what = "inflation", period_type = "calendar_year")

  # Any other table, here debt interest
  obr_compare_vintages("March 2026", "October 2026", what = "6.16")
})
#> ℹ Downloading March 2026 EFO fiscal tables from the OBR...
#> ✔ Saved to cache.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> ℹ Downloading March 2026 EFO economy tables from the OBR...
#> ✔ Saved to cache.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> # obr_tbl: 60 rows x 9 cols
#> # Source:       OBR Economic and Fiscal Outlook, October 2026
#> # URL:          https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Retrieved:    2026-12-27 07:29:21 UTC
#> # File MD5:     09851806b48f
#> # Package:      obr 0.6.3.9000
#> # Note:         value_a is March 2026 (https://obr.uk/download/march-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/), value_b is October 2026; revision = value_b - value_a.
#> 
#>     period period_type                              series metric_type   unit
#> 1  2025-26 fiscal_year Debt interest on conventional gilts       level gbp_bn
#> 2  2026-27 fiscal_year Debt interest on conventional gilts       level gbp_bn
#> 3  2027-28 fiscal_year Debt interest on conventional gilts       level gbp_bn
#> 4  2028-29 fiscal_year Debt interest on conventional gilts       level gbp_bn
#> 5  2029-30 fiscal_year Debt interest on conventional gilts       level gbp_bn
#> 6  2030-31 fiscal_year Debt interest on conventional gilts       level gbp_bn
#> 7  2025-26 fiscal_year                      Existing stock       level gbp_bn
#> 8  2026-27 fiscal_year                      Existing stock       level gbp_bn
#> 9  2027-28 fiscal_year                      Existing stock       level gbp_bn
#> 10 2028-29 fiscal_year                      Existing stock       level gbp_bn
#>                                heading  value_a  value_b     revision
#> 1                                      41.97989 41.97423 -0.005662046
#> 2                                      52.51457 53.43379  0.919219346
#> 3                                      61.78707 63.25428  1.467209234
#> 4                                      71.27440 75.05769  3.783288460
#> 5                                      80.34729 85.27561  4.928318992
#> 6                                      89.25044 94.51996  5.269520420
#> 7  Debt interest on conventional gilts 39.16476 41.97423  2.809467174
#> 8  Debt interest on conventional gilts 34.93194 47.88586 12.953918608
#> 9  Debt interest on conventional gilts 32.76195 44.13589 11.373943498
#> 10 Debt interest on conventional gilts 31.30840 41.06565  9.757245859
#> # ... with 50 more rows
options(op)
# }
```
