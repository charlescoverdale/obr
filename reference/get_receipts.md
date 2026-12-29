# Get public sector receipts by tax

What each tax and other source of income brings in, by financial year
from 1999-00 to the end of the latest forecast, in GBP billion. The last
two series, "Public sector current receipts" and "National accounts
taxes", are totals, so do not add up the whole column.

## Usage

``` r
get_receipts(refresh = FALSE)
```

## Arguments

- refresh:

  If `TRUE`, download the file again even if there is a saved copy.

## Value

An
[obr_tbl](https://charlescoverdale.github.io/obr/reference/obr_tbl.md)
with the columns described in
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md).
`unit` is `"gbp_bn"`.

## Details

Receipts are counted in the year the tax is due (accrued), as in the
national accounts, not when it is paid. HMRC's monthly figures count
cash, so the two differ: VAT most of all in 2020-21, when businesses
could pay later.

## See also

Other public finances:
[`get_psnb()`](https://charlescoverdale.github.io/obr/reference/get_psnb.md),
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  receipts <- get_receipts()
  receipts[receipts$series == "VAT (net of VAT refunds)", ]
})
#> ℹ Using the Public Finances Databank saved on 2026-12-29.
#> # obr_tbl: 33 rows x 7 cols
#> # Source:     OBR Public Finances Databank, November 2026
#> # Address:    https://obr.uk/download/public-finances-databank-november-2026/
#> # Downloaded: 2026-12-29
#> 
#>     period period_type                   series metric_type  value   unit
#> 1  1999-00 fiscal_year VAT (net of VAT refunds)       level 56.923 gbp_bn
#> 2  2000-01 fiscal_year VAT (net of VAT refunds)       level 59.040 gbp_bn
#> 3  2001-02 fiscal_year VAT (net of VAT refunds)       level 61.738 gbp_bn
#> 4  2002-03 fiscal_year VAT (net of VAT refunds)       level 63.988 gbp_bn
#> 5  2003-04 fiscal_year VAT (net of VAT refunds)       level 70.460 gbp_bn
#> 6  2004-05 fiscal_year VAT (net of VAT refunds)       level 72.311 gbp_bn
#> 7  2005-06 fiscal_year VAT (net of VAT refunds)       level 73.303 gbp_bn
#> 8  2006-07 fiscal_year VAT (net of VAT refunds)       level 78.903 gbp_bn
#> 9  2007-08 fiscal_year VAT (net of VAT refunds)       level 80.853 gbp_bn
#> 10 2008-09 fiscal_year VAT (net of VAT refunds)       level 75.817 gbp_bn
#>    is_forecast
#> 1        FALSE
#> 2        FALSE
#> 3        FALSE
#> 4        FALSE
#> 5        FALSE
#> 6        FALSE
#> 7        FALSE
#> 8        FALSE
#> 9        FALSE
#> 10       FALSE
#> # ... with 23 more rows
options(op)
# }
```
