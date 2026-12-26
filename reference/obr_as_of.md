# Find the OBR publication that was current on a given date

Returns the most recent EFO that had been published on or before `date`.
Useful for reproducing analyses as they would have looked at a given
point in time, before subsequent forecast revisions.

## Usage

``` r
obr_as_of(date, publication = "EFO")
```

## Arguments

- date:

  A single Date, or text in the form `"2024-11-15"`.

- publication:

  Currently only `"EFO"` is supported.

## Value

A length-one character vector containing the vintage label, e.g.
`"October 2024"`.

## Details

The dates are part of the package, so it cannot know an EFO published
after its own release. If `date` is more than 90 days after the newest
one it knows, a warning says so.

## See also

Other vintage:
[`obr_efo_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_efo_vintages.md),
[`obr_pin()`](https://charlescoverdale.github.io/obr/reference/obr_pin.md),
[`obr_pinned()`](https://charlescoverdale.github.io/obr/reference/obr_pinned.md),
[`obr_unpin()`](https://charlescoverdale.github.io/obr/reference/obr_unpin.md)

## Examples

``` r
obr_as_of("2024-11-15")
#> [1] "October 2024"
obr_as_of(Sys.Date())
#> [1] "October 2026"
```
