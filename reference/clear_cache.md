# Delete the files that obr has saved

The package saves each workbook it downloads and uses the saved copy for
seven days. This deletes the copies, so the next call downloads again.
To replace one file only, use `refresh = TRUE` in the function that
reads it.

## Usage

``` r
clear_cache()
```

## Value

`NULL`, invisibly.

## Details

Two options change how files are saved:

- `options(obr.cache_dir = "data/obr")` saves them in that folder. The
  default is `tools::R_user_dir("obr", "cache")`. In a folder of your
  own, only files that obr downloaded are deleted.

- `options(obr.cache_ttl = 24)` uses a copy for that number of hours.
  `Inf` never downloads the same edition twice.

Neither option stops a new edition from being used once the OBR
publishes it. To keep to one, name it with `vintage` in
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
or
[`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md).
The other functions have no such argument.

If the OBR's website cannot be reached, the newest saved copy is used
however old it is, with a warning that gives its edition and date.

## Examples

``` r
op <- options(obr.cache_dir = file.path(tempdir(), "obr"))
clear_cache()
#> Deleted 0 saved files.
options(op)
```
