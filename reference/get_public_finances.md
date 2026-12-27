# Get all Public Finances Databank aggregates

Downloads (and caches) the OBR's Public Finances Databank and returns
every fiscal aggregate on its GBP billion sheet in tidy long format:
receipts, spending, deficit and debt measures, nominal GDP, the output
gap and the GDP deflator. The longest series start in 1946-47.

## Usage

``` r
get_public_finances(refresh = FALSE)
```

## Arguments

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

## Value

An `obr_tbl` (a `data.frame` with provenance, see
[`obr_provenance()`](https://charlescoverdale.github.io/obr/reference/obr_provenance.md))
with columns:

- period:

  Fiscal year (character, e.g. `"2024-25"`)

- period_type:

  `"fiscal_year"`

- series:

  Series name as published

- metric_type:

  `"level"`, except `"pct"` for the output gap and `"index"` for the GDP
  deflator

- value:

  The value (numeric)

- unit:

  `"gbp_bn"`, except `"pct"` for the output gap (per cent of GDP) and
  `"index"` for the GDP deflator

- is_forecast:

  `TRUE` for the years the OBR forecasts, `FALSE` for outturn

## Details

The databank joins outturn from the Office for National Statistics to
the forecast in the latest *Economic and Fiscal Outlook*. `is_forecast`
marks the forecast years, using the OBR's note on the sheet. Leave them
out for a history: `x[!x$is_forecast, ]`.

## See also

Other public finances:
[`get_expenditure()`](https://charlescoverdale.github.io/obr/reference/get_expenditure.md),
[`get_psnb()`](https://charlescoverdale.github.io/obr/reference/get_psnb.md),
[`get_psnd()`](https://charlescoverdale.github.io/obr/reference/get_psnd.md),
[`get_receipts()`](https://charlescoverdale.github.io/obr/reference/get_receipts.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  pf <- get_public_finances()
  unique(pf$series)
  obr_provenance(pf)
})
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> $publication
#> [1] "PFD"
#> 
#> $vintage
#> [1] "November 2026"
#> 
#> $source_url
#> [1] "https://obr.uk/download/public-finances-databank-november-2026/"
#> 
#> $retrieved
#> [1] "2026-12-27 07:29:25 UTC"
#> 
#> $file_md5
#> [1] "810ca33dbad2161724489fb8022429f4"
#> 
#> $package_version
#> [1] "0.6.3.9000"
#> 
#> $notes
#> NULL
#> 
options(op)
# }
```
