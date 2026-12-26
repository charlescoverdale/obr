# Get the OBR monthly profiles for the public finances

Downloads (and caches) the monthly profiles the OBR publishes a few
weeks after each *Economic and Fiscal Outlook* (EFO). They spread the
EFO's forecast for the current fiscal year over its twelve months, for
receipts, spending, borrowing, debt and the central government net cash
requirement (CGNCR), so that each month's public sector finances from
the ONS can be compared with the forecast.

## Usage

``` r
get_monthly_profiles(
  sheet = c("profiles", "cgncr"),
  vintage = NULL,
  refresh = FALSE
)
```

## Arguments

- sheet:

  `"profiles"` (the default) for receipts, spending, borrowing and debt,
  or `"cgncr"` for the breakdown of the CGNCR, which starts with the
  October 2024 edition.

- vintage:

  Optional EFO edition, e.g. `"March 2026"`, from November 2020. If
  `NULL`, the edition set with
  [`obr_pin()`](https://charlescoverdale.github.io/obr/reference/obr_pin.md)
  or, without one, the newest.

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

## Value

An `obr_tbl` with columns `period`, `period_type`, `series`,
`metric_type`, `value`, `unit` and `heading`. Each series has twelve
rows with `period_type` `"month"` (`period` is `"YYYY-MM"`) and one with
`"fiscal_year"` for the full year, apart from a few the OBR gives only
by month or only for the year.

Values are in GBP billion except four memo items: net borrowing and net
debt as a per cent of GDP, RPI inflation, and in March 2022 an index of
real GDP. `unit` tells them apart.

Some rows appear twice, such as "VAT", which is under both "HMRC cash
receipts" and "Central government current receipts" (accrued). `heading`
holds the rows a series is part of, outermost first and joined by
`" > "`, or `""`.

## Details

The OBR calls the profiles broad-brush and illustrative; see the Notes
sheet of its workbook. Labels are kept as published, spelling included.

## See also

Other EFO:
[`get_efo_economy()`](https://charlescoverdale.github.io/obr/reference/get_efo_economy.md),
[`get_efo_fiscal()`](https://charlescoverdale.github.io/obr/reference/get_efo_fiscal.md),
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md),
[`list_efo_economy_measures()`](https://charlescoverdale.github.io/obr/reference/list_efo_economy_measures.md),
[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  mp <- get_monthly_profiles()

  # Net borrowing by month
  mp[mp$series == "Public sector net borrowing" & mp$period_type == "month", ]

  # VAT, as cash and as accrued
  mp[mp$series == "VAT" & mp$period_type == "fiscal_year", ]

  # What makes up the central government net cash requirement
  get_monthly_profiles("cgncr")
})
#> ℹ Downloading the EFO monthly profiles from the OBR...
#> ✔ Saved to cache.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> # obr_tbl: 78 rows x 7 cols
#> # Source:       OBR EFO Monthly Profiles, October 2026
#> # URL:          https://obr.uk/download/october-2026-economic-and-fiscal-outlook-monthly-profiles/
#> # Retrieved:    2026-12-26 10:15:05 UTC
#> # File MD5:     50e68c9367d5
#> # Package:      obr 0.6.3.9000
#> # Note:         The OBR calls its monthly profiles broad-brush and illustrative.
#> 
#>     period period_type series metric_type     value   unit heading
#> 1  2026-04       month  CGNCR       level  15.54500 gbp_bn        
#> 2  2026-05       month  CGNCR       level  25.31200 gbp_bn        
#> 3  2026-06       month  CGNCR       level  19.18500 gbp_bn        
#> 4  2026-07       month  CGNCR       level   2.82800 gbp_bn        
#> 5  2026-08       month  CGNCR       level  10.07139 gbp_bn        
#> 6  2026-09       month  CGNCR       level  18.67817 gbp_bn        
#> 7  2026-10       month  CGNCR       level  22.30966 gbp_bn        
#> 8  2026-11       month  CGNCR       level  21.74958 gbp_bn        
#> 9  2026-12       month  CGNCR       level  20.69694 gbp_bn        
#> 10 2027-01       month  CGNCR       level -47.41998 gbp_bn        
#> # ... with 68 more rows
options(op)
# }
```
