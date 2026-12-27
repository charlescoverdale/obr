# Get EFO economy projections

Downloads (and caches) the economy workbook of the OBR's *Economic and
Fiscal Outlook* and returns one of its headline tables in tidy long
format: inflation (Table 1.7), the labour market (Table 1.6) or the
output gap (Table 1.14). Inflation and the labour market run from 2008
to the end of the forecast. The output gap runs from 1972 to the newest
quarter with data; for the forecast of it, by fiscal year, see
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md).

## Usage

``` r
get_efo_economy(
  measure = c("inflation", "labour", "output_gap"),
  refresh = FALSE,
  vintage = NULL,
  period_type = "quarter"
)
```

## Arguments

- measure:

  Character. `"inflation"` (the default), `"labour"` or `"output_gap"`.
  See
  [`list_efo_economy_measures()`](https://charlescoverdale.github.io/obr/reference/list_efo_economy_measures.md).

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

- vintage:

  Optional EFO edition, e.g. `"October 2024"`. If `NULL`, the edition
  set with
  [`obr_pin()`](https://charlescoverdale.github.io/obr/reference/obr_pin.md)
  or, without one, the newest.

- period_type:

  `"quarter"` (the default), `"calendar_year"`, `"fiscal_year"` or
  `"all"`.

## Value

An `obr_tbl` with the columns described in
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md).

## Details

The inflation table holds each price measure twice, as a rate of growth
on a year earlier and as an index. Choose with `metric_type`
(`"yoy_pct"` or `"index"`), or with `heading`.

## See also

Other EFO:
[`get_efo_fiscal()`](https://charlescoverdale.github.io/obr/reference/get_efo_fiscal.md),
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md),
[`get_monthly_profiles()`](https://charlescoverdale.github.io/obr/reference/get_monthly_profiles.md),
[`list_efo_economy_measures()`](https://charlescoverdale.github.io/obr/reference/list_efo_economy_measures.md),
[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  inf <- get_efo_economy("inflation")
  inf[inf$series == "CPI" & inf$metric_type == "yoy_pct", ]

  # Annual unemployment
  get_efo_economy("labour", period_type = "calendar_year")

  # An earlier edition
  get_efo_economy("inflation", vintage = "October 2024")
})
#> ℹ Downloading the EFO economy tables from the OBR...
#> ✔ Saved to cache.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> ℹ Downloading October 2024 EFO economy tables from the OBR...
#> ✔ Saved to cache.
#> # obr_tbl: 1246 rows x 7 cols
#> # Source:       OBR Economic and Fiscal Outlook, October 2024
#> # URL:          https://obr.uk/download/october-2024-economic-and-fiscal-outlook-detailed-forecast-tables-economy/
#> # Retrieved:    2026-12-27 07:29:20 UTC
#> # File MD5:     eb2f821747fb
#> # Package:      obr 0.6.3.9000
#> # Note:         OBR table 1.7 Inflation
#> 
#>    period period_type series metric_type       value unit             heading
#> 1  2008Q1     quarter    RPI     yoy_pct  3.99014778  pct year-on-year growth
#> 2  2008Q2     quarter    RPI     yoy_pct  4.36257877  pct year-on-year growth
#> 3  2008Q3     quarter    RPI     yoy_pct  4.95734750  pct year-on-year growth
#> 4  2008Q4     quarter    RPI     yoy_pct  2.73276136  pct year-on-year growth
#> 5  2009Q1     quarter    RPI     yoy_pct -0.07895152  pct year-on-year growth
#> 6  2009Q2     quarter    RPI     yoy_pct -1.26954637  pct year-on-year growth
#> 7  2009Q3     quarter    RPI     yoy_pct -1.38015642  pct year-on-year growth
#> 8  2009Q4     quarter    RPI     yoy_pct  0.61862048  pct year-on-year growth
#> 9  2010Q1     quarter    RPI     yoy_pct  3.95069532  pct year-on-year growth
#> 10 2010Q2     quarter    RPI     yoy_pct  5.14348440  pct year-on-year growth
#> # ... with 1236 more rows
options(op)
# }
```
