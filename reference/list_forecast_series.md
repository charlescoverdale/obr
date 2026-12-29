# List the series that have a history of forecasts

The series that
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md)
and
[`obr_forecast_panel()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md)
can return. The OBR's file has about a hundred more sheets, mostly
single taxes, spending lines and economic variables since 2010.

## Usage

``` r
list_forecast_series()
```

## Value

A data frame with columns `series` (the name to use), `sheet` (the sheet
in the OBR's file) and `description`.

## See also

Other forecasts:
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md)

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
