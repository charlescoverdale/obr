# Extract OBR provenance metadata

Returns the provenance list attached to an `obr_tbl`: the OBR
publication it came from, the publication vintage, the source URL,
retrieval time, file fingerprint, and package version.

## Usage

``` r
obr_provenance(x)
```

## Arguments

- x:

  An `obr_tbl` (or any object; returns `NULL` if none attached).

## Value

A named list of provenance fields, or `NULL` if no provenance is
attached. Fields:

- publication:

  Short code: `"EFO"`, `"EFO-MP"` (monthly profiles), `"PFD"`
  (databank), `"HFD"` (historical forecasts), `"FRD"` (forecast
  revisions), `"PMD"` (policy measures) or `"WTR"` (welfare trends).

- vintage:

  Publication vintage label, e.g. `"March 2026"`.

- source_url:

  Canonical OBR download URL the data came from.

- retrieved:

  `POSIXct` time the file was downloaded.

- file_md5:

  MD5 fingerprint of the underlying spreadsheet.

- package_version:

  `obr` package version that produced the object.

- notes:

  Optional free-text notes, or `NULL`.

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  psnb <- get_psnb()
  obr_provenance(psnb)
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
#> [1] "2026-12-26 10:15:03 UTC"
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
