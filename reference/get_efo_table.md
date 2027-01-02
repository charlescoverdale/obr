# Get a table from the OBR's detailed forecast

Reads one of the detailed forecast tables that come with the *Economic
and Fiscal Outlook* (EFO), the OBR's forecast at each Budget and spring
forecast.
[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md)
lists the tables.

## Usage

``` r
get_efo_table(table_id, vintage = NULL, refresh = FALSE, period_type = NULL)
```

## Arguments

- table_id:

  The table, as text: `"6.5"` or `"1.7"`. See
  [`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md).

- vintage:

  The EFO edition, such as `"October 2024"`. `NULL`, the default, is the
  newest. An edition that cannot be downloaded is an error, never
  replaced by another.

- refresh:

  If `TRUE`, download the file again even if there is a saved copy.

- period_type:

  The rows to return: `"quarter"`, `"calendar_year"`, `"fiscal_year"` or
  `"all"`. `NULL`, the default, is the quarters if the table has any and
  every row if not.

## Value

An
[obr_tbl](https://charlescoverdale.github.io/obr/reference/obr_tbl.md)
with one row for each series and period, and columns:

- period:

  Such as `"2026Q4"`, `"2026"` or `"2026-27"`.

- period_type:

  `"quarter"`, `"calendar_year"` or `"fiscal_year"`. Two tables have
  their own: `"academic_year"` for student entrants (6.8) up to March
  2025, and `"october_september_year"` for Table 6.6 in March 2026.

- series:

  The OBR's name for the row or column.

- metric_type:

  `"level"`, `"index"`, `"yoy_pct"` (growth on a year earlier),
  `"qoq_pct"` (growth on the quarter before, in Table 1.15 up to March
  2024), `"pct"` or `"pct_pts"` (percentage points).

- value:

  The number.

- unit:

  Such as `"gbp_bn"` (GBP billion), `"pct"`, `"index"` or `"count_k"`
  (thousands).

- heading:

  The headings above the series, or `""`.

- sub_sector:

  In Table 6.4 only.

A table that the edition does not have, or has only as a reference to
the EFO report, is an error.

## Details

**Editions.** The newest EFO is the default, so the same code gives
different numbers after the next one. Name the edition with `vintage` to
make an analysis repeatable. The fiscal tables can be read from March
2024 and the economy tables from March 2020. `table_id` means the same
table in every edition, even where the OBR numbered it differently, but
series keep the names they had, which sometimes change. All the editions
are at <https://obr.uk/efo/>.

The exception is Table 6.6, on the Bank of England's Asset Purchase
Facility, where the OBR changed the contents. Up to November 2025 it is
the lifetime cost, in March 2026 the run-off of the gilts held, and in
October 2026 the payments from HM Treasury to the Bank. Those payments
are negative numbers in the first and positive in the last.

**One name, several series.** Many tables use a name more than once.
Table 1.7 has "CPI" as a growth rate and as an index, and Table 6.1 has
"Consumption" for central government, local government and the Bank of
England. `heading` holds the headings a row sits under, outermost first
and joined by `" > "`. Use it, or `unit`, together with `series`.

**Quarters and years.** Most economy tables have rows for quarters,
calendar years and financial years. You get the quarters where there are
any, and every row otherwise; `period_type` gives the others. The annual
figures are the OBR's own.

**Units.** These come from the sheet: the label if it states a unit,
otherwise the nearest heading, the line above the numbers or the title.
For the few series whose unit the OBR leaves to the reader, such as oil
prices, the package supplies it.

**Corrections.** Where the OBR has plainly mistyped a year ("2028-29",
"2023-30", "2030-31"), it is put right with a message. The electricity
price is in pounds per megawatt-hour in every edition, although those
before October 2026 head it "Pence per MWh".

**Growth on what.** The quarterly growth rates in Table 1.15 are on the
quarter before up to March 2024 and on a year earlier since October
2024. The OBR heads both "Growth rates". `metric_type` tells them apart.

**Index base years.** Some of the OBR's headings name the wrong year,
and they are passed on as they are. In Table 1.7 the two deflators
headed "2016=100" from November 2020 to November 2023 are 100 in 2018 or
2019, and private rentals headed "2016 = 100" since November 2025 are
100 in 2015. In Table 1.6 the "2008Q1=100" series have 2008 = 100 in the
calendar years and 2008-09 = 100 in the financial years. Look for the
year where the index is 100. Growth worked out within one `period_type`
is not affected.

**A growth rate that is not one.** Table 1.15 lists "Equilibrium
unemployment rate" under its growth rates. The numbers are the growth of
the share of the labour force that is in work, one minus that rate, so
that the parts add up to the growth of potential output. They are
therefore negative when unemployment goes up. The OBR does not say so in
the table.

## See also

Other EFO:
[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md),
[`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md)

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  # How borrowing adds up, in one edition
  get_efo_table("6.5", vintage = "October 2024")

  # CPI inflation by financial year
  prices <- get_efo_table("1.7", period_type = "fiscal_year")
  prices[prices$series == "CPI" & prices$metric_type == "yoy_pct", ]
})
#> ℹ Downloading the October 2024 EFO fiscal tables from the OBR.
#> ℹ Downloading the EFO economy tables from the OBR.
#> # obr_tbl: 24 rows x 7 cols
#> # Source:     OBR Economic and Fiscal Outlook, October 2026
#> # Address:    https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-economy/
#> # Downloaded: 2027-01-02
#> # Note:       Table 1.7 Inflation
#> 
#>     period period_type series metric_type     value unit             heading
#> 46 2008-09 fiscal_year    CPI     yoy_pct 3.7692248  pct Year-on-year growth
#> 47 2009-10 fiscal_year    CPI     yoy_pct 2.2387477  pct Year-on-year growth
#> 48 2010-11 fiscal_year    CPI     yoy_pct 3.5112380  pct Year-on-year growth
#> 49 2011-12 fiscal_year    CPI     yoy_pct 4.3005446  pct Year-on-year growth
#> 50 2012-13 fiscal_year    CPI     yoy_pct 2.6538215  pct Year-on-year growth
#> 51 2013-14 fiscal_year    CPI     yoy_pct 2.3043253  pct Year-on-year growth
#> 52 2014-15 fiscal_year    CPI     yoy_pct 1.0507486  pct Year-on-year growth
#> 53 2015-16 fiscal_year    CPI     yoy_pct 0.1013485  pct Year-on-year growth
#> 54 2016-17 fiscal_year    CPI     yoy_pct 1.1074606  pct Year-on-year growth
#> 55 2017-18 fiscal_year    CPI     yoy_pct 2.8249160  pct Year-on-year growth
#> # ... with 14 more rows
options(op)
# }
```
