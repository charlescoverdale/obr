# Get public sector receipts by tax type

Downloads (and caches) the OBR's Public Finances Databank and returns
public sector current receipts by tax in GBP billion, from 1999-00 to
the end of the forecast. The last two series, "Public sector current
receipts" and "National accounts taxes", are totals.

## Usage

``` r
get_receipts(refresh = FALSE)
```

## Arguments

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

## Value

An `obr_tbl` with the columns described in
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md).
`unit` is `"gbp_bn"`. Rows with `is_forecast` `TRUE` are OBR forecasts.

## See also

Other public finances:
[`get_expenditure()`](https://charlescoverdale.github.io/obr/reference/get_expenditure.md),
[`get_psnb()`](https://charlescoverdale.github.io/obr/reference/get_psnb.md),
[`get_psnd()`](https://charlescoverdale.github.io/obr/reference/get_psnd.md),
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  receipts <- get_receipts()
  receipts[grepl("income tax", receipts$series, ignore.case = TRUE), ]
})
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> # obr_tbl: 99 rows x 7 cols
#> # Source:       OBR Public Finances Databank, November 2026
#> # URL:          https://obr.uk/download/public-finances-databank-november-2026/
#> # Retrieved:    2026-12-27 07:29:25 UTC
#> # File MD5:     810ca33dbad2
#> # Package:      obr 0.6.3.9000
#> 
#>      period period_type                             series metric_type   value
#> 463 1999-00 fiscal_year Pay as your earn (PAYE) income tax       level  80.320
#> 464 2000-01 fiscal_year Pay as your earn (PAYE) income tax       level  89.778
#> 465 2001-02 fiscal_year Pay as your earn (PAYE) income tax       level  92.128
#> 466 2002-03 fiscal_year Pay as your earn (PAYE) income tax       level  94.681
#> 467 2003-04 fiscal_year Pay as your earn (PAYE) income tax       level 100.323
#> 468 2004-05 fiscal_year Pay as your earn (PAYE) income tax       level 107.546
#> 469 2005-06 fiscal_year Pay as your earn (PAYE) income tax       level 114.908
#> 470 2006-07 fiscal_year Pay as your earn (PAYE) income tax       level 123.424
#> 471 2007-08 fiscal_year Pay as your earn (PAYE) income tax       level 131.866
#> 472 2008-09 fiscal_year Pay as your earn (PAYE) income tax       level 126.418
#>       unit is_forecast
#> 463 gbp_bn       FALSE
#> 464 gbp_bn       FALSE
#> 465 gbp_bn       FALSE
#> 466 gbp_bn       FALSE
#> 467 gbp_bn       FALSE
#> 468 gbp_bn       FALSE
#> 469 gbp_bn       FALSE
#> 470 gbp_bn       FALSE
#> 471 gbp_bn       FALSE
#> 472 gbp_bn       FALSE
#> # ... with 89 more rows
options(op)
# }
```
