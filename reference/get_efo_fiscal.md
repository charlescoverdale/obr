# Get EFO fiscal projections (net borrowing components)

Downloads (and caches) the fiscal workbook of the OBR's *Economic and
Fiscal Outlook* and returns the components of net borrowing (Table 6.5)
in tidy long format: current receipts, current expenditure,
depreciation, the current budget balance, investment and net borrowing.

## Usage

``` r
get_efo_fiscal(refresh = FALSE, vintage = NULL)
```

## Arguments

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

- vintage:

  Optional EFO edition, e.g. `"October 2024"`. If `NULL`, the edition
  set with
  [`obr_pin()`](https://charlescoverdale.github.io/obr/reference/obr_pin.md)
  or, without one, the newest.

## Value

An `obr_tbl` in GBP billion, one row per fiscal year and series, with
the columns described in
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md).
`heading` is `"Current budget"`, `"Capital budget"` or `""`;
depreciation appears under both.

## Details

Up to November 2025 the OBR published the current budget balance as
"Surplus on current budget" (a surplus is positive). From March 2026 it
is "Current budget deficit" (a deficit is positive). Labels and signs
are returned as published;
[`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md)
gives the surplus in every edition.

## See also

Other EFO:
[`get_efo_economy()`](https://charlescoverdale.github.io/obr/reference/get_efo_economy.md),
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md),
[`get_monthly_profiles()`](https://charlescoverdale.github.io/obr/reference/get_monthly_profiles.md),
[`list_efo_economy_measures()`](https://charlescoverdale.github.io/obr/reference/list_efo_economy_measures.md),
[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  efo <- get_efo_fiscal()
  efo[efo$series == "Net borrowing", ]
  obr_provenance(efo)$vintage

  # An earlier edition
  get_efo_fiscal(vintage = "October 2024")
})
#> ℹ Downloading the EFO fiscal tables from the OBR...
#> ✔ Saved to cache.
#> ℹ Downloading October 2024 EFO fiscal tables from the OBR...
#> ✔ Saved to cache.
#> # obr_tbl: 56 rows x 7 cols
#> # Source:       OBR Economic and Fiscal Outlook, October 2024
#> # URL:          https://obr.uk/download/october-2024-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Retrieved:    2026-12-27 07:29:22 UTC
#> # File MD5:     e647b168d466
#> # Package:      obr 0.6.3.9000
#> # Note:         OBR table 6.5 Components of net borrowing
#> 
#>     period period_type              series metric_type    value   unit
#> 1  2023-24 fiscal_year    Current receipts       level 1100.811 gbp_bn
#> 2  2024-25 fiscal_year    Current receipts       level 1148.687 gbp_bn
#> 3  2025-26 fiscal_year    Current receipts       level 1229.480 gbp_bn
#> 4  2026-27 fiscal_year    Current receipts       level 1290.534 gbp_bn
#> 5  2027-28 fiscal_year    Current receipts       level 1345.979 gbp_bn
#> 6  2028-29 fiscal_year    Current receipts       level 1389.767 gbp_bn
#> 7  2029-30 fiscal_year    Current receipts       level 1439.914 gbp_bn
#> 8  2023-24 fiscal_year Current expenditure       level 1087.805 gbp_bn
#> 9  2024-25 fiscal_year Current expenditure       level 1134.438 gbp_bn
#> 10 2025-26 fiscal_year Current expenditure       level 1182.846 gbp_bn
#>           heading
#> 1  Current budget
#> 2  Current budget
#> 3  Current budget
#> 4  Current budget
#> 5  Current budget
#> 6  Current budget
#> 7  Current budget
#> 8  Current budget
#> 9  Current budget
#> 10 Current budget
#> # ... with 46 more rows
options(op)
# }
```
