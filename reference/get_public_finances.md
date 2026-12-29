# Get every aggregate in the Public Finances Databank

Receipts, spending, borrowing and debt in their various measures,
nominal GDP, the output gap and the GDP deflator, by financial year. The
longest series start in 1946-47.

## Usage

``` r
get_public_finances(refresh = FALSE)
```

## Arguments

- refresh:

  If `TRUE`, download the file again even if there is a saved copy.

## Value

An
[obr_tbl](https://charlescoverdale.github.io/obr/reference/obr_tbl.md)
with one row for each series and year, and columns:

- period:

  Financial year, such as `"2024-25"`.

- period_type:

  `"fiscal_year"`.

- series:

  The OBR's name for the series.

- metric_type:

  `"level"`, or `"pct"` for the output gap and `"index"` for the GDP
  deflator.

- value:

  The number.

- unit:

  `"gbp_bn"` (GBP billion), or `"pct"` for the output gap and `"index"`
  for the GDP deflator.

- is_forecast:

  `TRUE` for the years the OBR forecasts. `NA`, with a warning, if the
  sheet no longer says where the forecast starts.

## Details

The databank joins outturn from the Office for National Statistics to
the forecast in the latest *Economic and Fiscal Outlook*. `is_forecast`
marks the forecast years, going by the OBR's note on the sheet. For
history only, use `x[!x$is_forecast, ]`.

Outturn is revised, and the databank catches up only when the OBR next
issues it. The ONS has newer figures every month: `ons_get("DZLS")` in
the ons package gives borrowing.

## See also

Other public finances:
[`get_psnb()`](https://charlescoverdale.github.io/obr/reference/get_psnb.md),
[`get_receipts()`](https://charlescoverdale.github.io/obr/reference/get_receipts.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  finances <- get_public_finances()
  unique(finances$series)
})
#> ℹ Using the Public Finances Databank saved on 2026-12-29.
#>  [1] "Public sector current receipts"                      
#>  [2] "Total managed expenditure"                           
#>  [3] "Public sector current expenditure"                   
#>  [4] "Public sector net investment"                        
#>  [5] "Depreciation"                                        
#>  [6] "Public sector gross investment"                      
#>  [7] "National account taxes"                              
#>  [8] "Cyclically-adjusted current budget deficit"          
#>  [9] "Primary balance"                                     
#> [10] "Cyclically-adjusted primary balance"                 
#> [11] "Cyclically-adjusted net borrowing"                   
#> [12] "Public sector net borrowing"                         
#> [13] "Current budget deficit"                              
#> [14] "Public sector net financial liabilities"             
#> [15] "Central government net cash requirement"             
#> [16] "Public sector net cash requirement"                  
#> [17] "Central government debt interest, net of APF"        
#> [18] "Public sector net debt"                              
#> [19] "Public Sector Net Debt ex BoE"                       
#> [20] "Public sector net worth (inverted)"                  
#> [21] "General government net borrowing"                    
#> [22] "Cyclically-adjusted general government net borrowing"
#> [23] "General Government Gross Debt"                       
#> [24] "Nominal GDP (£ billion)"                             
#> [25] "Nominal GDP, centred end-March (£ billion)"          
#> [26] "Output gap (per cent of GDP)"                        
#> [27] "GDP Deflator (2025-26=100)"                          
options(op)
# }
```
