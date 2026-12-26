# Clear cached OBR files

Deletes all files downloaded and cached by the obr package. The next
function call will re-download fresh data from the OBR website.

## Usage

``` r
clear_cache()
```

## Value

Invisibly returns `NULL`.

## Details

Files are cached in `tools::R_user_dir("obr", "cache")`, or the
directory set with `options(obr.cache_dir = )`. Each edition of a
publication is cached separately, and a cached file is used for 7 days
before it is downloaded again, because the OBR sometimes corrects an
edition after publishing it; set `options(obr.cache_ttl = )` to a number
of hours to change this. If the OBR's website cannot be reached, the
newest copy you have is used, with a warning that names its edition.

In a folder set with `options(obr.cache_dir = )`, only files that obr
downloaded are deleted. Anything else there is left alone.

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = file.path(tempdir(), "obr"))
clear_cache()
#> Removed 0 cached files.
options(op)
# }
```
