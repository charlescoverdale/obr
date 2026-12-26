# Pinning to a specific OBR publication

The OBR revises its forecast at every Budget and Spring forecast. Code
that reads “the latest forecast” therefore gives different numbers after
the next one. This guide shows how to fix the edition, so that an
analysis can be repeated.

## Which editions there are

``` r

library(obr)

editions <- obr_efo_vintages()
nrow(editions)
#> [1] 34
tail(editions[c("vintage", "date", "fiscal_tables", "economy_tables", "monthly_profiles")], 4)
#>          vintage       date fiscal_tables economy_tables monthly_profiles
#> 31    March 2025 2025-03-26          TRUE           TRUE             TRUE
#> 32 November 2025 2025-11-26          TRUE           TRUE             TRUE
#> 33    March 2026 2026-03-03          TRUE           TRUE             TRUE
#> 34  October 2026 2026-10-28          TRUE           TRUE             TRUE
```

The last three columns say which files the package can read for that
edition. The list is part of the package, so it needs no download. When
a new EFO comes out you can ask for it by name straight away; the
package warns that it does not know that edition yet.

## Asking for an edition

``` r

october_2024 <- get_efo_fiscal(vintage = "October 2024")
october_2024[october_2024$series == "Net borrowing", c("period", "value", "unit")]
#> # obr_tbl: 7 rows x 3 cols
#> # Source:       OBR Economic and Fiscal Outlook, October 2024
#> # URL:          https://obr.uk/download/october-2024-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Retrieved:    2026-12-26 09:37:27 GMT
#> # File MD5:     e647b168d466
#> # Package:      obr 0.6.3.9000
#> # Note:         OBR table 6.5 Components of net borrowing
#> 
#>     period     value   unit
#> 50 2023-24 121.87400 gbp_bn
#> 51 2024-25 127.49186 gbp_bn
#> 52 2025-26 105.57651 gbp_bn
#> 53 2026-27  88.45967 gbp_bn
#> 54 2027-28  72.16790 gbp_bn
#> 55 2028-29  71.90672 gbp_bn
#> 56 2029-30  70.58379 gbp_bn
```

[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md),
[`get_efo_economy()`](https://charlescoverdale.github.io/obr/reference/get_efo_economy.md),
[`get_monthly_profiles()`](https://charlescoverdale.github.io/obr/reference/get_monthly_profiles.md)
and
[`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md)
take `vintage` too. If the OBR’s website does not have that file, or
cannot be reached, you get an error. You never get another edition in
its place.

## Pinning an edition for the session

``` r

obr_pin("October 2024")
obr_pinned()
#> [1] "October 2024"

obr_provenance(get_efo_fiscal())$vintage
#> [1] "October 2024"

obr_unpin()
```

An explicit `vintage` argument takes priority over the pin.

## Which forecast was current on a date?

``` r

obr_as_of("2024-12-15")
#> [1] "October 2024"
```

Use it when an event has a date and you need the forecast people had at
the time.

## What is recorded with the data

Every table carries a record of where it came from.

``` r

str(obr_provenance(october_2024))
#> List of 7
#>  $ publication    : chr "EFO"
#>  $ vintage        : chr "October 2024"
#>  $ source_url     : chr "https://obr.uk/download/october-2024-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/"
#>  $ retrieved      : POSIXct[1:1], format: "2026-12-26 09:37:27"
#>  $ file_md5       : chr "e647b168d466d58a8c2943b960619921"
#>  $ package_version: chr "0.6.3.9000"
#>  $ notes          : chr "OBR table 6.5 Components of net borrowing"
```

`file_md5` is a fingerprint of the OBR’s file. If two people have the
same fingerprint, they used exactly the same file, whenever they
downloaded it. If the OBR corrects a file without renaming it, the
fingerprint changes.

The record stays with the data when you take a subset.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) drops it.

## Databases with every edition in one file

The Historical Official Forecasts Database holds all past forecasts, so
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md)
has no `vintage` argument. Choose the forecast from the result:

``` r

borrowing <- get_forecasts("PSNB")
borrowing[borrowing$forecast_date == "October 2024", c("forecast_date", "period", "value")]
#> # obr_tbl: 7 rows x 3 cols
#> # Source:       OBR Historical Official Forecasts Database, October 2026
#> # URL:          https://obr.uk/download/historical-official-forecasts-database-october-2026/
#> # Retrieved:    2026-12-26 09:40:33 GMT
#> # File MD5:     0b76f81d7985
#> # Package:      obr 0.6.3.9000
#> 
#>     forecast_date  period     value
#> 526  October 2024 2023-24 121.87400
#> 527  October 2024 2024-25 127.49186
#> 528  October 2024 2025-26 105.57651
#> 529  October 2024 2026-27  88.45967
#> 530  October 2024 2027-28  72.16790
#> 531  October 2024 2028-29  71.90672
#> 532  October 2024 2029-30  70.58379
```

This also covers forecasts from before March 2024, whose detailed fiscal
tables the package cannot read. The first year or two in each forecast
can be outturn.

## Files on your computer

Files are kept for seven days and then downloaded again, because the OBR
updates its databases during the year. Set `options(obr.cache_ttl = )`,
in hours, to change that. For work that has to be repeated exactly, keep
the files with the project:

``` r

options(obr.cache_dir = "data/obr", obr.cache_ttl = Inf)
```
