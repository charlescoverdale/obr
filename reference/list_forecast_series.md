# List available forecast series

Returns a data frame of the series names
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md)
accepts, the sheet of the OBR's Historical Official Forecasts Database
each comes from, and what it is. The database has about a hundred more
sheets, mostly individual taxes, spending lines and economic variables
since 2010.

## Usage

``` r
list_forecast_series()
```

## Value

A data frame with columns `series`, `sheet`, and `description`.

## See also

Other forecasts:
[`get_forecast_revisions()`](https://charlescoverdale.github.io/obr/reference/get_forecast_revisions.md),
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md),
[`obr_actual_vs_forecast()`](https://charlescoverdale.github.io/obr/reference/obr_actual_vs_forecast.md),
[`obr_compare_vintages()`](https://charlescoverdale.github.io/obr/reference/obr_compare_vintages.md),
[`obr_forecast_panel()`](https://charlescoverdale.github.io/obr/reference/obr_forecast_panel.md)

## Examples

``` r
list_forecast_series()
#>             series sheet                                  description
#> 1             PSNB £PSNB    Public sector net borrowing (GBP billion)
#> 2         PSNB_pct  PSNB       Public sector net borrowing (% of GDP)
#> 3             PSND  PSND            Public sector net debt (% of GDP)
#> 4         receipts £PSCR Public sector current receipts (GBP billion)
#> 5     receipts_pct  PSCR    Public sector current receipts (% of GDP)
#> 6      expenditure  £TME      Total managed expenditure (GBP billion)
#> 7  expenditure_pct   TME         Total managed expenditure (% of GDP)
#> 8              GDP  NGDP                    Nominal GDP (GBP billion)
#> 9         real_GDP UKGDP          Real GDP growth (%), calendar years
#> 10             CPI   CPI            CPI inflation (%), calendar years
```
