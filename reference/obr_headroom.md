# Get the headroom against the stability rule

The surplus on the current budget in each year of a forecast, from Table
6.5 of the *Economic and Fiscal Outlook* (EFO). The government's
stability rule asks for a surplus in the target year, so the number for
that year is the "headroom" that people talk about at a Budget. Positive
means the rule is met with room to spare; negative means it is missed.

## Usage

``` r
obr_headroom(vintage = NULL, target_year = NULL, refresh = FALSE)
```

## Arguments

- vintage:

  The EFO edition, from `"March 2024"` on, such as `"March 2026"`.
  `NULL`, the default, is the newest.

- target_year:

  Optional financial year, such as `"2029-30"`, to mark in the result.
  It must be one that the forecast covers.

- refresh:

  If `TRUE`, download the file again even if there is a saved copy.

## Value

An
[obr_tbl](https://charlescoverdale.github.io/obr/reference/obr_tbl.md)
with one row for each financial year, and columns `period`,
`period_type`, `series` (`"Current budget surplus"`), `metric_type`,
`value` (GBP billion), `unit` and, if `target_year` is given,
`is_target_year`.

## Details

**The target year.** Under the Charter for Budget Responsibility of
Autumn 2025 it is 2029-30, until that is the third year of the forecast.
From then on it is the third year of each forecast. October 2026 is the
first forecast in which 2029-30 is the third year, counting from the
year after the forecast is made. Pass the year as `target_year` to have
it marked. The function does not choose one, because the rules change:
check the Charter that was in force at the time.

**Two editions to be careful with.** In March 2024 the main rule was a
different one: debt had to fall as a share of GDP in the fifth year. The
headroom quoted then, GBP 8.9 billion, was against that rule, and is not
in this table. In March 2026 the OBR did not judge the rules, because it
now does so once a year, at the Budget. The surplus is still in its
table.

**The sign.** The OBR's table shows a surplus up to November 2025 and a
deficit from March 2026. The result here is a surplus in every edition.

## See also

Other EFO:
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md),
[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  margin <- obr_headroom(target_year = "2029-30")
  margin[margin$is_target_year, ]
})
#> ℹ Downloading the EFO fiscal tables from the OBR.
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■                 
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#> # obr_tbl: 1 rows x 7 cols
#> # Source:     OBR Economic and Fiscal Outlook, October 2026
#> # Address:    https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Downloaded: 2026-12-30
#> # Note:       Current budget balance from Table 6.5; positive is a surplus.
#> 
#>    period period_type                 series metric_type    value   unit
#> 4 2029-30 fiscal_year Current budget surplus       level 14.52672 gbp_bn
#>   is_target_year
#> 4           TRUE
options(op)
# }
```
