# List the EFO detailed forecast tables this package can read

Returns a data frame of the detailed forecast tables in the OBR's
*Economic and Fiscal Outlook* that
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
can read: 17 from the fiscal (Aggregates) workbook and 22 from the
Economy workbook. The receipts, expenditure, policy and debt interest
workbooks are not covered.

## Usage

``` r
obr_efo_catalogue()
```

## Value

A data frame with columns:

- table_id:

  The table's identifier, e.g. `"6.5"` or `"1.7"`.

- file:

  The workbook it is in: `"aggregates"` or `"economy"`.

- section:

  Theme, e.g. `"GDP"`, `"Labour"`, `"Debt"`.

- title:

  What the table holds.

- layout:

  How the sheet is laid out, for the package's own use.

- default_metric_type,default_unit:

  What a series gets when the OBR's sheet does not state its unit. `NA`
  for tables that mix units.

- title_pattern:

  Regular expression that finds the table's title.

## Details

`table_id` is the OBR's own numbering from March 2025 onwards. Earlier
editions number some economy tables differently: household disposable
income is 1.12 here and 1.13 in October 2024.
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
finds a table by its title, so `table_id` means the same table in every
edition, and says so when that edition gives it another number.

Tables 6.11 and 6.15 have numbers only in the March 2024 edition. Since
then their sheets only refer to a table in the EFO report, and
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
returns `NULL` with a warning.

## See also

Other EFO:
[`get_efo_economy()`](https://charlescoverdale.github.io/obr/reference/get_efo_economy.md),
[`get_efo_fiscal()`](https://charlescoverdale.github.io/obr/reference/get_efo_fiscal.md),
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md),
[`get_monthly_profiles()`](https://charlescoverdale.github.io/obr/reference/get_monthly_profiles.md),
[`list_efo_economy_measures()`](https://charlescoverdale.github.io/obr/reference/list_efo_economy_measures.md)

## Examples

``` r
head(obr_efo_catalogue())
#>   table_id    file section                                             title
#> 1      1.1 economy     GDP GDP expenditure components (chain-linked volumes)
#> 2      1.2 economy     GDP       GDP expenditure components (current prices)
#> 3      1.3 economy     GDP                             GDP income components
#> 4      1.4 economy     GDP             Nominal GDP (non-seasonally adjusted)
#> 5      1.5 economy     GDP                                        Per person
#> 6      1.6 economy  Labour                                     Labour market
#>             layout default_metric_type default_unit
#> 1   quarterly_wide               level       gbp_bn
#> 2   quarterly_wide               level       gbp_bn
#> 3   quarterly_wide               level       gbp_bn
#> 4 quarterly_single               level       gbp_bn
#> 5   quarterly_wide                <NA>         <NA>
#> 6   quarterly_wide                <NA>         <NA>
#>                          title_pattern
#> 1  GDP expenditure components .*volume
#> 2 GDP expenditure components .*current
#> 3                GDP income components
#> 4              ^1\\.[0-9]+ Nominal GDP
#> 5                 Per (capita|person)$
#> 6                       Labour market$

# All tables in the Debt section
tables <- obr_efo_catalogue()
tables[tables$section == "Debt", c("table_id", "title")]
#>    table_id                                                          title
#> 33     6.11                                 Public sector net debt changes
#> 34     6.12                                          Total gross financing
#> 35     6.13                          Composition of public sector net debt
#> 36     6.14                         Composition of public sector net worth
#> 37     6.15                              Reconciliation of PSNCR and CGNCR
#> 38     6.16        Central government debt interest by financing component
#> 39     6.17 Outstanding stocks, debt interest payments and effective rates
```
