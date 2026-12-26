# obr

[![CRAN
status](https://www.r-pkg.org/badges/version/obr)](https://CRAN.R-project.org/package=obr)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/obr)](https://cran.r-project.org/package=obr)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/obr)](https://CRAN.R-project.org/package=obr)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

An R package for data published by the [Office for Budget
Responsibility](https://obr.uk/) (OBR), the UK’s independent fiscal
watchdog. The OBR was set up in 2010 to make the official forecasts for
the economy and the public finances, which until then came from HM
Treasury.

The OBR’s data are free, but they come as Excel workbooks laid out for
reading: headings over several rows, footnote numbers stuck to names,
forecasts and outturn side by side, and the same row name used for
different things. `obr` downloads them, returns tidy data frames, and
records where each number came from.

## Installation

``` r

install.packages("obr")

# Development version
# install.packages("devtools")
devtools::install_github("charlescoverdale/obr")
```

## What it covers

| OBR publication | What is in it | Functions |
|----|----|----|
| [Public finances databank](https://obr.uk/data/) | Outturn since 1946-47 and the latest forecast for borrowing, debt, receipts and spending. Updated monthly. | [`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md), [`get_psnb()`](https://charlescoverdale.github.io/obr/reference/get_psnb.md), [`get_psnd()`](https://charlescoverdale.github.io/obr/reference/get_psnd.md), [`get_expenditure()`](https://charlescoverdale.github.io/obr/reference/get_expenditure.md), [`get_receipts()`](https://charlescoverdale.github.io/obr/reference/get_receipts.md) |
| [Historical official forecasts database](https://obr.uk/data/) | Every EFO forecast, and many Treasury forecasts back to 1970, for ten main series | [`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md), [`obr_forecast_panel()`](https://charlescoverdale.github.io/obr/reference/obr_forecast_panel.md), [`obr_actual_vs_forecast()`](https://charlescoverdale.github.io/obr/reference/obr_actual_vs_forecast.md), [`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md) |
| [Economic and fiscal outlook](https://obr.uk/efo/economic-and-fiscal-outlook-october-2026/) (EFO) | The five-year forecast: 17 detailed tables on the public finances and 22 on the economy | [`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md), [`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md), [`get_efo_fiscal()`](https://charlescoverdale.github.io/obr/reference/get_efo_fiscal.md), [`get_efo_economy()`](https://charlescoverdale.github.io/obr/reference/get_efo_economy.md), [`obr_compare_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_compare_vintages.md), [`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md) |
| [Monthly profiles](https://obr.uk/monthly-public-finances-briefing/) | The forecast for the current year split into months | [`get_monthly_profiles()`](https://charlescoverdale.github.io/obr/reference/get_monthly_profiles.md) |
| [Forecast revisions database](https://obr.uk/data/) | Changes in the borrowing forecast since 2010, split into policy, classification and underlying changes | [`get_forecast_revisions()`](https://charlescoverdale.github.io/obr/reference/get_forecast_revisions.md) |
| [Policy measures database](https://obr.uk/data/) | The effect of each tax measure since 1970 and each spending measure since June 2010 | [`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md), [`policy_measures_summary()`](https://charlescoverdale.github.io/obr/reference/policy_measures_summary.md) |
| [Welfare trends report](https://obr.uk/wtr/welfare-trends-report-october-2024/), October 2024 | Spending on incapacity benefits and the number of claimants | [`get_welfare_spending()`](https://charlescoverdale.github.io/obr/reference/get_welfare_spending.md), [`get_incapacity_spending()`](https://charlescoverdale.github.io/obr/reference/get_incapacity_spending.md), [`get_incapacity_caseloads()`](https://charlescoverdale.github.io/obr/reference/get_incapacity_caseloads.md) |

[`obr_fiscal_rules()`](https://charlescoverdale.github.io/obr/reference/obr_fiscal_rules.md)
describes the government’s fiscal rules, with their source.

## A first look

``` r

library(obr)
get_efo_fiscal()
#> # obr_tbl: 48 rows x 7 cols
#> # Source:       OBR Economic and Fiscal Outlook, October 2026
#> # URL:          https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Retrieved:    2026-12-26 09:37:27 GMT
#> # File MD5:     09851806b48f
#> # Package:      obr 0.6.3.9000
#> # Note:         OBR table 6.5 Components of net borrowing
#> 
#>     period period_type              series metric_type    value   unit        heading
#> 1  2026-27 fiscal_year    Current receipts       level 1315.971 gbp_bn Current budget
#> 2  2027-28 fiscal_year    Current receipts       level 1392.025 gbp_bn Current budget
#> 3  2028-29 fiscal_year    Current receipts       level 1448.986 gbp_bn Current budget
#> 4  2029-30 fiscal_year    Current receipts       level 1513.185 gbp_bn Current budget
#> 5  2030-31 fiscal_year    Current receipts       level 1571.493 gbp_bn Current budget
#> 6  2031-32 fiscal_year    Current receipts       level 1629.320 gbp_bn Current budget
#> 7  2026-27 fiscal_year Current expenditure       level 1278.433 gbp_bn Current budget
#> 8  2027-28 fiscal_year Current expenditure       level 1326.805 gbp_bn Current budget
#> 9  2028-29 fiscal_year Current expenditure       level 1370.322 gbp_bn Current budget
#> 10 2029-30 fiscal_year Current expenditure       level 1408.826 gbp_bn Current budget
#> # ... with 38 more rows
```

The lines at the top say which file the numbers came from.
[`obr_provenance()`](https://charlescoverdale.github.io/obr/reference/obr_provenance.md)
returns them as a list, for a footnote or a log.

## Examples

### 1. How much did the government borrow in the pandemic?

``` r

psnb <- get_psnb()
psnb[psnb$period >= "2018-19" & psnb$period <= "2022-23", c("period", "value", "unit")]
#> # obr_tbl: 5 rows x 3 cols
#> # Source:       OBR Public Finances Databank, November 2026
#> # URL:          https://obr.uk/download/public-finances-databank-november-2026/
#> # Retrieved:    2026-12-26 09:42:10 GMT
#> # File MD5:     810ca33dbad2
#> # Package:      obr 0.6.3.9000
#> 
#>     period   value   unit
#> 73 2018-19  44.073 gbp_bn
#> 74 2019-20  58.763 gbp_bn
#> 75 2020-21 310.834 gbp_bn
#> 76 2021-22 115.978 gbp_bn
#> 77 2022-23 123.816 gbp_bn
```

Borrowing reached GBP 311bn in 2020-21, more than five times the GBP
59bn of the year before.

### 2. How has the forecast for one year changed?

``` r

forecasts <- get_forecasts("PSNB")
one_year <- forecasts[forecasts$period == "2024-25", c("forecast_date", "value")]
print(one_year, n = 20)
#> # obr_tbl: 13 rows x 2 cols
#> # Source:       OBR Historical Official Forecasts Database, October 2026
#> # URL:          https://obr.uk/download/historical-official-forecasts-database-october-2026/
#> # Retrieved:    2026-12-26 09:40:33 GMT
#> # File MD5:     0b76f81d7985
#> # Package:      obr 0.6.3.9000
#> 
#>     forecast_date     value
#> 469    March 2020  57.92369
#> 475 November 2020  99.57407
#> 482    March 2021  74.43927
#> 488  October 2021  46.32206
#> 495    March 2022  36.52329
#> 501 November 2022  84.32658
#> 508    March 2023  85.39792
#> 514 November 2023  84.57033
#> 521    March 2024  87.22658
#> 527  October 2024 127.49186
#> 534    March 2025 137.32912
#> 540 November 2025 149.45600
#> 547    March 2026 152.74200
```

The first forecast for 2024-25, in March 2020, was GBP 58bn. It fell as
low as GBP 37bn in March 2022, and by March 2026 the estimate was GBP
153bn.
[`vignette("forecast-revisions")`](https://charlescoverdale.github.io/obr/articles/forecast-revisions.md)
shows how to find out why.

### 3. When did the UK last run a surplus?

`is_forecast` separates the OBR’s forecast from the years that have
happened.

``` r

surplus <- psnb[psnb$value < 0 & !psnb$is_forecast, c("period", "value")]
nrow(surplus)
#> [1] 10
tail(surplus, 3)
#> # obr_tbl: 3 rows x 2 cols
#> # Source:       OBR Public Finances Databank, November 2026
#> # URL:          https://obr.uk/download/public-finances-databank-november-2026/
#> # Retrieved:    2026-12-26 09:42:10 GMT
#> # File MD5:     810ca33dbad2
#> # Package:      obr 0.6.3.9000
#> 
#>     period   value
#> 43 1988-89  -5.530
#> 54 1999-00 -11.406
#> 55 2000-01 -16.305
any(psnb$value[psnb$is_forecast] < 0)
#> [1] FALSE
```

The UK has run a surplus in only 10 years since 1946-47, the last in
2000-01. The OBR does not forecast another by 2031-32.

### 4. Where does the money come from?

``` r

receipts <- get_receipts()
latest <- receipts[receipts$period == "2025-26", ]
latest <- latest[order(-latest$value), ]
head(latest[, c("series", "value", "unit")], 7)
#> # obr_tbl: 7 rows x 3 cols
#> # Source:       OBR Public Finances Databank, November 2026
#> # URL:          https://obr.uk/download/public-finances-databank-november-2026/
#> # Retrieved:    2026-12-26 09:42:10 GMT
#> # File MD5:     810ca33dbad2
#> # Package:      obr 0.6.3.9000
#> 
#>                                                         series    value   unit
#> 1017                            Public sector current receipts 1231.271 gbp_bn
#> 1050                                   National accounts taxes 1104.645 gbp_bn
#> 489                         Pay as your earn (PAYE) income tax  280.513 gbp_bn
#> 852                    National insurance contributions (NICs)  204.429 gbp_bn
#> 27                                    VAT (net of VAT refunds)  180.326 gbp_bn
#> 621  Onshore corporation tax (includes Bank Surcharge and EGL)   98.087 gbp_bn
#> 951                Public sector gross operating surplus (GOS)   82.910 gbp_bn
```

The names are the OBR’s, and they include totals as well as single
taxes, so do not add up the whole column.

### 5. How much headroom is there against the fiscal rules?

The stability rule asks for a surplus on the current budget in 2029-30.

``` r

headroom <- obr_headroom(target_year = "2029-30")
headroom[headroom$is_target_year, c("period", "series", "value", "unit")]
#> # obr_tbl: 1 rows x 4 cols
#> # Source:       OBR Economic and Fiscal Outlook, October 2026
#> # URL:          https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/
#> # Retrieved:    2026-12-26 09:37:27 GMT
#> # File MD5:     09851806b48f
#> # Package:      obr 0.6.3.9000
#> # Note:         Current budget balance from EFO Table 6.5; positive is a surplus. Target year marked: 2029-30.
#> 
#>    period                 series    value   unit
#> 4 2029-30 Current budget surplus 14.52672 gbp_bn
```

### 6. What changed between two forecasts?

``` r

change <- obr_compare_vintages("March 2026", "October 2026")
as.data.frame(change[change$series == "Net borrowing",
                     c("period", "value_a", "value_b", "revision")])
#>     period   value_a   value_b  revision
#> 36 2026-27 115.46142 133.19601 17.734581
#> 37 2027-28  96.46737 111.98047 15.513103
#> 38 2028-29  86.01563  99.53613 13.520493
#> 39 2029-30  63.40344  73.78046 10.377018
#> 40 2030-31  59.01991  66.90011  7.880196
```

### 7. Which taxes did a Budget change?

``` r

measures <- get_policy_measures(type = "tax", since = "2029-30")
budget <- measures[measures$event == "Autumn Budget 2024" & measures$fiscal_year == "2029-30", ]
by_head <- aggregate(value_mn ~ head, budget, sum)
head(by_head[order(-by_head$value_mn), ], 5)
#>                   head  value_mn
#> 13                NICs 25748.798
#> 10          Income tax  5082.066
#> 20                 VAT  4299.560
#> 11     Inheritance tax  2514.042
#> 8  Energy profits levy  1041.202
```

GBP million. Positive numbers reduce borrowing, for tax and for spending
measures.

### 8. How many people claim incapacity benefits?

``` r

claims <- get_incapacity_caseloads()
as.data.frame(claims[claims$series == "Claimants" & claims$period >= "2018-19",
                     c("period", "value", "unit")])
#>     period    value    unit
#> 11 2018-19 2129.911 count_k
#> 12 2019-20 2257.000 count_k
#> 13 2020-21 2396.000 count_k
#> 14 2021-22 2544.000 count_k
#> 15 2022-23 2744.000 count_k
#> 16 2023-24 2930.000 count_k
```

## Fixing the edition

The newest EFO is the default, so the same code gives different numbers
after each Budget. To make an analysis repeatable, name the edition:

``` r

get_efo_fiscal(vintage = "October 2024")   # one call

obr_pin("October 2024")                    # every EFO call in this session
get_efo_economy("inflation")
obr_unpin()

obr_as_of("2024-12-15")                    # which edition was current that day?
```

If an edition cannot be downloaded you get an error, never a different
edition. See
[`vignette("vintages")`](https://charlescoverdale.github.io/obr/articles/vintages.md).

## Columns

Most functions return the same columns, so tables can be stacked with
[`rbind()`](https://rdrr.io/r/base/cbind.html):

| Column | What it holds |
|----|----|
| `period` | `"2026-27"`, `"2026Q4"`, `"2026"` or `"2026-10"` |
| `period_type` | `"fiscal_year"`, `"quarter"`, `"calendar_year"`, `"month"` and a few rarer ones |
| `series` | The OBR’s name for the series |
| `metric_type` | `"level"`, `"index"`, `"yoy_pct"`, `"pct"` or `"pct_pts"` |
| `value` | The number |
| `unit` | `"gbp_bn"`, `"pct"`, `"index"`, `"count_k"` and others |

Some add a column: `heading` in the EFO tables, `is_forecast` in the
databank, `forecast_date` in the historical forecasts. The EFO tables
often use one name for several series (“CPI” is a rate and an index), so
filter on `unit`, `metric_type` or `heading` as well as `series`. The
revisions and policy measures have their own columns, given in their
help pages.

## Guides

- [`vignette("efo-forecasts")`](https://charlescoverdale.github.io/obr/articles/efo-forecasts.md):
  reading the EFO tables
- [`vignette("vintages")`](https://charlescoverdale.github.io/obr/articles/vintages.md):
  fixing the edition, and what is recorded with the data
- [`vignette("forecast-revisions")`](https://charlescoverdale.github.io/obr/articles/forecast-revisions.md):
  why the borrowing forecast changed
- [`vignette("policy-measures")`](https://charlescoverdale.github.io/obr/articles/policy-measures.md):
  tax and spending measures since 1970

## Limitations

- The detailed fiscal tables can be read from March 2024, the economy
  tables from March 2020 and the monthly profiles from November 2020.
  Older editions are laid out differently.
  [`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md)
  covers the main series before that.
- The EFO’s separate workbooks on receipts, expenditure, policy and debt
  interest are not covered, nor are the long-run projections in the
  *Fiscal risks and sustainability* report.
  [`get_pension_projections()`](https://charlescoverdale.github.io/obr/reference/get_pension_projections.md)
  stopped working when the OBR changed those files in July 2026, and
  only gives an error.
- The welfare functions read the October 2024 *Welfare trends report*.
  Later reports have been on other subjects.
- The numbers are the OBR’s, mistakes included. Where a table is plainly
  wrong the package says so: it corrects mistyped years with a message,
  and warns about numbers that cannot be right.
- The first call needs the internet. Files are then kept for seven days
  (`options(obr.cache_ttl = )`, in hours). `refresh = TRUE` downloads
  again and
  [`clear_cache()`](https://charlescoverdale.github.io/obr/reference/clear_cache.md)
  deletes the files.

This is not an official OBR product.

## Related packages

| Package | Description |
|----|----|
| [`ons`](https://github.com/charlescoverdale/ons) | UK Office for National Statistics data |
| [`hmrc`](https://github.com/charlescoverdale/hmrc) | HM Revenue & Customs tax data |
| [`boe`](https://github.com/charlescoverdale/boe) | Bank of England data |
| [`fred`](https://github.com/charlescoverdale/fred) | US Federal Reserve (FRED) data |
| [`debtkit`](https://github.com/charlescoverdale/debtkit) | Debt sustainability analysis |
| [`yieldcurves`](https://github.com/charlescoverdale/yieldcurves) | Yield curve fitting (Nelson-Siegel, Svensson) |
| [`inflateR`](https://github.com/charlescoverdale/inflateR) | Inflation adjustment for UK price series |
| [`inflationkit`](https://github.com/charlescoverdale/inflationkit) | Inflation analysis |
| [`greenbook`](https://github.com/charlescoverdale/greenbook) | HM Treasury Green Book CBA primitives |
| [`magentabook`](https://github.com/charlescoverdale/magentabook) | HM Treasury Magenta Book evaluation primitives |

## Issues

Please report bugs or requests at
<https://github.com/charlescoverdale/obr/issues>.
