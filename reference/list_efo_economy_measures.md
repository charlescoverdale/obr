# List available EFO economy measures

Returns a data frame of the measures
[`get_efo_economy()`](https://charlescoverdale.github.io/obr/reference/get_efo_economy.md)
takes. Every other economy table is available from
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md).

## Usage

``` r
list_efo_economy_measures()
```

## Value

A data frame with columns `measure`, `sheet` (the table's identifier in
[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md))
and `description`.

## See also

Other EFO:
[`get_efo_economy()`](https://charlescoverdale.github.io/obr/reference/get_efo_economy.md),
[`get_efo_fiscal()`](https://charlescoverdale.github.io/obr/reference/get_efo_fiscal.md),
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md),
[`get_monthly_profiles()`](https://charlescoverdale.github.io/obr/reference/get_monthly_profiles.md),
[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md)

## Examples

``` r
list_efo_economy_measures()
#>      measure sheet
#> 1     labour   1.6
#> 2  inflation   1.7
#> 3 output_gap  1.14
#>                                                                                                description
#> 1                    Labour market: employment, unemployment, participation, hours, earnings, productivity
#> 2 Inflation: CPI, CPIH, RPI, rents, mortgage interest and deflators, as annual growth rates and as indices
#> 3                                           OBR central estimate of the output gap (% of potential output)
```
