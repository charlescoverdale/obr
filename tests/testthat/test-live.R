# Does every function that downloads still work with the OBR's website? Run by
# .github/workflows/live-data.yaml once a week, never on CRAN. Each test checks
# a figure that will not change and that the newest edition is a recent one.

live <- function(code) {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  op <- options(obr.cache_dir = file.path(tempdir(), "obr_live"))
  on.exit(options(op))
  suppressMessages(code)
}

# The OBR publishes a forecast twice a year and updates the databank between
expect_recent <- function(x, months = 9) {
  edition <- attr(x, "source")$vintage
  now <- edition_number(format(Sys.Date(), "%B %Y"))
  expect_gte(edition_number(edition), now - months)
}

test_that("the databank", {
  live({
    x <- get_public_finances()
    expect_recent(x)
    borrowing <- function(year) pick(x, series = "Public sector net borrowing", period = year)
    expect_equal(borrowing("1975-76"), 7.65, tolerance = 0.02)
    expect_lt(borrowing("1948-49"), 0)
    expect_false(anyNA(x$is_forecast))
    this_year <- as.integer(format(Sys.Date(), "%Y"))
    expect_gte(as.integer(substr(max(x$period), 1, 4)), this_year + 3)
    for (s in c("Public sector net debt", "Total managed expenditure")) {
      expect_equal(max(x$period[x$series == s]), max(x$period))
    }
    expect_equal(max(get_receipts()$period), max(x$period))
  })
})

test_that("the forecasts database", {
  live({
    x <- suppressWarnings(get_forecasts("PSNB"))
    expect_recent(x)
    expect_equal(round(pick(x, forecast_date = "March 2020", period = "2020-21"), 1), 54.8)
    for (s in list_forecast_series()$series) expect_gt(nrow(suppressWarnings(get_forecasts(s))), 100)
  })
})

test_that("the policy measures database", {
  live({
    x <- get_policy_measures()
    expect_recent(x)
    first <- pick(x, event = "Budget 2010 #2", fiscal_year = "2010-11", column = "value_mn")
    expect_equal(sum(first), 8075)
  })
})

test_that("the detailed forecast tables", {
  live({
    expect_equal(round(pick(obr_headroom("March 2026"), period = "2029-30"), 1), 23.6)
    expect_recent(obr_headroom())
    tables <- setdiff(obr_efo_catalogue()$table_id, c("6.11", "6.15"))
    for (id in tables) expect_gt(nrow(suppressWarnings(get_efo_table(id))), 0)
    prices <- get_efo_table("1.7")
    expect_equal(round(pick(prices, series = "CPI", metric_type = "yoy_pct", period = "2022Q4"), 1), 10.7)
  })
})
