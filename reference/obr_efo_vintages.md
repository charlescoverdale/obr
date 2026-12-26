# List OBR Economic and Fiscal Outlooks

Every Economic and Fiscal Outlook (EFO) from the first, in June 2010, to
the newest this version of the package knows, with its publication date
and which of its workbooks the package can read.

## Usage

``` r
obr_efo_vintages()
```

## Value

A data frame with one row per edition, oldest first, and columns:

- publication:

  Always `"EFO"`.

- vintage:

  Label of the edition, e.g. `"March 2026"`.

- date:

  Publication date (Date).

- slug:

  The edition's name in the OBR's download addresses.

- fiscal_tables:

  `TRUE` if the package can read the fiscal tables (numbers starting 6),
  from March 2024.

- economy_tables:

  `TRUE` if it can read the economy tables (numbers starting 1), from
  March 2020.

- monthly_profiles:

  `TRUE` if it can read the monthly profiles, from November 2020.

## Details

Pass a `vintage` to
[`obr_pin()`](https://charlescoverdale.github.io/obr/reference/obr_pin.md),
[`get_efo_fiscal()`](https://charlescoverdale.github.io/obr/reference/get_efo_fiscal.md),
[`get_efo_economy()`](https://charlescoverdale.github.io/obr/reference/get_efo_economy.md),
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md),
[`get_monthly_profiles()`](https://charlescoverdale.github.io/obr/reference/get_monthly_profiles.md),
[`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md)
or
[`obr_compare_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_compare_vintages.md).
Headline figures from every edition are in
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md),
whatever the last three columns say.

## See also

Other vintage:
[`obr_as_of()`](https://charlescoverdale.github.io/obr/reference/obr_as_of.md),
[`obr_pin()`](https://charlescoverdale.github.io/obr/reference/obr_pin.md),
[`obr_pinned()`](https://charlescoverdale.github.io/obr/reference/obr_pinned.md),
[`obr_unpin()`](https://charlescoverdale.github.io/obr/reference/obr_unpin.md)

## Examples

``` r
tail(obr_efo_vintages(), 5)
#>    publication       vintage       date
#> 30         EFO  October 2024 2024-10-30
#> 31         EFO    March 2025 2025-03-26
#> 32         EFO November 2025 2025-11-26
#> 33         EFO    March 2026 2026-03-03
#> 34         EFO  October 2026 2026-10-28
#>                                         slug fiscal_tables economy_tables
#> 30  october-2024-economic-and-fiscal-outlook          TRUE           TRUE
#> 31    march-2025-economic-and-fiscal-outlook          TRUE           TRUE
#> 32 november-2025-economic-and-fiscal-outlook          TRUE           TRUE
#> 33    march-2026-economic-and-fiscal-outlook          TRUE           TRUE
#> 34  october-2026-economic-and-fiscal-outlook          TRUE           TRUE
#>    monthly_profiles
#> 30             TRUE
#> 31             TRUE
#> 32             TRUE
#> 33             TRUE
#> 34             TRUE

# Editions with the detailed fiscal tables
with(obr_efo_vintages(), vintage[fiscal_tables])
#> [1] "March 2024"    "October 2024"  "March 2025"    "November 2025"
#> [5] "March 2026"    "October 2026" 
```
