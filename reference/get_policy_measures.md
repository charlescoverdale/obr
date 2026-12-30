# Get the tax and spending measures of every Budget

The cost or saving of every tax measure since the 1970 Budget and every
spending measure since the June 2010 Budget, in GBP million for each
year, from the OBR's Policy Measures Database.

## Usage

``` r
get_policy_measures(
  type = c("tax", "spending"),
  search = NULL,
  since = NULL,
  refresh = FALSE
)
```

## Arguments

- type:

  `"tax"`, `"spending"` or both, which is the default.

- search:

  Optional text to look for in `measure` and `head`, ignoring case, such
  as `"alcohol"`. It is read as a regular expression.

- since:

  Optional financial year, such as `"2020-21"`. Leaves out the effects
  in earlier years. It does not leave out earlier measures: a 1974
  measure still has a value for 2026-27. Filter on `event` for that.

- refresh:

  If `TRUE`, download the file again even if there is a saved copy.

## Value

An
[obr_tbl](https://charlescoverdale.github.io/obr/reference/obr_tbl.md)
with one row for each measure, head and year, and no rows if nothing
matches. The columns are:

- type:

  `"tax"` or `"spending"`.

- event:

  The OBR's name for the Budget or other event, such as
  `"Autumn Budget 2024"`. A second Budget in a year is
  `"Budget 2015 #2"`.

- measure:

  Description of the measure.

- head:

  The tax or kind of spending affected.

- fiscal_year:

  Financial year, such as `"2024-25"`.

- value_mn:

  Effect on the public finances in GBP million. Positive reduces
  borrowing.

The OBR lists some measures on several lines that have the same words in
every column. They are separate amounts, so add them up, and do not join
tables on these columns.

## Details

**The sign.** A positive number reduces borrowing and a negative number
adds to it, for tax and spending alike. A tax rise is positive and more
spending is negative, so the net effect of a Budget is the plain sum.

**Several rows for one measure.** A measure that affects several taxes
or kinds of spending has a row for each, and a few have more than one
row for the same head. Sum over the rows to get the total for a measure.

**What the numbers are.** They are the estimates made at the time, not
what a measure turned out to raise, and they count direct effects only.
The Treasury costed each measure for the two to five years after it was
announced. The OBR carries each costing on in line with nominal GDP, so
for an old measure most values are extrapolations, which the OBR calls
uncertain.

**What is left out.** Before 2010, governments tended to publish only
the measures that cost or raised more than GBP 50 million in a year. The
OBR does not think that this changes the totals much.

## Examples

``` r
# \donttest{
op <- options(obr.cache_dir = tempdir())
try({
  measures <- get_policy_measures(since = "2029-30")
  budget <- measures[measures$event == "Autumn Budget 2024" &
                       measures$fiscal_year == "2029-30", ]
  # Effect on the public finances that year, GBP million: positive reduces borrowing
  aggregate(value_mn ~ type, budget, sum)
})
#> ℹ Downloading the Policy Measures Database from the OBR.
#>       type  value_mn
#> 1 spending -71596.33
#> 2      tax  41538.20
options(op)
# }
```
