# Anatomy of a forecast revision

Each new OBR forecast changes the borrowing forecast that came before
it. The OBR’s Forecast Revisions Database splits every change since
November 2010 into three components:

- **Policy**: what the government announced, including its effect on the
  economy.
- **Classifications and one-offs**: changes in how things are counted.
- **Underlying**: everything else, such as a different view of the
  economy, or new data on tax receipts.

## The latest revision

``` r

library(obr)

revisions <- get_forecast_revisions()
latest <- revisions$forecast_date[nrow(revisions)]
latest
#> [1] "October 2026"

main <- revisions[revisions$forecast_date == latest & is.na(revisions$parent), ]
main[main$fiscal_year == "2029-30", c("component", "fiscal_year", "value")]
#> # obr_tbl: 3 rows x 3 cols
#> # Source:       OBR Forecast Revisions Database, October 2026
#> # URL:          https://obr.uk/download/forecast-revisions-database-october-2026/
#> # Retrieved:    2026-12-26 09:37:27 GMT
#> # File MD5:     402ca3f0af75
#> # Package:      obr 0.6.3.9000
#> # Note:         Change in net borrowing from the forecast before, GBP billion. Positive is more borrowing.
#> 
#>       component fiscal_year     value
#> 1626      Total     2029-30 10.377018
#> 1631     Policy     2029-30 -2.636971
#> 1649 Underlying     2029-30 13.013988
```

Positive means more borrowing. The database runs in date order, so the
last row belongs to the newest forecast. `forecast_date` is text, so
[`max()`](https://rdrr.io/r/base/Extremes.html) would give the last one
in the alphabet.

`"Total"` is the sum of the other components. A component is missing
when the OBR gives no figure for it, and here there were no
classification changes.

## The parts of each component

Policy and underlying changes are split again. `parent` says which of
the two a part belongs to: both have one called `"of which: receipts"`.

``` r

parts <- revisions[revisions$forecast_date == latest & revisions$fiscal_year == "2029-30" &
                   !is.na(revisions$parent), ]
parts[, c("parent", "component", "value")]
#> # obr_tbl: 5 rows x 3 cols
#> # Source:       OBR Forecast Revisions Database, October 2026
#> # URL:          https://obr.uk/download/forecast-revisions-database-october-2026/
#> # Retrieved:    2026-12-26 09:37:27 GMT
#> # File MD5:     402ca3f0af75
#> # Package:      obr 0.6.3.9000
#> # Note:         Change in net borrowing from the forecast before, GBP billion. Positive is more borrowing.
#> 
#>          parent                       component      value
#> 1637     Policy              of which: receipts  -4.336265
#> 1643     Policy              of which: spending   1.699295
#> 1654 Underlying              of which: receipts -16.903861
#> 1659 Underlying         of which: debt interest  11.988234
#> 1664 Underlying of which: non-interest spending  17.929615
```

Never add up the whole `value` column. It counts each change three
times: in the parts, in the component and in the total.

## A year followed through every forecast

How did the forecast for borrowing in 2024-25 change?
[`obr_forecast_panel()`](https://charlescoverdale.github.io/obr/reference/obr_forecast_panel.md)
has one row for each forecast and one column for each year.

``` r

panel <- obr_forecast_panel("PSNB")
path <- panel[!is.na(panel[["2024-25"]]), c("forecast_date", "2024-25")]
path
#> # obr_tbl: 13 rows x 2 cols
#> # Source:       OBR Historical Official Forecasts Database, October 2026
#> # URL:          https://obr.uk/download/historical-official-forecasts-database-october-2026/
#> # Retrieved:    2026-12-26 09:40:33 GMT
#> # File MD5:     0b76f81d7985
#> # Package:      obr 0.6.3.9000
#> # Note:         Forecasts of PSNB, one row per forecast and one column per year.
#> 
#>     forecast_date   2024-25
#> 93     March 2020  57.92369
#> 94  November 2020  99.57407
#> 95     March 2021  74.43927
#> 96   October 2021  46.32206
#> 97     March 2022  36.52329
#> 98  November 2022  84.32658
#> 99     March 2023  85.39792
#> 100 November 2023  84.57033
#> 101    March 2024  87.22658
#> 102  October 2024 127.49186
#> # ... with 3 more rows
```

The forecast rose from GBP 57.9bn in March 2020 to GBP 152.7bn in March
2026, an increase of GBP 94.8bn. The revisions say why:

``` r

year <- revisions[revisions$fiscal_year == "2024-25" & revisions$forecast_date != "March 2020", ]
why <- year[is.na(year$parent), ]
round(tapply(why$value, why$component, sum), 1)
#> Classifications and one-offs                       Policy                        Total 
#>                          0.0                         32.7                         94.8 
#>                   Underlying 
#>                         46.7
```

March 2020 is left out because it was the first forecast for that year,
so its policy figure is not a change from an earlier number. Policy
added GBP 32.7bn and underlying changes GBP 46.7bn. The rest of the
total came after the year had ended, when the OBR gives no split.

Within the underlying changes, receipts came in better than first
expected. Higher debt interest and other spending more than offset that:

``` r

under <- year[year$parent %in% "Underlying", ]
round(tapply(under$value, under$component, sum), 1)
#>         of which: debt interest of which: non-interest spending              of which: receipts 
#>                            52.1                            72.1                           -77.4
```

## Forecast errors

[`obr_actual_vs_forecast()`](https://charlescoverdale.github.io/obr/reference/obr_actual_vs_forecast.md)
sets every forecast against the outturn. `horizon` is how many years
ahead the forecast looked.

``` r

errors <- obr_actual_vs_forecast("PSNB_pct")
obr <- errors[errors$forecast_date %in% obr_efo_vintages()$vintage, ]
sapply(split(obr$error, obr$horizon),
       function(e) c(mean = round(mean(e), 1), forecasts = length(e)))
#>              0    1    2    3    4    5
#> mean       0.3 -0.4 -1.8 -2.5 -3.3 -4.3
#> forecasts 33.0 31.0 29.0 27.0 25.0 23.0
```

The error is the forecast less the outturn, here in per cent of GDP, so
a negative mean says the OBR expected less borrowing than there was. The
means at longer horizons include the pandemic year, 2020-21, which no
forecast before it could have foreseen. Errors at long horizons also
overlap, so they are not independent observations.

## Citing the source

``` r

from <- obr_provenance(revisions)
sprintf("OBR Forecast Revisions Database, %s (file MD5 %s)", from$vintage, from$file_md5)
#> [1] "OBR Forecast Revisions Database, October 2026 (file MD5 402ca3f0af755843cf2d5081e8b1abc4)"
```
