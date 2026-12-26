# Summarise policy measures by fiscal event

Adds up the measures from
[`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md)
by fiscal event and year. As there, a positive value is a gain to the
Exchequer and reduces borrowing, for tax and spending alike.

## Usage

``` r
policy_measures_summary(x)
```

## Arguments

- x:

  An `obr_tbl` returned by
  [`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md).

## Value

An `obr_tbl` in date order, with columns:

- type:

  `"tax"` or `"spending"`.

- event:

  Fiscal event.

- fiscal_year:

  Fiscal year.

- value_mn:

  Total effect of the measures in `x`, in GBP million.

Provenance is preserved.

## See also

Other policy measures:
[`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  pm <- get_policy_measures(type = "tax", since = "2024-25")
  tail(policy_measures_summary(pm))
})
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> # obr_tbl: 6 rows x 4 cols
#> # Source:       OBR Policy Measures Database, October 2026
#> # URL:          https://obr.uk/download/policy-measures-database/
#> # Retrieved:    2026-12-26 10:15:05 UTC
#> # File MD5:     5b49628a95d7
#> # Package:      obr 0.6.3.9000
#> # Note:         Summed by event and year, GBP million. Positive reduces borrowing.
#> 
#>     type       event fiscal_year   value_mn
#> 679  tax Budget 2026     2026-27 -1748.9624
#> 680  tax Budget 2026     2027-28   344.5891
#> 681  tax Budget 2026     2028-29  3077.8107
#> 682  tax Budget 2026     2029-30  5759.3599
#> 683  tax Budget 2026     2030-31  6561.8140
#> 684  tax Budget 2026     2031-32  7519.4145
options(op)
# }
```
