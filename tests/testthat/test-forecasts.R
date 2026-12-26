# The Historical Official Forecasts Database.

hfd_address <- "download/historical-official-forecasts-database-october-2026/"
hfd_book <- function(outturn = c(1, 2, 3, 4, 5, 6, NA, NA)) {
  years <- paste0(2019:2026, "-", 20:27)
  row <- function(label, from, values) {
    c(label, rep(NA, from - 1L), values, rep(NA, 8L - from + 1L - length(values)))
  }
  workbook(stats::setNames(list(sheet_of(
    c("PSNB", "Public sector net borrowing (\u00a3 billion)"),
    c("Back to contents", years),
    row("March 2019", 1, c(10, 11, 12, 13, 14)),
    row("October 2021**", 3, c(20, 21, 22, 23, 24)),
    row("March-20241", 5, c(30, 31, 32, 33)),
    c(NA),
    c("Outturn data*", outturn),
    c("*as available at last forecast"),
    row("Memo: restated March 2019 forecast", 1, c(99, 99))
  )), "\u00a3PSNB"))
}

test_that("the list of series works offline", {
  s <- list_forecast_series()
  expect_named(s, c("series", "sheet", "description"))
  expect_equal(s$series, names(FORECAST_SERIES))
  expect_error(get_forecasts("NOT_A_SERIES"), "should be one of")
})

test_that("forecasts are read, footnotes and all, without the memo rows", {
  local_obr(stats::setNames(list(hfd_book()), hfd_address), page = hfd_address)
  x <- quiet(get_forecasts("PSNB"))
  expect_named(x, c("forecast_date", long_cols[1:3], "metric_type", "value", "unit"))
  expect_equal(unique(x$forecast_date), c("March 2019", "October 2021", "March 2024"))
  expect_equal(nrow(x), 14L)
  expect_equal(value_of(x, forecast_date = "March 2024", period = "2024-25"), 31)
  expect_equal(obr_provenance(x)$vintage, "October 2026")
})

test_that("a repeated outturn year is reported", {
  repeated <- hfd_book(outturn = c(1, 2, 3, 4, 5, 149.8, 149.8, NA))
  local_obr(stats::setNames(list(repeated), hfd_address), page = hfd_address)
  expect_warning(quiet(get_forecasts("PSNB")), "2025-26 the same value as 2024-25",
                 class = "obr_repeated_outturn")
})

test_that("the wide panel has one row per forecast and one column per year", {
  local_obr(stats::setNames(list(hfd_book()), hfd_address), page = hfd_address)
  p <- quiet(obr_forecast_panel("PSNB"))
  expect_equal(p$forecast_date, c("March 2019", "October 2021", "March 2024"))
  expect_equal(names(p)[-1], paste0(2019:2026, "-", 20:27))
  expect_equal(p[["2023-24"]], c(14, 22, 30))
  expect_true(is.na(p[["2019-20"]][3]))
  expect_equal(obr_provenance(p)$publication, "HFD")
})

test_that("forecast dates sort, with Spring and Autumn as March and November", {
  d <- c("November 2010", "Spring 2011", "March 2010", "Autumn 2009")
  expect_equal(d[order(forecast_date_to_index(d))],
               c("Autumn 2009", "March 2010", "November 2010", "Spring 2011"))
  expect_true(all(is.na(forecast_date_to_index(c("not a date", "Foo 2024", NA)))))
})

test_that("the duplicated July 1996 row is relabelled", {
  dates <- c("June 1995", "November 1995", "July 1996", "November 1996",
             "July 1996", "March 1998")
  fixed <- hfd_fix_forecast_dates(dates)
  expect_equal(fixed[5], "July 1997")
  expect_equal(fixed[-5], dates[-5])
  right <- c("July 1996", "November 1996", "July 1997")
  expect_equal(hfd_fix_forecast_dates(right), right)
})

test_that("every series has the published values", {
  local_live()
  get <- function(s) suppressWarnings(quiet(get_forecasts(s)))
  # Borrowing forecasts of the March 2020 Budget and of March 2026
  psnb <- get("PSNB")
  expect_equal(value_of(psnb, forecast_date = "March 2020", period = "2020-21"), 54.8, tolerance = 1e-3)
  expect_equal(value_of(psnb, forecast_date = "March 2026", period = "2029-30"), 63.4, tolerance = 1e-3)
  for (s in names(FORECAST_SERIES)) {
    x <- get(s)
    expect_true(all(x$period_type == if (s %in% c("real_GDP", "CPI")) "calendar_year" else "fiscal_year"), info = s)
    expect_equal(anyDuplicated(x[c("forecast_date", "period")]), 0L, info = s)
    expect_false(anyNA(x$unit), info = s)
  }
  # GDP is a level in GBP billion, not a growth rate
  gdp <- get("GDP")
  expect_gt(value_of(gdp, forecast_date = "March 2026", period = "2026-27"), 3000)
  # Shares of GDP follow from the levels
  pct <- get("PSNB_pct")
  at <- list(forecast_date = "March 2024", period = "2024-25")
  share <- 100 * do.call(value_of, c(list(psnb), at)) / do.call(value_of, c(list(gdp), at))
  expect_equal(do.call(value_of, c(list(pct), at)), share, tolerance = 0.01)
})
