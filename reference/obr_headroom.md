# Compute the stability-rule margin from the EFO forecast

Returns the current budget surplus in every year of an EFO forecast,
from Table 6.5 (Components of net borrowing). The Charter for Budget
Responsibility's stability rule is that the current budget must be in
surplus in the target year, so the value in that year is the margin, or
"headroom", against the rule: positive means the rule is met with room
to spare, negative that it is missed.

## Usage

``` r
obr_headroom(vintage = NULL, target_year = NULL, refresh = FALSE)
```

## Arguments

- vintage:

  Optional EFO edition from March 2024 on, e.g. `"March 2026"`. If
  `NULL`, the edition set with
  [`obr_pin()`](https://charlescoverdale.github.io/obr/reference/obr_pin.md)
  or, without one, the newest.

- target_year:

  Optional fiscal year (e.g. `"2029-30"`). If supplied, the column
  `is_target_year` marks it.

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

## Value

An `obr_tbl` with one row per fiscal year and columns `period`,
`period_type`, `series` (`"Current budget surplus"`), `metric_type`,
`value` (GBP billion, positive for a surplus), `unit` and, if
`target_year` is supplied, `is_target_year`.

## Details

The OBR publishes a surplus up to November 2025 and a deficit from March
2026. The result here is a surplus in every edition.

The target year is 2029-30, until that is the third year of the
forecast; after that it is the third year of each forecast (see
[`obr_fiscal_rules()`](https://charlescoverdale.github.io/obr/reference/obr_fiscal_rules.md)).
The function does not choose the year for you, since earlier editions
were judged against other rules. Pass `target_year` to mark one.

## See also

Other fiscal rules:
[`obr_fiscal_rules()`](https://charlescoverdale.github.io/obr/reference/obr_fiscal_rules.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  margin <- obr_headroom(target_year = "2029-30")
  margin[margin$is_target_year, ]
})
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> # obr_tbl: 1 rows x 7 cols
#> # Source:       OBR Economic and Fiscal Outlook, October 2026
#> # URL:          https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Retrieved:    2026-12-26 10:14:59 UTC
#> # File MD5:     09851806b48f
#> # Package:      obr 0.6.3.9000
#> # Note:         Current budget balance from EFO Table 6.5; positive is a surplus. Target year marked: 2029-30.
#> 
#>    period period_type                 series metric_type    value   unit
#> 4 2029-30 fiscal_year Current budget surplus       level 14.52672 gbp_bn
#>   is_target_year
#> 4           TRUE
options(op)
# }
```
