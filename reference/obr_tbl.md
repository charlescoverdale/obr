# The tables that obr returns

The functions that read an OBR file return an `obr_tbl`: a data frame
that remembers which file it came from. Printing one shows the source
and the first ten rows. Everything else works as it does for any data
frame.

## Usage

``` r
# S3 method for class 'obr_tbl'
print(x, n = 10, ...)

# S3 method for class 'obr_tbl'
x[...]

# S3 method for class 'obr_tbl'
as.data.frame(x, ...)

# S3 method for class 'obr_tbl'
rbind(..., deparse.level = 1)
```

## Arguments

- x:

  An `obr_tbl`.

- n:

  Number of rows to print.

- ...:

  Passed on to the method for data frames; for
  [`rbind()`](https://rdrr.io/r/base/cbind.html), the tables to stack.

- deparse.level:

  Not used.

## Value

[`print()`](https://rdrr.io/r/base/print.html) returns `x`, invisibly.
`[` returns an `obr_tbl`, or a vector if one column is taken.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) and
[`rbind()`](https://rdrr.io/r/base/cbind.html) return a plain data
frame.

## Details

`attr(x, "source")` is a list with the `publication`, its edition
(`vintage`), the address (`source_url`), when the file was downloaded
(`retrieved`), a fingerprint of the file (`file_md5`) and any `notes`.
Two people with the same fingerprint used exactly the same file.

The record stays with a subset of the rows or columns.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) and
[`rbind()`](https://rdrr.io/r/base/cbind.html) drop it, since stacked
rows can come from different editions: add a column with the edition
before stacking.

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  finances <- get_public_finances()
  finances
  attr(finances, "source")$vintage
})
#> ℹ Using the Public Finances Databank saved on 2026-12-30.
#> [1] "November 2026"
options(op)
# }
```
