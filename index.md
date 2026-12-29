# obr

Read the UK’s official forecasts and public finance statistics from the
Office for Budget Responsibility (OBR) into R.

## What is the OBR?

The [Office for Budget Responsibility](https://obr.uk/) is the UK’s
independent fiscal watchdog. HM Treasury decides how much to tax, spend
and borrow. It also used to write the official forecast of how that
would turn out. Since 2010 the OBR has written the forecast instead, so
the people making the plans no longer mark their own work.

Twice a year its *Economic and Fiscal Outlook* (EFO) forecasts how much
the government will borrow over the next five years. Once a year, at the
Budget, it also says whether the government is on course to meet its own
rules. The margin, or “headroom”, makes the headlines.

All of the numbers are free to download. They come as Excel workbooks
laid out for reading, not for analysis:

- **The files move.** Each edition has a new address
- **The tables are renumbered.** Household disposable income was Table
  1.13 in October 2024 and has been Table 1.12 since March 2025
- **One name can mean several things.** “CPI” is both an inflation rate
  and an index in the same table
- **Signs change.** The table behind the headroom showed a surplus until
  November 2025, and has shown a deficit since March 2026
- **There are typing errors.** One table in the October 2026 edition has
  a column for “2023-30”

`obr` deals with all of this. It finds the current file, saves it, and
returns a data frame with one row for each number, its unit, and a note
of the file it came from.

## How is this different from what already exists?

You can download the workbooks yourself. For one number from one
edition, that looks like this:

``` r

# Without obr
url <- "https://obr.uk/download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/"
download.file(url, "efo.xlsx", mode = "wb")
raw <- readxl::read_excel("efo.xlsx", sheet = "6.5", col_names = FALSE)
# ... find the row that holds the years, find "Current budget deficit" (or, in
# older editions, "Surplus on current budget"), turn text into numbers, and
# do it again with a new address after the next Budget ...

# With obr
obr_headroom()
```

A search of CRAN in December 2026 found no other package that reads the
OBR’s files.

## Installation

``` r

install.packages("obr")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/obr")
```

This page describes the development version. The [change
log](https://charlescoverdale.github.io/obr/news/) lists what differs
from the version on CRAN.

## Examples

How much is the government borrowing, and can you trust the forecast?
Each example adds a piece to the answer.

### 1. How much does the government borrow?

``` r

library(obr)

finances <- get_public_finances()
borrowing <- finances[finances$series == "Public sector net borrowing", ]
gdp <- finances[finances$series == "Nominal GDP (£ billion)", ]
borrowing <- borrowing[borrowing$period %in% gdp$period, ]
borrowing$share <- 100 * borrowing$value / gdp$value[match(borrowing$period, gdp$period)]

year <- as.numeric(substr(borrowing$period, 1, 4))
past <- !borrowing$is_forecast
par(mar = c(2.5, 4, 2.5, 1), las = 1, bty = "l")
plot(year[past], borrowing$share[past], type = "l", lwd = 2, col = "#1f4e79",
     xlim = range(year), ylim = c(-5, 15), xlab = "", ylab = "Per cent of GDP")
ahead <- year >= max(year[past])
lines(year[ahead], borrowing$share[ahead], lwd = 2, lty = 3, col = "#1f4e79")
abline(h = 0, col = "grey60")
title("Public sector net borrowing (dotted: forecast)", adj = 0, font.main = 1)
```

![Line chart of UK public sector net borrowing as a share of GDP since
1948, with the latest forecast
dotted](reference/figures/README-borrowing-1.png)

Borrowing reached 14.7 per cent of GDP in the first year of the
pandemic. It was 4.4 per cent in 2025-26 in the OBR’s November 2026
file, and the OBR expects 1.8 per cent by 2031-32. The last surplus was
in 2000-01.

### 2. Do the forecasts come true?

The OBR also publishes every forecast it has made, and the Treasury’s
before it. Here is each one since June 2010, against what happened:

``` r

panel <- obr_forecast_panel("PSNB_pct")
panel <- panel[match("June 2010", panel$forecast_date):nrow(panel), ]
# A mistake in the OBR's file: it repeats the 2024-25 outturn for 2025-26
panel[["2025-26"]][panel$forecast_date == "October 2026"] <- NA

years <- names(panel)[names(panel) >= "2009-10" & names(panel) <= "2031-32"]
x <- as.numeric(substr(years, 1, 4))
par(mar = c(2.5, 4, 2.5, 1), las = 1, bty = "l")
matplot(x, t(panel[years]), type = "l", lty = 1, col = "#b9c3cc",
        ylim = c(-3, 20), xlab = "", ylab = "Per cent of GDP")
abline(h = 0, col = "grey60")
lines(year[past & year >= 2009], borrowing$share[past & year >= 2009], lwd = 3, col = "#1f4e79")
legend("topright", c("Outturn", "Each forecast"), lwd = c(3, 1), col = c("#1f4e79", "#b9c3cc"), bty = "n")
title("Public sector net borrowing", adj = 0, font.main = 1)
```

![Line chart of every OBR forecast of borrowing since June 2010 against
the outturn. Most forecasts fall towards zero while the outturn stays
higher](reference/figures/README-forecasts-1.png)

Most forecasts have borrowing falling away. It usually has not. Of the
27 forecasts for three years ahead that can now be checked, 25 were too
low. Official forecasts in other countries tend to be too optimistic as
well: see Frankel (2011) below. Not all of the gap is the forecasters’
doing: policy changed after they wrote, the pandemic came, and the
definition of borrowing was revised.

### 3. How much room is there now?

The government’s main rule asks for a surplus on day-to-day spending in
2029-30. The headroom is what is left over:

``` r

editions <- c("October 2024", "March 2025", "November 2025", "March 2026", "October 2026")
headroom <- lapply(editions, obr_headroom, target_year = "2029-30")
data.frame(
  forecast = editions,
  gbp_bn = sapply(headroom, function(x) round(x$value[x$is_target_year], 1))
)
#>        forecast gbp_bn
#> 1  October 2024    9.9
#> 2    March 2025    9.9
#> 3 November 2025   21.7
#> 4    March 2026   23.6
#> 5  October 2026   14.5
```

GBP 14.5bn is not much. The typical (median) miss in the second example
was 1.6 per cent of GDP, which would be about GBP 57bn in 2029-30. The
OBR’s own figure for the typical miss three years ahead is lower, at GBP
34bn ([October 2026
forecast](https://obr.uk/efo/economic-and-fiscal-outlook-october-2026/),
paragraph 1.26). That is still more than twice the headroom.

### 4. Why did it shrink this year?

Any table from the detailed forecast can be read, in any edition since
March 2024. So line up the last two:

``` r

march   <- get_efo_table("6.5", vintage = "March 2026")
october <- get_efo_table("6.5", vintage = "October 2026")

change <- merge(march, october, by = c("period", "heading", "series"), suffixes = c("_march", "_october"))
change <- change[change$period == "2029-30" & change$heading == "Current budget", ]
change$change <- change$value_october - change$value_march
change[c("series", "value_march", "value_october", "change")]
#>                    series value_march value_october    change
#> 29 Current budget deficit   -23.56364     -14.52672  9.036920
#> 30    Current expenditure  1381.40371    1408.82630 27.422589
#> 31       Current receipts  1491.94442    1513.18454 21.240126
#> 32           Depreciation    86.97707      89.83153  2.854457
```

The figures are in GBP billion, and a negative deficit is a surplus. The
OBR now expects GBP 21.2bn more revenue in 2029-30 than it did in March,
but GBP 27.4bn more day-to-day spending and GBP 2.9bn more depreciation.
That takes GBP 9.0bn off the headroom.

### 5. Was it the Budget?

The policy measures database has the effect of each measure on
borrowing. Positive means less borrowing, for tax and spending alike:

``` r

measures <- get_policy_measures(since = "2029-30")
budget <- measures[measures$event == "Budget 2026" & measures$fiscal_year == "2029-30", ]
aggregate(value_mn ~ type, budget, function(x) round(sum(x)))
#>       type value_mn
#> 1 spending    -1699
#> 2      tax     5759

taxes <- aggregate(value_mn ~ head, budget[budget$type == "tax", ], function(x) round(sum(x)))
head(taxes[order(-taxes$value_mn), ], 4)
#>                         head value_mn
#> 14                Income tax     3975
#> 20                Onshore CT     2575
#> 23                       VAT     1084
#> 18 Landlord registration fee      213
```

Taken together, the measures in the Budget lower borrowing in 2029-30 by
GBP 4.1bn. The forecast for that year still went up by GBP 10.4bn. So
the direct effect of the Budget is not the reason. [The OBR’s
report](https://obr.uk/efo/economic-and-fiscal-outlook-october-2026/)
puts the change mainly down to higher debt interest.

The guide, [Working with the detailed
forecast](https://charlescoverdale.github.io/obr/articles/efo-forecasts.html),
goes further into the tables.

## Functions

### Public finances since 1946

From the [Public Finances Databank](https://obr.uk/data/). The latest
forecast follows the past, and `is_forecast` tells them apart.

| Function | Description |
|----|----|
| [`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md) | All 27 totals: borrowing, debt, receipts, spending, GDP and more |
| [`get_psnb()`](https://charlescoverdale.github.io/obr/reference/get_psnb.md) | Public sector net borrowing |
| [`get_psnd()`](https://charlescoverdale.github.io/obr/reference/get_psnb.md) | Public sector net debt, since 1974-75 |
| [`get_expenditure()`](https://charlescoverdale.github.io/obr/reference/get_psnb.md) | Total spending |
| [`get_receipts()`](https://charlescoverdale.github.io/obr/reference/get_receipts.md) | Receipts by tax, since 1999-00 |

### Every past forecast

From the [Historical Official Forecasts Database](https://obr.uk/data/).

| Function | Description |
|----|----|
| [`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md) | The 10 series: borrowing, debt, receipts, spending, GDP and inflation |
| [`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md) | Every forecast of one series, with one row for each year |
| [`obr_forecast_panel()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md) | The same, with a row for each forecast and a column for each year |

### The latest forecast in detail

From the workbooks that come with each [Economic and Fiscal
Outlook](https://obr.uk/efo/).

| Function | Description |
|----|----|
| [`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md) | The 39 tables that can be read |
| [`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md) | One of them, from any edition. Economy tables start in March 2020 and fiscal tables in March 2024 |
| [`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md) | The surplus on day-to-day spending, the test in the government’s main rule since October 2024 |

### Budget measures

From the [Policy Measures Database](https://obr.uk/data/).

| Function | Description |
|----|----|
| [`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md) | The effect on borrowing of each tax measure since 1970 and each spending measure since 2010 |

### Saved files

| Function | Description |
|----|----|
| [`clear_cache()`](https://charlescoverdale.github.io/obr/reference/clear_cache.md) | Delete the files the package has saved |

### Good to know

- **To make an analysis repeatable, name the edition:**
  `get_efo_table("6.5", vintage = "October 2024")`. Without it you get
  the newest, which changes at each Budget
- **Where a table came from** is printed above it, and
  `attr(x, "source")` returns it: the edition, address, date and
  fingerprint of the file
- **Saved files.** Downloads are kept in
  `tools::R_user_dir("obr", "cache")` for a week, then fetched again in
  case the OBR has corrected them. A new edition is fetched within a day
  of the OBR listing it. `refresh = TRUE` does both now.
  `options(obr.cache_dir = "path")` saves elsewhere
- **When the site is down,** you get the saved copy and a warning with
  its date. An edition that you name is never replaced by another
- **A mistake in the OBR’s file.** The October 2026 forecasts database
  repeats the 2024-25 outturn for 2025-26.
  [`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md)
  leaves the number as published, and warns you
- **The headroom needs a target year.** The rules change, so
  [`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md)
  leaves the choice to you. Its help page says which year the current
  rule uses, and why the March 2024 figure is not the headroom quoted
  then

## Academic references

- Beetsma, R., Debrun, X., Fang, X., Kim, Y., Lledó, V., Mbaye, S. and
  Zhang, X. (2019). Independent fiscal councils: Recent trends and
  performance. *European Journal of Political Economy*, 57, 53-69.
  [doi:10.1016/j.ejpoleco.2018.07.004](https://doi.org/10.1016/j.ejpoleco.2018.07.004).
  Compares fiscal watchdogs across countries. Finds tentative evidence
  that they go with more accurate forecasts and better compliance with
  fiscal rules.
- Calmfors, L. and Wren-Lewis, S. (2011). What should fiscal councils
  do? *Economic Policy*, 26(68), 649-695.
  [doi:10.1111/j.1468-0327.2011.00273.x](https://doi.org/10.1111/j.1468-0327.2011.00273.x).
  The case for independent fiscal watchdogs, with case studies of the
  Swedish council and the OBR.
- Cloyne, J. (2013). Discretionary tax changes and the macroeconomy: New
  narrative evidence from the United Kingdom. *American Economic
  Review*, 103(4), 1507-1528.
  [doi:10.1257/aer.103.4.1507](https://doi.org/10.1257/aer.103.4.1507).
  Estimates what UK tax changes do to GDP. An example of the research
  that a record of tax measures makes possible.
- Frankel, J. (2011). Over-optimism in forecasts by official budget
  agencies and its implications. *Oxford Review of Economic Policy*,
  27(4), 536-562.
  [doi:10.1093/oxrep/grr025](https://doi.org/10.1093/oxrep/grr025).
  Finds that official budget forecasts in 33 countries are too
  optimistic on average, and more so three years ahead.

## Related packages

| Package | What it adds |
|----|----|
| [ons](https://github.com/charlescoverdale/ons) | GDP, inflation and employment from the Office for National Statistics |
| [hmrc](https://github.com/charlescoverdale/hmrc) | Tax receipts by month from HM Revenue and Customs |
| [boe](https://github.com/charlescoverdale/boe) | Interest rates and gilt yields from the Bank of England |
| [debtkit](https://github.com/charlescoverdale/debtkit) | Debt projections and stress tests |
| [inflateR](https://github.com/charlescoverdale/inflateR) | Amounts in real terms |
| [greenbook](https://github.com/charlescoverdale/greenbook) | Appraisal of public spending |

## Licence

The package is under the MIT licence. The data belong to the OBR, which
lets you use them free of charge under the [Open Government
Licence](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
Please name the Office for Budget Responsibility as the source. The
package is not made or endorsed by the OBR.

Please report problems at [GitHub
Issues](https://github.com/charlescoverdale/obr/issues).

## Keywords

Office for Budget Responsibility, OBR, UK public finances, government
borrowing, public sector net debt, fiscal rules, headroom, Economic and
Fiscal Outlook, EFO, Budget, tax receipts, public spending, official
forecasts, policy measures
