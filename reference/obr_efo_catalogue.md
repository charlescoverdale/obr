# List the tables in the OBR's detailed forecast

The tables that
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
can read: 17 on the public finances and 22 on the economy. The OBR's
separate workbooks on receipts, spending, policy and debt interest are
not covered.

## Usage

``` r
obr_efo_catalogue()
```

## Value

A data frame with one row for each table, and columns:

- table_id:

  The number to use, as text.

- file:

  The workbook: `"aggregates"` (public finances) or `"economy"`.

- section:

  Theme, such as `"Labour"` or `"Debt"`.

- title:

  What the table holds.

- layout, default_metric_type, default_unit:

  For the package's own use: how the sheet is laid out, and the unit of
  a series whose sheet states none.

## Details

`table_id` is the OBR's own number from March 2025 onwards. Tables 6.11
and 6.15 have numbers in the March 2024 edition only: since then their
sheets just refer to the EFO report.

## See also

Other EFO:
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md),
[`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md)

## Examples

``` r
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
