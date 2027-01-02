# Get every aggregate in the Public Finances Databank

Receipts, spending, borrowing and debt in their various measures,
nominal GDP, the output gap and the GDP deflator, by financial year. The
longest series start in 1946-47.

## Usage

``` r
get_public_finances(refresh = FALSE)
```

## Arguments

- refresh:

  If `TRUE`, download the file again even if there is a saved copy.

## Value

An
[obr_tbl](https://charlescoverdale.github.io/obr/reference/obr_tbl.md)
with one row for each series and year, and columns:

- period:

  Financial year, such as `"2024-25"`.

- period_type:

  `"fiscal_year"`.

- series:

  The OBR's name for the series.

- metric_type:

  `"level"`, or `"pct"` for the output gap and `"index"` for the GDP
  deflator.

- value:

  The number.

- unit:

  `"gbp_bn"` (GBP billion), or `"pct"` for the output gap and `"index"`
  for the GDP deflator.

- is_forecast:

  `TRUE` for the years the OBR forecasts. `NA`, with a warning, if the
  sheet no longer says where the forecast starts.

## Details

The databank joins outturn from the Office for National Statistics to
the forecast in the latest *Economic and Fiscal Outlook*. `is_forecast`
marks the forecast years, going by the OBR's note on the sheet. For
history only, use `x[!x$is_forecast, ]`.

Borrowing below zero is a surplus. Debt is at the end of March, in GBP
billion, where `get_forecasts("PSND")` is a share of GDP.

Outturn is revised, and the databank catches up only when the OBR next
issues it. The ONS has newer figures every month: `ons_get("DZLS")` in
the ons package gives borrowing.

## See also

Other public finances:
[`get_receipts()`](https://charlescoverdale.github.io/obr/reference/get_receipts.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  finances <- get_public_finances()
  unique(finances$series)

  finances[finances$series == "Public sector net borrowing", ]
})
#> ℹ Downloading the Public Finances Databank from the OBR.
#> # obr_tbl: 86 rows x 7 cols
#> # Source:     OBR Public Finances Databank, November 2026
#> # Address:    https://obr.uk/download/public-finances-databank-november-2026/
#> # Downloaded: 2027-01-02
#> 
#>      period period_type                      series metric_type  value   unit
#> 860 1946-47 fiscal_year Public sector net borrowing       level  0.629 gbp_bn
#> 861 1947-48 fiscal_year Public sector net borrowing       level  0.079 gbp_bn
#> 862 1948-49 fiscal_year Public sector net borrowing       level -0.496 gbp_bn
#> 863 1949-50 fiscal_year Public sector net borrowing       level -0.587 gbp_bn
#> 864 1950-51 fiscal_year Public sector net borrowing       level -0.466 gbp_bn
#> 865 1951-52 fiscal_year Public sector net borrowing       level -0.069 gbp_bn
#> 866 1952-53 fiscal_year Public sector net borrowing       level  0.209 gbp_bn
#> 867 1953-54 fiscal_year Public sector net borrowing       level  0.418 gbp_bn
#> 868 1954-55 fiscal_year Public sector net borrowing       level  0.257 gbp_bn
#> 869 1955-56 fiscal_year Public sector net borrowing       level -0.038 gbp_bn
#>     is_forecast
#> 860       FALSE
#> 861       FALSE
#> 862       FALSE
#> 863       FALSE
#> 864       FALSE
#> 865       FALSE
#> 866       FALSE
#> 867       FALSE
#> 868       FALSE
#> 869       FALSE
#> # ... with 76 more rows
options(op)
# }
```
