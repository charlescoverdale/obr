# Bind the rows of several obr_tbls

Stacks tables from different functions or editions. They need not have
the same columns: one that a table lacks is filled with `""` for
`heading` and `NA` otherwise. The provenance of the result names every
source.

## Usage

``` r
# S3 method for class 'obr_tbl'
rbind(
  ...,
  deparse.level = 1,
  make.row.names = TRUE,
  stringsAsFactors = FALSE,
  factor.exclude = TRUE
)
```

## Arguments

- ...:

  `obr_tbl`s. `NULL`s are skipped. If one is a plain data frame, R uses
  its own method for data frames, which needs the same columns in all.

- deparse.level, make.row.names, stringsAsFactors, factor.exclude:

  Ignored. They are here because
  [`rbind()`](https://rdrr.io/r/base/cbind.html) passes them.

## Value

An `obr_tbl`.

## Details

Stacking two editions does not say which row came from which. Add a
column first, as in the example.

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  march   <- get_efo_fiscal(vintage = "March 2026")
  october <- get_efo_fiscal(vintage = "October 2026")
  march$edition   <- "March 2026"
  october$edition <- "October 2026"
  both <- rbind(march, october)
  both[both$series == "Net borrowing", c("edition", "period", "value")]
})
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> # obr_tbl: 12 rows x 3 cols
#> # Source:       OBR Economic and Fiscal Outlook, March 2026; October 2026
#> # URL:          https://obr.uk/download/march-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/; https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Retrieved:    2026-12-27 07:29:21 UTC
#> # File MD5:     5b5eeaf79b96
#> # Package:      obr 0.6.3.9000
#> # Note:         OBR table 6.5 Components of net borrowing
#> 
#>         edition  period     value
#> 43   March 2026 2025-26 132.73508
#> 44   March 2026 2026-27 115.46142
#> 45   March 2026 2027-28  96.46737
#> 46   March 2026 2028-29  86.01563
#> 47   March 2026 2029-30  63.40344
#> 48   March 2026 2030-31  59.01991
#> 91 October 2026 2026-27 133.19601
#> 92 October 2026 2027-28 111.98047
#> 93 October 2026 2028-29  99.53613
#> 94 October 2026 2029-30  73.78046
#> # ... with 2 more rows
options(op)
# }
```
