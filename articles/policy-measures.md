# Tracking fiscal policy measures since 1970

The OBR’s Policy Measures Database lists the tax measures announced at
each Budget or similar event since 1970, and the spending measures since
June 2010, with the effect of each on the public finances in every year.

``` r

library(obr)

measures <- get_policy_measures()
names(measures)
#> [1] "type"        "event"       "measure"     "head"        "fiscal_year" "value_mn"
obr_provenance(measures)$vintage
#> [1] "October 2026"
```

## The sign

Positive numbers reduce borrowing and negative numbers add to it, for
tax and spending alike. A tax rise is positive. More spending is
negative. So the net effect of a Budget is the plain sum.

## One event

Events have the names the OBR gives them. These are the latest:

``` r

tail(unique(policy_measures_summary(measures)$event), 6)
#> [1] "Spring Budget 2024"    "Autumn Budget 2024"    "Spring Statement 2025" "Autumn Budget 2025"   
#> [5] "Spring Forecast 2026"  "Budget 2026"
```

[`policy_measures_summary()`](https://charlescoverdale.github.io/obr/reference/policy_measures_summary.md)
adds up the measures by event and year.

``` r

totals <- policy_measures_summary(measures)
totals[totals$event == "Autumn Budget 2024" & totals$fiscal_year == "2029-30", ]
#> # obr_tbl: 2 rows x 4 cols
#> # Source:       OBR Policy Measures Database, October 2026
#> # URL:          https://obr.uk/download/policy-measures-database/
#> # Retrieved:    2026-12-26 10:06:09 GMT
#> # File MD5:     5b49628a95d7
#> # Package:      obr 0.6.3.9000
#> # Note:         Summed by event and year, GBP million. Positive reduces borrowing.
#> 
#>          type              event fiscal_year  value_mn
#> 2951 spending Autumn Budget 2024     2029-30 -71596.33
#> 2952      tax Autumn Budget 2024     2029-30  41538.20
```

The tax measures in the Autumn 2024 Budget were due to raise GBP 41.5bn
in 2029-30, and its spending measures to cost GBP 71.6bn.

## The largest measures

One measure can have several rows, because the database splits its
effect by the tax or budget it falls on. Add them up before ranking
measures.

``` r

budget <- measures[measures$event == "Autumn Budget 2024" & measures$type == "tax" &
                   measures$fiscal_year == "2029-30", ]
by_measure <- aggregate(value_mn ~ measure, budget, sum)
by_measure <- by_measure[order(-by_measure$value_mn), ]
data.frame(measure  = substr(by_measure$measure, 1, 60),
           value_mn = round(by_measure$value_mn))[1:5, ]
#>                                                        measure value_mn
#> 1 Employer National Insurance contributions: Increase rate by     25726
#> 2 Increased collection of tax due supported by investment in 5     2652
#> 3 Capital Gains Tax: Increase the main rates of CGT to 18% and     2398
#> 4 VAT: Applying the standard rate (20%) to education and board     2210
#> 5 Increased collection of overdue tax debt by additional inves     1917
```

## One theme

`search` looks for a pattern in the description of a measure and in the
tax or budget it affects, ignoring case.

``` r

alcohol <- get_policy_measures(type = "tax", search = "alcohol")
recent <- alcohol[alcohol$fiscal_year == "2026-27" & grepl("202[0-9]", alcohol$event), ]
policy_measures_summary(recent)[, c("event", "value_mn")]
#> # obr_tbl: 13 rows x 2 cols
#> # Source:       OBR Policy Measures Database, October 2026
#> # URL:          https://obr.uk/download/policy-measures-database/
#> # Retrieved:    2026-12-26 10:06:09 GMT
#> # File MD5:     5b49628a95d7
#> # Package:      obr 0.6.3.9000
#> # Note:         Summed by event and year, GBP million. Positive reduces borrowing.
#> 
#>                    event   value_mn
#> 1            Budget 2020 -346.92223
#> 2   Spending Review 2020  -89.47084
#> 3     Spring Budget 2021 -277.46270
#> 4     Autumn Budget 2021 -772.66859
#> 5  Spring Statement 2022   15.72000
#> 6  Autumn Statement 2022   -5.00000
#> 7     Spring Budget 2023  -81.55710
#> 8  Autumn Statement 2023    0.00000
#> 9     Spring Budget 2024 -364.77328
#> 10    Autumn Budget 2024  -81.51838
#> # ... with 3 more rows
```

`since` drops the early years of each costing. It does not drop early
measures: a 1974 measure still has a value for 2026-27. To choose by
date, filter on `event`, as here.

## Several Budgets in one year

To see which Budgets moved the public finances in a given year, fix the
year and compare events.

``` r

events <- c("Autumn Budget 2024", "Spring Statement 2025", "Autumn Budget 2025",
            "Spring Forecast 2026", "Budget 2026")
later <- totals[totals$fiscal_year == "2029-30" & totals$event %in% events, ]
later$gbp_bn <- round(later$value_mn / 1000, 1)
later[, c("event", "type", "gbp_bn")]
#> # obr_tbl: 10 rows x 3 cols
#> # Source:       OBR Policy Measures Database, October 2026
#> # URL:          https://obr.uk/download/policy-measures-database/
#> # Retrieved:    2026-12-26 10:06:09 GMT
#> # File MD5:     5b49628a95d7
#> # Package:      obr 0.6.3.9000
#> # Note:         Summed by event and year, GBP million. Positive reduces borrowing.
#> 
#>                      event     type gbp_bn
#> 2951    Autumn Budget 2024 spending  -71.6
#> 2952    Autumn Budget 2024      tax   41.5
#> 2967 Spring Statement 2025 spending    4.0
#> 2968 Spring Statement 2025      tax    2.2
#> 2981    Autumn Budget 2025 spending   -9.2
#> 2982    Autumn Budget 2025      tax   26.1
#> 2995  Spring Forecast 2026 spending   -4.9
#> 2996  Spring Forecast 2026      tax   -0.5
#> 3007           Budget 2026 spending   -1.7
#> 3008           Budget 2026      tax    5.8
```

## Limits of the data

- The Treasury costed each measure for the two to five years after it
  was announced. The OBR carries the numbers forward in line with the
  size of the economy, so the later years of an old measure are
  extrapolations, and the OBR calls them uncertain.
- Costings are the estimates made at the time, not what the measure
  turned out to raise.
- The database has direct effects only.
  [`get_forecast_revisions()`](https://charlescoverdale.github.io/obr/reference/get_forecast_revisions.md)
  also counts the indirect effects of policy, so its policy figures
  differ.
