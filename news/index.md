# Changelog

## obr (development version)

- `get_efo_table("1.15")` said that every growth rate was on a year
  earlier. Up to March 2024 the quarterly ones are on the quarter
  before, so potential growth seemed to go from 0.4 to 1.6 per cent
  between March and October 2024. `metric_type` is now `"qoq_pct"` for
  those.

- `get_forecasts("PSNB_pct")` leaves out eight figures that the OBR’s
  file takes from an earlier forecast, in November 1995, 2000 and 2008,
  and warns. Borrowing in 2009-10 was forecast at 8.0 per cent of GDP in
  November 2008, and the file says 2.9.

- The help of
  [`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
  lists the indices whose heading names the wrong base year.

### The sign of a policy measure

An example of
[`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md)
said that it adds up what a Budget added to borrowing. It is the other
way round: a positive value reduces borrowing. The figures and the rest
of the help were right.

### A growth rate with the opposite sign

The help of
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
says that the growth of the “Equilibrium unemployment rate” in Table
1.15 is really that of one minus the rate: it is negative when the rate
goes up. The OBR’s label does not say so.

### A damaged saved file is downloaded again

A saved workbook that was cut short later, by a full disk or a program
that syncs files, gave the error “zip file cannot be opened” for up to a
week. The package now downloads it again.

### A row with no year is no longer dropped without a word

- [`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
  warns when the OBR has left the period of a row or column of figures
  blank. It happens once in the 19 files tested, the editions from March
  2020 to October 2026: household income in November 2020 has no label
  on its last row, for 2025, and the package left the row out in
  silence.
- The help now says that receipts are counted when tax is due and not
  when it is paid, that the ONS has newer figures for borrowing than the
  databank, and that the database of policy measures lists some measures
  on several lines.
- The README gives the OBR’s own figure for its typical miss, GBP 34bn,
  beside the package’s.

### Cut to nine functions

The package had 32 functions. It now has nine, for the four things
people come to the Office for Budget Responsibility (OBR) for: the
public finances since 1946, every past forecast, the detailed tables of
any recent forecast, and the measures in each Budget. The rest were
shortcuts to those, or read files that few people use. With less to keep
up, it is quicker to repair when the OBR changes a file.

| Removed | Use instead |
|----|----|
| `get_psnb()`, `get_psnd()`, `get_expenditure()` | `x <- get_public_finances()`, then `x[x$series == "Public sector net borrowing", ]`, or `"Public sector net debt"` or `"Total managed expenditure"` |
| `obr_forecast_panel()` | [`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md). The help shows how to give each year a column |
| `get_efo_fiscal()` | `get_efo_table("6.5")` |
| `get_efo_economy()`, `list_efo_economy_measures()` | `get_efo_table("1.7")` for inflation, `"1.6"` for the labour market, `"1.14"` for the output gap; [`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md) lists the tables |
| `obr_pin()`, `obr_unpin()`, `obr_pinned()`, `obr_as_of()`, `obr_efo_vintages()` | The `vintage` argument of [`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md) and [`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md). The editions are listed at <https://obr.uk/efo/> |
| `obr_compare_vintages()` | Two calls of [`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md) and [`merge()`](https://rdrr.io/r/base/merge.html): see [`vignette("efo-forecasts")`](https://charlescoverdale.github.io/obr/articles/efo-forecasts.md) |
| `obr_actual_vs_forecast()` | [`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md) and [`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md), matched on `period` |
| `policy_measures_summary()` | `aggregate(value_mn ~ type + event + fiscal_year, get_policy_measures(), sum)` |
| `obr_provenance(x)` | `attr(x, "source")` |
| `obr_fiscal_rules()` | The Charter for Budget Responsibility; [`?obr_headroom`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md) has the target year |
| `get_monthly_profiles()`, `get_forecast_revisions()`, `get_welfare_spending()`, `get_incapacity_spending()`, `get_incapacity_caseloads()` | The OBR’s own files at <https://obr.uk/data/> |
| `get_pension_projections()` | It returned nothing (`NULL`, with a warning) since 0.5.1 |

### If you used a removed function

These faults are in version 0.6.3:

- `obr_actual_vs_forecast("PSND")` took a forecast in per cent of GDP
  away from an outturn in GBP billion. For 2000-01 the “error” was
  -290.8. For every series it also counted the databank’s forecast years
  as outturn, so the March 2026 forecast for 2030-31 already had an
  “actual”.
- `get_efo_economy("inflation")` gave growth rates and index levels the
  same name and the same unit. For the fourth quarter of 2027, CPI was
  both 2.9 and 148.9 per cent.
- `obr_compare_vintages()` matched every series with every other of the
  same name.
- `obr_efo_vintages()` had the March 2026 forecast on 26 March. It came
  out on 3 March, so `obr_as_of()` was wrong between the two.
- `get_monthly_profiles()` and `get_forecast_revisions()` had several
  rows with the same name and no way to tell them apart.
- `obr_fiscal_rules()` named the wrong Act. The rules rest on the Budget
  Responsibility and National Audit Act 2011.

### Results that change

- [`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
  gave the wrong table for some numbers in October 2024 and March 2024,
  because the OBR numbered its economy tables differently then: “1.20”,
  the electricity price, gave food inflation. Tables are now found by
  title, and a number means the same table in every edition. The one
  exception is Table 6.6, where the OBR changed the contents: see
  [`?get_efo_table`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md).

- Series that share a name can now be told apart.
  [`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
  has a new `heading` column. In Table 1.7, “CPI” was both a growth rate
  and an index, and both were labelled per cent. In Table 6.1,
  “Consumption” stood for central government, local government and the
  Bank of England.

- Units are read from the sheet. They were partly guessed from the name
  of the series, which gave wrong units for exchange rates, the
  electricity price, effective interest rates, public sector net worth
  and the databank’s GDP deflator.

- [`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
  keeps columns that it used to drop without a message, such as business
  investment in Table 1.1. The new `period_type` argument returns the
  OBR’s own annual figures, which were dropped too.

- [`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md)
  works for every edition from March 2024. It failed for those before
  March 2026, in which the OBR gives a surplus where it now gives a
  deficit. The help now says which rule applied: in March 2024 it was
  about debt, so the number for that edition is not the headroom quoted
  at the time.

- `get_forecasts("GDP")` is nominal GDP in GBP billion. It was described
  and labelled as growth in per cent. `"real_GDP"` and `"CPI"` are for
  calendar years and were labelled as financial years.

- [`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md)
  includes the October 2026 forecast. It had stopped at March 2026.

- The databank functions have a new `is_forecast` column. The databank
  runs on to the end of the latest forecast, and nothing marked where
  outturn stopped. They also use the newest databank, which can be more
  recent than the forecast: borrowing in 2024-25 was 149.769 and is now
  149.849.

- [`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md)
  returns the same numbers, but the help had the sign of spending
  measures the wrong way round. Positive reduces borrowing, for spending
  as for tax. Heads that differed only in capital letters are now the
  same.

- [`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
  stops with an error when an edition does not have the table, or only
  refers to the EFO report. It returned `NULL` with a warning, which
  failed later and further away.

- Arguments that make no sense stop with a message that says what is
  allowed. `get_policy_measures(type = NULL)` gave tax measures only,
  `get_forecasts(NULL)` gave borrowing, and
  `get_policy_measures(search = "")` gave everything.

### Downloads

- The newest edition is found on the OBR’s data page, so a new forecast
  needs no new version of this package.

- If the OBR’s website refuses a request or fails, you get an error that
  says so. Before, the functions could go on to an older edition and
  return it without a word. An edition that you name is never replaced
  by another. If you asked for the newest and have a copy on your
  computer, you get that, with a warning that gives its edition and
  date.

- Lost connections and temporary errors are tried again, twice. If the
  website asks for a wait of over 20 seconds, that is an error and not a
  pause that could last an hour. A download that stalls stops after five
  minutes.

- A failed, cut-off or empty download never replaces a good saved file,
  and neither does a web page or another zip file sent in place of a
  workbook.

- [`clear_cache()`](https://charlescoverdale.github.io/obr/reference/clear_cache.md)
  deletes only files that obr downloaded. If you had pointed
  `options(obr.cache_dir = )` at a folder that held your own work, it
  deleted every file in it. The default folder was never affected.

### Other changes

- Tables print the edition, address and date of their file.
  [`rbind()`](https://rdrr.io/r/base/cbind.html) returns a plain data
  frame, because its rows can come from several files. The
  [`summary()`](https://rdrr.io/r/base/summary.html) method is gone;
  [`summary()`](https://rdrr.io/r/base/summary.html) now describes the
  columns.

- Mistyped years in the OBR’s tables are corrected with a message. An
  outturn repeated for two years gives a warning, and the number is left
  as published.

- The guide and the README are built by running their code. Several
  examples in them returned nothing, and some of the text did not agree
  with the data. Three guides are gone with the functions they were
  about.

- obr now needs httr2 1.2.2 or later, and rlang.

## obr 0.6.3

CRAN release: 2026-11-01

Bug-fix release. Three functions failed for any user without a cached
copy of the source file, and one returned out-of-date data without
saying so. Local test runs did not catch either because they read from
the cache, which itself never expired.

### Cached files no longer outlive their edition

Every edition of a publication was cached under one fixed file name that
never expired, so once a file was downloaded, later editions were never
fetched: the provenance named the new edition while the numbers came
from the old file. A machine that first ran `get_efo_fiscal()` in April
2026 was still returning the March 2026 EFO, labelled October 2026. Each
edition is now cached under its own name, and cached files are
downloaded again after 7 days (`options(obr.cache_ttl = )`, in hours).
If that download fails, the expired copy is used with a warning.

### Historical forecasts and policy measures download again

The OBR now serves the Historical Official Forecasts Database and the
Policy Measures Database from undated addresses
(`/download/historical-official-forecasts-database/` and
`/download/policy-measures-database/`) that redirect to the current
file. Every dated address the package probed, including the March 2025
fallback, now returns 404, so
[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md),
`obr_actual_vs_forecast()`, `obr_forecast_panel()` and
[`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md)
errored on a cold cache. The undated addresses are now tried first and
are the fallback.

The vintage recorded in provenance is now read from the file the address
redirects to, so these tables report “Spring 2026” and “March 2026”
rather than `NA`. `obr_url_vintage()` accepts the underscore and
Spring/Autumn forms the OBR uses in filenames.

### Public finances databank was a year old

`get_psnb()`, `get_psnd()`,
[`get_receipts()`](https://charlescoverdale.github.io/obr/reference/get_receipts.md),
`get_expenditure()` and
[`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md)
read the databank from an undated address that, after the October 2026
EFO, still served the November 2025 edition. Each edition now has a
dated address (`public-finances-databank-october-2026-efo`); these are
probed newest first, with the undated one as the fallback, and the
vintage in provenance is read from the dated address (“October 2026”).

### Duplicate forecast vintage in the historical database

The Spring 2026 database labels the July 1997 Budget “July 1996”, giving
two forecasts with the same date. `obr_forecast_panel()` kept only the
first, with a warning from
[`stats::reshape()`](https://rdrr.io/r/stats/reshape.html). The second
label is now corrected to “July 1997” when it follows “November 1996”,
and every series was checked for other duplicate keys (none).

### Welfare Trends Report functions pinned to the incapacity edition

Each Welfare Trends Report has its own theme. The June 2026 report is on
fraud and error, and its chart numbers point at fraud and error rates.
Resolving “the latest report”, which the package tried to do, therefore
either failed (`get_welfare_spending()`) or would have returned fraud
and error rates labelled as incapacity spending
(`get_incapacity_spending()`, `get_incapacity_caseloads()`). These three
functions now read the October 2024 report, the most recent on
incapacity benefits, and check each sheet’s chart title before parsing,
so a renumbered workbook is an error rather than the wrong series.

### Tables 6.11 and 6.15 returned a different table

In every EFO workbook since at least October 2024, sheets 6.11 (net debt
year-on-year changes) and 6.15 (reconciliation of PSNCR and CGNCR) hold
one line, such as “See Table 6.3 of our October 2026 Economic and fiscal
outlook”. That points at a table in the EFO report. Since 0.5.0,
[`get_efo_table()`](https://charlescoverdale.github.io/obr/reference/get_efo_table.md)
fetched the sheet with that number from the workbook instead and
returned it under the original title: 6.11 gave general government
receipts labelled as net debt changes, and 6.15 gave Bank of England
cash transfers or APF runoff. Both now return `NULL` with a warning that
quotes the OBR’s pointer. A sheet with no pointer (some older editions)
is parsed as an ordinary table.

### Footnote markers after a bracket

`strip_footnote()` removed a trailing footnote digit only after a
letter, full stop or space, so a series named “Onshore corporation tax
(includes Bank Surcharge and EGL)3” kept its marker. A closing bracket
now counts too.

### October 2026 EFO

- `obr_efo_vintages()`, `obr_as_of()` and `obr_pin()` know the October
  2026 EFO (published 28 October 2026). `get_efo_fiscal()` and
  `get_efo_economy()` already resolved it; their offline fallbacks now
  point at it too.

## obr 0.6.2

CRAN release: 2026-08-24

Recovery release. obr was archived from CRAN on 2026-08-22 because the
test ERROR reported for 0.6.0 was not corrected before the 2026-08-21
deadline. This release carries the 0.6.1 fix, which was prepared on
2026-08-15 but never submitted, and hardens the examples against the
same underlying cause.

### The archived failure, and the fix carried over from 0.6.1

[`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md)
validated its `search` and `since` arguments only after downloading the
Policy Measures Database. The argument-validation tests therefore needed
the network, and failed on the macOS builders when obr.uk returned HTTP
403. Both arguments are now checked before any download happens, so
malformed input fails fast and offline, and no workbook is fetched for a
call that cannot succeed.

### Retry time is now bounded

`req_retry()` treats a 403 from obr.uk as transient, which is right for
a real user hitting the CDN’s rate limiting, but wrong for a machine the
CDN refuses outright: every request sat through the full 2 + 4 + 8
second backoff before failing. Wrapping the examples in
[`try()`](https://rdrr.io/r/base/try.html) stopped that being an ERROR
but left it slow, and the package being slow on CRAN’s builders is what
started this.

Both retry blocks now set `max_seconds = 5`. Measured against an
always-403 endpoint, a refused request costs 15.2s uncapped and 6.6s at
this setting. Caps of 8 seconds or above measured no better, because the
uncapped backoff already completes inside them. A genuine transient 403
still recovers, and a normal download is unaffected: `get_psnb()` and
`get_efo_fiscal()` both return in around 2 seconds.

### DESCRIPTION no longer advertises the FSR pension projections

The package Description still listed “the Fiscal Risks and
Sustainability Report (50-year state pension projections)” among the
sources covered. `get_pension_projections()` has been deprecated since
0.5.1 and returns NULL, so that clause has been wrong since then and
shipped to CRAN in 0.6.0. Removed. The README limitation covering the
same ground has been rewritten: it described the v0.4.x state, in which
only 4 EFO detailed-forecast tables were exposed, when v0.5.0 took that
to all 39.

### Examples hardened against an unreachable obr.uk

Every unguarded `\donttest{}` example that makes a network call is now
wrapped in [`try()`](https://rdrr.io/r/base/try.html), so an unreachable
or rate-limited obr.uk produces a printed condition rather than an
example ERROR. That covers 20 of the 24 `\donttest{}` blocks. The other
four are already safe: three
([`obr_headroom()`](https://charlescoverdale.github.io/obr/reference/obr_headroom.md),
`get_monthly_profiles()`, and one of the
[`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md)
examples) already guard their calls with
[`tryCatch()`](https://rdrr.io/r/base/conditions.html), and
[`clear_cache()`](https://charlescoverdale.github.io/obr/reference/clear_cache.md)
touches only the local cache.

This is the same class of failure that produced the `donttest` ERROR
reported against 0.2.5. obr.uk returns HTTP 403 to the CRAN build
machines as a rate-limiting measure rather than as a genuine “not
found”, and the package retries those, so an example that cannot reach
the site spends its retry budget and then fails. Wrapping in
[`try()`](https://rdrr.io/r/base/try.html) means the retry budget is
still spent but the check no longer errors.

The `options(op)` cache-directory restore stays outside the
[`try()`](https://rdrr.io/r/base/try.html), so it runs whether or not
the download succeeded.

## obr 0.6.1

Patch release fixing the test ERROR reported on the CRAN macOS check
flavours for 0.6.0.

[`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md)
validated its `search` and `since` arguments only after downloading the
Policy Measures Database. The argument-validation tests therefore needed
the network, and failed on the macOS builders when obr.uk returned HTTP
403. Both arguments are now checked before any download happens, so
malformed input fails fast and offline, and no workbook is fetched for a
call that cannot succeed.

## obr 0.6.0

CRAN release: 2026-08-02

Budget-readiness release ahead of the autumn 2026 fiscal event.

### New: `get_monthly_profiles()`

Wraps the monthly profiles workbook the OBR publishes alongside each
EFO: the full-year forecast for receipts, spending, and the CGNCR
apportioned across the twelve months of the fiscal year. These profiles
are the reference point for judging each month’s ONS/HMT public sector
finances outturn (“borrowing so far this year vs the OBR profile”) in
the run-up to a fiscal event. Monthly rows use the new
`period_type = "month"` (`period` in `"YYYY-MM"` format); each series
also carries a `fiscal_year` row with the full-year forecast the profile
sums to.

### New: `obr_headroom()`

Returns the current budget surplus path from EFO Table 6.5: the margin
against the Charter’s stability rule (“headroom”) in every forecast
year. Pass `target_year` to flag the year the rule bites on. The target
year is deliberately not guessed by the package because the Charter’s
convention changes over time; see `obr_fiscal_rules()`.

### Autumn-EFO readiness fixes

- Fixed a URL-resolution bug that would have surfaced on Budget day: the
  dynamic resolver probed `march-<year>` slugs before `october-<year>` /
  `november-<year>` within each year, so once an autumn EFO published,
  the package would have kept silently returning the spring EFO for the
  rest of the year. Candidates are now probed newest-first. The same fix
  is applied to the Historical Forecasts Database and Policy Measures
  Database resolvers.
- The resolver now rejects candidate URLs that resolve to HTML pages
  (soft 404s), so a WordPress error page can never be cached as data.
- `obr_pin()` and `vintage =` arguments now accept a well-formed vintage
  label that is not yet in the package’s EFO calendar (e.g.
  `"November 2026"` on Budget day, before a package update ships). The
  download URL is constructed from the OBR’s slug convention, with a
  warning.

### `obr_compare_vintages()` covers all 39 tables

`what` now accepts any table id from
[`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md)
(e.g. `"6.16"` to diff the debt interest forecast across two vintages),
in addition to the four named shortcuts.

## obr 0.5.1

CRAN release: 2026-07-27

### Deprecated

- `get_pension_projections()` is deprecated and now returns `NULL` with
  a warning. In July 2026 the OBR restructured the Fiscal Risks and
  Sustainability Report workbook set: the executive-summary sheet this
  function read (`C1.2`, state pension spending split into demographic
  and triple-lock scenarios) no longer exists, so a live call errored
  with `"Sheet 'C1.2' not found"`. The equivalent series is now
  published in the FSR Chapter 3 “Long-term spending projections”
  workbook as Chart 3.11 (“State pension spending under alternative
  uprating assumptions”), with a different scenario structure. The stub
  is retained so existing scripts do not fail with “object not found”;
  it will be removed in a future release. This resolves the `donttest`
  check ERROR reported on CRAN for 0.2.5.

## obr 0.5.0

### Full EFO detailed-forecast-table coverage (39 of 39)

This release closes the v0.3.x feedback that “the range of forecast
lines was fairly limited” by exposing every detailed-forecast table in
the EFO Aggregates and Economy workbooks. v0.4.x exposed 4. v0.5.0
exposes all 39: 35 via standard layout parsers, 2 via bespoke layout
parsers (`subsector_matrix` for Table 6.4, `quarterly_indented` for
Table 6.10), and 2 via cross-reference auto-follow to the previous EFO
vintage (Tables 6.11 and 6.15, which OBR redirects to Tables 6.2 and 6.5
of the November 2025 EFO).

### New: `get_efo_table()` and `obr_efo_catalogue()`

- [`obr_efo_catalogue()`](https://charlescoverdale.github.io/obr/reference/obr_efo_catalogue.md)
  returns a data frame describing every detailed- forecast table the
  package can fetch: `table_id`, `file`, `section`, `title`, `layout`,
  default `metric_type`, default `unit`. Use this to discover what’s
  available.
- `get_efo_table(table_id, vintage, refresh)` is the generic dispatcher.
  Pass any catalogue id (e.g. `"6.13"`, `"1.19"`, `"6.1"`) and get the
  parsed contents back in the standard v0.4.0 schema (`period`,
  `period_type`, `series`, `metric_type`, `value`, `unit`).

`get_efo_fiscal()` and `get_efo_economy()` are now thin wrappers over
the dispatcher and continue to work unchanged. Series names for the
single-series Economy tables (output gap, nominal GDP, electricity
price) are preserved via internal overrides so v0.4.x scripts still
match.

### New layouts handled

The dispatcher routes each table to one of:

- `quarterly_wide` periods in col 2 (Q1/Q2 strings), series across
- `quarterly_single` periods in col 2, single value column to the right
- `annual_year_wide` calendar years as column headers, series in col 2
- `annual_period_wide` calendar years in col 2 (rows), series across
- `fiscal_year_wide` fiscal years as column headers, series in col 2
- `subsector_matrix` single fiscal year, series in col 2, sub-sector in
  column headers (used for Table 6.4); adds a `sub_sector` extra column
- `quarterly_indented` “Q1 2016” format periods in col 3, value in col
  4, with Outturn/Forecast section markers in col 2 (used for Table
  6.10)
- `cross_reference` sheet redirects to a previous EFO; the dispatcher
  follows the redirect, fetches the named vintage, and returns the
  linked table with provenance pointing at the previous vintage

### Classifier hardening

Tightened `classify_metric_type()` so the v0.5.0 expanded coverage tags
each row correctly:

- `Index-linked gilts` (and similar) is no longer classified as
  `metric_type = "index"`. The “index” pattern now requires `Index` at
  the end of the series name or an explicit `(2015=100)` / `(2010=100)`
  base-year tag. Net-debt composition (Table 6.13) now correctly tags
  every row as `pct`.
- Bare `change` no longer triggers `yoy_pct` because OBR uses “change in
  X” for level differences too
  (e.g. `Adjustment for the change in pension entitlements`, in £bn).
  Explicit YoY signals (`growth`, `inflation`, `y/y`, `yoy`,
  `year on year`, `% change`, `annual %`) still trigger.

## obr 0.4.0

### Breaking: standard tidy long schema for the EFO / PFD / HFD / WTR / FSR functions

This release standardises the columns returned by the data-fetching
functions backing the Public Finances Databank (PFD), Economic and
Fiscal Outlook (EFO), Historical Forecasts Database (HFD), Welfare
Trends Report (WTR), and Fiscal Risks and Sustainability Report (FSR) so
they can be [`rbind()`](https://rdrr.io/r/base/cbind.html)’d, joined,
plotted, and reasoned about the same way regardless of which OBR
publication produced them. Driven by feedback from Ben Northcott (Office
for Budget Responsibility) on the v0.3.x release.

The Forecast Revisions Database (`get_forecast_revisions()`) and Policy
Measures Database
([`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md))
keep their existing multi-dimensional schemas in v0.4.0; migrating them
to the standard schema is queued for a later release.

All long-format outputs from the EFO / PFD / HFD / WTR / FSR functions
now share the columns:

- `period` - the time period as a character string
- `period_type` - one of `"fiscal_year"`, `"quarter"`, `"calendar_year"`
- `series` - the variable name
- `metric_type` - one of `"level"`, `"yoy_pct"`, `"index"`, `"pct"`,
  `"pct_pts"`
- `value` - the numeric value
- `unit` - one of `"gbp_bn"`, `"pct"`, `"pct_pts"`, `"index"`,
  `"count_k"`, etc.

[`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md)
adds `forecast_date` as a leading column. `get_pension_projections()`
adds `scenario_type` as a trailing column.

#### Migration

| Old column | New column |
|----|----|
| `year`, `fiscal_year` | `period` (with `period_type` to disambiguate) |
| `value_bn`, `psnb_bn`, `psnd_bn`, `tme_bn` | `value` (with `unit = "gbp_bn"`) |
| `pct_gdp` (FSR pension projections) | `value` (with `unit = "pct"`) |
| `scenario` (FSR) | `series` |

`get_psnb()`, `get_psnd()`, `get_expenditure()` now return the standard
long schema and tag rows with `series = "PSNB"`, `"PSND"`, `"TME"`
respectively rather than collapsing the value into a series-named
column.

### CPI Index vs YoY split (the headline fix)

In v0.3.x, calling `get_efo_economy("inflation")` returned CPI Index
values (~135) and CPI YoY growth values (~2.1) in the same `value`
column with no machine-readable distinction between them. v0.4.0 tags
every row with a `metric_type` (`"index"` for index levels, `"yoy_pct"`
for growth rates, `"pct"` for shares, etc.) and a matching `unit`, so
callers can filter or facet on metric type directly.

This is the v0.4.0 fix for the bug Ben Northcott raised on 2026-04-29:
“If I pull e.g. the CPI forecast the index value and the YoY growth rate
appear in the same ‘value’ column. Probably an additional column in long
format indicating YoY or Index would be useful.”

### New helpers

- `classify_metric_type()` (internal): heuristic classifier for series
  names. Returns `"index"`, `"yoy_pct"`, `"pct"`, `"pct_pts"`, or
  `"level"`. Used by every parser to populate `metric_type` from raw
  source labels.
- `default_unit_for_metric()` (internal): maps a `metric_type` to its
  default `unit`. For `"level"` returns `NA` (caller must supply since a
  level can be `gbp_bn`, `count_mn`, etc.).
- `obr_long()` (internal): canonical constructor for the v0.4.0 schema.
  All parsers use this to build their tidy long output.

### Constants

- `OBR_PERIOD_TYPES`, `OBR_METRIC_TYPES`, `OBR_UNITS`: controlled
  vocabularies for the schema metadata columns. Internal but documented
  in the package source.

### New: workflow helpers

- `obr_compare_vintages(vintage_a, vintage_b, what)` joins the same EFO
  table from two vintages on the standard schema and returns a tidy diff
  with `value_a`, `value_b`, and `revision = value_b - value_a`.
  Supports `what = "fiscal"` (default), `"inflation"`, `"labour"`, or
  `"output_gap"`.
- `obr_actual_vs_forecast(series)` joins the long-format Historical
  Forecasts Database against PFD outturn for the same series, returning
  one row per (forecast vintage, fiscal year) with the realised forecast
  error. Supports `series = "PSNB"`, `"PSND"`, or `"expenditure"`.

Both helpers feed naturally into the kind of forecast-evaluation tables
the OBR’s own Forecast Evaluation Report uses.

### New: vignette

- [`vignette("efo-forecasts")`](https://charlescoverdale.github.io/obr/articles/efo-forecasts.md)
  covers the v0.4.0 schema: how to read the Index vs YoY split, how to
  combine EFO with PFD outturn via the shared schema, and how to compare
  two vintages. The existing `vignette("vintages")` is updated for the
  renamed `period` column.

## obr 0.3.0

### New: provenance metadata on every returned object

- All data-returning functions now return an `obr_tbl` object: a
  `data.frame` with attached provenance recording the source URL, OBR
  publication code (“PFD”, “HFD”, “EFO”, “WTR”, “FSR”), publication
  vintage (e.g. “March 2026”), retrieval timestamp, file MD5
  fingerprint, and `obr` package version. This lets users audit which
  OBR publication produced any number, and reproduce analyses across new
  package or OBR releases.
- Print method shows a provenance header before the data.
- [`summary()`](https://rdrr.io/r/base/summary.html) returns the full
  provenance card.
- New helper `obr_provenance()` extracts the metadata as a list.
- Subsetting with `[` preserves the class and attributes;
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) strips
  them.

### New: vintage layer for reproducible analysis

- `obr_efo_vintages()` returns a structured table of every EFO published
  since the OBR was created in June 2010, with publication dates and URL
  slugs.
- `obr_as_of(date)` returns the EFO that was current on a given calendar
  date. Useful for reproducing analyses as they would have looked at a
  given point in time.
- `obr_pin(vintage)` sets a session-wide EFO vintage that flows into
  `get_efo_fiscal()` and `get_efo_economy()`. `obr_unpin()` clears it
  and `obr_pinned()` returns the current pin.
- `get_efo_fiscal()` and `get_efo_economy()` now accept a `vintage =`
  argument that overrides any pin and downloads the file for that
  specific EFO. Cached files are vintage-tagged so different vintages do
  not overwrite each other.

### New: Policy Measures Database

- [`get_policy_measures()`](https://charlescoverdale.github.io/obr/reference/get_policy_measures.md)
  provides programmatic access to the OBR’s Policy Measures Database,
  with one row per fiscal-event-scored measure since 1970 (tax) or 2010
  (spending). Columns include the fiscal event, plain- English
  description, Treasury head, fiscal year, and Exchequer effect in GBP
  million.
- Supports filters: `type` (“tax”, “spending”, or both), `search` (regex
  on description / head, case-insensitive), `since` (fiscal-year
  cut-off).
- `policy_measures_summary()` aggregates the long format to net
  Exchequer effect by event and fiscal year.
- This is the only programmatic access to the PMD: the OBR otherwise
  distributes it as a single Excel workbook with non-standard layout.

### New: fiscal rules reference

- `obr_fiscal_rules()` returns a structured table of the three numerical
  rules in the current Charter for Budget Responsibility (Autumn 2024,
  updated Autumn 2025): the stability rule (current budget surplus), the
  investment rule (PSNFL/GDP falling), and the welfare cap. The metric,
  pass direction, target-year mechanics, and source Charter / Act are
  shipped as data. Numerical headroom is *not* shipped as a constant
  because it changes at every fiscal event; users should derive it from
  current EFO output via \[get_efo_fiscal()\] or read the EFO press
  release.

### New: Forecast Revisions Database and forecast panel

- `get_forecast_revisions()` provides programmatic access to the OBR’s
  Forecast Revisions Database, which decomposes each EFO-to-EFO change
  in the headline PSNB forecast into policy, classifications and
  one-offs, and underlying (economic determinants) components. Available
  in both GBP billion and per cent of GDP.
- `obr_forecast_panel()` pivots the long-format Historical Forecasts
  Database to a wide real-time panel: rows are forecast vintages,
  columns are fiscal years, cells are forecast values. Mirrors how the
  OBR’s own Forecast Evaluation Report lays out forecast performance and
  lets users read the h-step-ahead forecast for any vintage off the
  diagonal.

### Breaking-ish changes

- No public API was renamed or removed. All existing exports keep their
  signatures and return columns; the only difference is that returned
  frames now carry the `obr_tbl` class and provenance attributes.

### URL resolution and reliability

- The Historical Forecasts Database URL is now resolved dynamically
  across recent fiscal events (previously hardcoded to March 2025).
- When dynamic URL resolution falls through to the hardcoded fallback
  for any publication (EFO, WTR, FSR, HFD), the package now emits an
  explicit
  [`cli::cli_warn()`](https://cli.r-lib.org/reference/cli_abort.html)
  instead of failing silently. The returned data frame records
  `source = "fallback"` so callers can detect this state.
- Excel sheet-name lookup now tolerates encoding changes via a regex
  fallback. Series whose primary sheet name uses a non-ASCII Pound
  symbol (PSNB, receipts, expenditure) fall back to a letter-only
  pattern if the literal name is missing.
- `obr_resolve_url()` now uses HEAD requests for faster candidate
  probing and captures the redirect target so the Public Finances
  Databank vintage can be recovered from the stable slug.

### Parser robustness

- `parse_efo_output_gap()` (sheet 1.14) now scans for the value column
  with the most aligned numeric entries instead of hardcoding column 3.
- `parse_pension_projections()` (FSR sheet C1.2) now detects sections
  via fuzzy matching on “demographic” and “triple lock” rather than
  exact strings.
- Receipts column footnote stripping now only removes 1-2 trailing
  digits when preceded by a letter, period, or whitespace, so series
  legitimately ending in digits are not corrupted.

### Documentation

- Em-dashes removed from roxygen titles to avoid encoding issues on
  Windows.
- [`match.arg()`](https://rdrr.io/r/base/match.arg.html) is now used for
  `series` and `measure` arguments.
- `inst/CITATION` reads the version from `DESCRIPTION` so it stays in
  sync.

## obr 0.2.5

CRAN release: 2026-04-14

- EFO, Welfare Trends Report, and Fiscal Sustainability Report download
  URLs are now resolved dynamically, trying recent publication dates in
  reverse chronological order. This prevents functions from breaking
  when OBR publishes new editions. Hardcoded URLs are retained as
  fallbacks.

## obr 0.2.4

CRAN release: 2026-03-17

- Removed non-existent pkgdown URL from DESCRIPTION.

## obr 0.2.3

- Examples now cache to
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html) instead of the
  user’s home directory, fixing CRAN policy compliance for `\donttest`
  examples.
- Cache directory is now configurable via
  `options(obr.cache_dir = ...)`.

## obr 0.2.2

CRAN release: 2026-03-12

- Fix README URLs flagged by CRAN incoming checks (301 redirects).
- Add “Databank” to WORDLIST.

## obr 0.2.1

- Update WORDLIST with domain-specific terms (EFO, FSR, WTR, CPIH, etc.)

## obr 0.2.0

### New datasets

#### Economic and Fiscal Outlook (EFO)

- `get_efo_fiscal()` for five-year fiscal projections (net borrowing
  components) from the latest Budget
- `get_efo_economy(measure)` for quarterly economic projections:
  `"inflation"` (CPI, CPIH, RPI, RPIX), `"labour"` (employment,
  unemployment, participation), or `"output_gap"`
- `list_efo_economy_measures()` lists available economy measures

#### Welfare Trends Report (WTR)

- `get_welfare_spending()` returns working-age welfare spending split by
  incapacity and non-incapacity (% of GDP, from 1978-79)
- `get_incapacity_spending()` returns incapacity benefits spending by
  benefit type (ESA, IB, Invalidity Benefit, Sickness Benefit, SDA) as %
  of GDP
- `get_incapacity_caseloads()` returns combined incapacity benefit
  caseloads and prevalence since 2008-09

#### Fiscal Risks and Sustainability Report (FSR)

- `get_pension_projections()` returns 50-year state pension spending
  projections (% of GDP) under alternative demographic and triple-lock
  scenarios

## obr 0.1.0

- Initial release
- `get_psnb()`, `get_psnd()`, `get_expenditure()`,
  [`get_receipts()`](https://charlescoverdale.github.io/obr/reference/get_receipts.md)
  for Public Finances Databank aggregates
- [`get_public_finances()`](https://charlescoverdale.github.io/obr/reference/get_public_finances.md)
  for all Databank series in tidy long format
- [`get_forecasts()`](https://charlescoverdale.github.io/obr/reference/get_forecasts.md)
  and
  [`list_forecast_series()`](https://charlescoverdale.github.io/obr/reference/list_forecast_series.md)
  for Historical Official Forecasts Database
- [`clear_cache()`](https://charlescoverdale.github.io/obr/reference/clear_cache.md)
  to remove locally cached files
- Data sourced from the OBR Public Finances Databank and Historical
  Official Forecasts Database
