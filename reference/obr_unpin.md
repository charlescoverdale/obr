# Clear the pinned OBR EFO vintage

Removes any pin set by
[`obr_pin()`](https://charlescoverdale.github.io/obr/reference/obr_pin.md),
so that functions use the newest EFO again.

## Usage

``` r
obr_unpin()
```

## Value

Invisibly returns the previously pinned vintage (or `NULL` if no pin was
set).

## See also

Other vintage:
[`obr_as_of()`](https://charlescoverdale.github.io/obr/reference/obr_as_of.md),
[`obr_efo_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_efo_vintages.md),
[`obr_pin()`](https://charlescoverdale.github.io/obr/reference/obr_pin.md),
[`obr_pinned()`](https://charlescoverdale.github.io/obr/reference/obr_pinned.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  obr_pin("March 2025")
  obr_unpin()
})
#> ✔ Pinned EFO to "March 2025".
#> ✔ Unpinned EFO (was "March 2025").
options(op)
# }
```
