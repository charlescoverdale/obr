# Get an EFO detailed forecast table

Downloads (and caches) the workbook that holds a table of the OBR's
*Economic and Fiscal Outlook* (EFO) detailed forecast tables and returns
the table in tidy long format.
[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md)
lists the tables.

## Usage

``` r
get_efo_table(table_id, vintage = NULL, refresh = FALSE, period_type = NULL)
```

## Arguments

- table_id:

  Character. The table, e.g. `"6.5"` or `"1.7"`. See
  [`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md).

- vintage:

  Optional EFO edition, e.g. `"October 2024"`. If `NULL`, the edition
  set with
  [`obr_pin()`](https://charlescoverdale.github.io/obr/reference/obr_pin.md)
  or, without one, the newest.

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

- period_type:

  Which rows to return: `"quarter"`, `"calendar_year"`, `"fiscal_year"`
  or `"all"`. The default, `NULL`, returns the quarterly rows if the
  table has any and every row if not.

## Value

An `obr_tbl` with columns `period`, `period_type`, `series`,
`metric_type`, `value`, `unit` and `heading`. Table 6.4 also has
`sub_sector`. `period_type` is `"academic_year"` or
`"october_september_year"` in the few tables on those years. The sheet's
own title is in the `notes` of
[`obr_provenance()`](https://charlescoverdale.github.io/obr/reference/obr_provenance.md).

`NULL`, with a warning, if the edition does not have the table or its
sheet holds only a reference to the EFO report.

## Details

**Which series a row belongs to.** Many tables repeat the same row or
column name under several headings: Table 6.1 has "Consumption" for
central government, local government and the Bank of England, and Table
1.7 has "CPI" twice, as a growth rate and as an index. `heading` holds
the headings a row sits under, outermost first and joined by `" > "`, or
`""` if it has none. Use `heading` and `series` together, or `series`
with `unit`, to pick one series.

**Units.** `unit` and `metric_type` come from the sheet: the label if it
states a unit, otherwise the nearest heading, the unit line or the
title. For the few series whose unit the OBR leaves to the reader (hours
worked, oil prices) the package supplies it.

**Quarters and years.** Most economy tables have quarterly,
calendar-year and fiscal-year rows. The default is the quarterly rows
where there are any, and every row otherwise. Use `period_type` for the
others. The annual rows are the OBR's own, not sums or averages made
here.

**Editions.** The economy tables can be read from March 2020 and the
fiscal tables from March 2024
([`obr_efo_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_efo_vintages.md)
shows which edition has which). `table_id` means the same table in every
edition, even where the OBR numbered it differently. Labels are kept as
published, so a series can change its name between editions.

**Corrections.** Where the OBR has plainly mistyped a year, as in the
rent growth table of October 2026 ("2028-29", "2023-30", "2030-31"), it
is put right with a message. The electricity price is in pounds per
megawatt-hour in every edition, although editions before October 2026
head it "Pence per MWh".

## See also

Other EFO:
[`get_efo_economy()`](https://charlescoverdale.github.io/obr/reference/get_efo_economy.md),
[`get_efo_fiscal()`](https://charlescoverdale.github.io/obr/reference/get_efo_fiscal.md),
[`get_monthly_profiles()`](https://charlescoverdale.github.io/obr/reference/get_monthly_profiles.md),
[`list_efo_economy_measures()`](https://charlescoverdale.github.io/obr/reference/list_efo_economy_measures.md),
[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  # Components of net borrowing
  get_efo_table("6.5")

  # CPI inflation by category, by calendar year
  get_efo_table("1.19", period_type = "calendar_year")

  # Table 6.1 has the same rows for each part of the public sector
  spending <- get_efo_table("6.1")
  spending[spending$series == "Consumption", ]

  # An earlier edition
  get_efo_table("6.5", vintage = "October 2024")
})
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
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
