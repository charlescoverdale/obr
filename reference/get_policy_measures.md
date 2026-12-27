# Get OBR policy measures by fiscal event

Downloads (and caches) the OBR's Policy Measures Database: the cost or
saving of every tax measure since Budget 1970 and every spending measure
since the June 2010 Budget, in GBP million for each year.

## Usage

``` r
get_policy_measures(
  type = c("tax", "spending"),
  search = NULL,
  since = NULL,
  refresh = FALSE
)
```

## Arguments

- type:

  Character vector. Which measures to return: `"tax"`, `"spending"`, or
  both (the default).

- search:

  Optional character. A regular expression to look for in `measure` and
  `head`, ignoring case. For example, `search = "alcohol"` keeps any
  measure whose description or head mentions alcohol.

- since:

  Optional fiscal year, e.g. `"2020-21"`. Drops the costs in earlier
  years. It does not drop earlier measures: use `event` for that.

- refresh:

  Logical. If `TRUE`, re-download even if a cached copy exists. Defaults
  to `FALSE`.

## Value

An `obr_tbl` with columns:

- type:

  `"tax"` or `"spending"` (character).

- event:

  The fiscal event, as the OBR names it, e.g. `"Autumn Budget 2024"`. A
  second Budget in a year is `"Budget 2015 #2"` (character).

- measure:

  Description of the measure (character).

- head:

  The tax or kind of spending affected (character).

- fiscal_year:

  Fiscal year, e.g. `"2024-25"` (character).

- value_mn:

  Effect on the public finances in GBP million (numeric). For tax and
  spending alike, positive is a gain to the Exchequer and reduces
  borrowing: a tax rise or a spending cut. Negative is a tax cut or
  higher spending.

## Details

A measure that affects several taxes or kinds of spending has a row for
each, and a few have more than one row for the same head, so sum over a
measure's rows to get its total. Only direct effects are counted;
[`get_forecast_revisions()`](https://charlescoverdale.github.io/obr/reference/get_forecast_revisions.md)
includes the indirect effects too.

The Treasury costed a measure for the two to five years after it was
announced. The OBR carries each costing on to the end of its latest
forecast in line with nominal GDP. For an old measure, most values are
therefore extrapolations, and the OBR warns that they are uncertain.

## See also

Other policy measures:
[`policy_measures_summary()`](https://charlescoverdale.github.io/obr/reference/policy_measures_summary.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  measures <- get_policy_measures(since = "2024-25")
  head(measures[measures$event == "Autumn Budget 2024" &
                  measures$fiscal_year == "2025-26", ])

  # Alcohol duty measures and their effect since 2010-11
  get_policy_measures(type = "tax", search = "alcohol", since = "2010-11")
})
#> ℹ Downloading the Policy Measures Database from the OBR...
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■                 
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> ✔ Saved to cache.
#> ℹ Loading from cache. Use `refresh = TRUE` to re-download.
#> # obr_tbl: 1228 rows x 6 cols
#> # Source:       OBR Policy Measures Database, October 2026
#> # URL:          https://obr.uk/download/policy-measures-database/
#> # Retrieved:    2026-12-27 07:29:30 UTC
#> # File MD5:     5b49628a95d7
#> # Package:      obr 0.6.3.9000
#> # Note:         GBP million. Positive reduces borrowing, for tax and spending alike.
#> 
#>    type       event                           measure         head fiscal_year
#> 1   tax Budget 1974 Alterations in rates of beer duty Alcohol duty     2010-11
#> 2   tax Budget 1975          Increase in tobacco duty Alcohol duty     2010-11
#> 3   tax Budget 1975           Increase in spirit duty Alcohol duty     2010-11
#> 4   tax Budget 1975             Increase in beer duty Alcohol duty     2010-11
#> 5   tax Budget 1975             Increase in wine duty Alcohol duty     2010-11
#> 6   tax Budget 1976    Increase in rates of beer duty Alcohol duty     2010-11
#> 7   tax Budget 1980    Increase in rates of beer duty Alcohol duty     2010-11
#> 8   tax Budget 1981          Increase of spirits duty Alcohol duty     2010-11
#> 9   tax Budget 1981             Increase of beer duty Alcohol duty     2010-11
#> 10  tax Budget 1981             Increase in wine duty Alcohol duty     2010-11
#>     value_mn
#> 1  1318.8490
#> 2  3099.6078
#> 3   676.2781
#> 4  2085.1907
#> 5   901.7041
#> 6   916.7808
#> 7  1122.3349
#> 8   299.2076
#> 9  1919.9157
#> 10  334.1152
#> # ... with 1218 more rows
options(op)
# }
```
