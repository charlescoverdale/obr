# Comparing editions, and forecasts with outturn.

fiscal_book <- function(nb, balance = "Current budget deficit", extra = NULL) {
  rows <- c(list("6.5 Components of net borrowing", c(NA, "\u00a3 billion"),
                 c(NA, "2025-26", "2026-27"),
                 c("Current Budget"),
                 c("Current receipts", 1200, 1300),
                 c(balance, 40, 30)),
            if (length(extra)) list(extra),
            list(c("Net borrowing", nb)))
  workbook(list("6.5" = do.call(sheet_of, rows)))
}
two_editions <- function(a, b, env = parent.frame()) {
  at <- function(v) sub("^https://obr.uk/", "", efo_address(v, "aggregates"))
  local_obr(stats::setNames(list(a, b), at(c("March 2026", "October 2026"))), env = env)
}

test_that("rows are matched one to one and the revision is b less a", {
  two_editions(fiscal_book(c(133, 115)), fiscal_book(c(131, 133)))
  x <- quiet(obr_compare_vintages("March 2026", "October 2026"))
  expect_named(x, c("period", "period_type", "series", "metric_type", "unit", "heading",
                    "value_a", "value_b", "revision"))
  expect_equal(nrow(x), 6L)
  expect_equal(value_of(x, series = "Net borrowing", column = "revision"), c(-2, 18))
  expect_match(obr_provenance(x)$notes, "value_a is March 2026")
  expect_equal(obr_provenance(x)$vintage, "October 2026")
})

test_that("series in only one edition are named", {
  two_editions(fiscal_book(c(133, 115), balance = "Surplus on current budget"),
               fiscal_book(c(131, 133), extra = c("Depreciation", 80, 90)))
  quiet(expect_message(x <- obr_compare_vintages("March 2026", "October 2026"),
                       "surplus on current budget"))
  expect_setequal(x$series, c("Current receipts", "Net borrowing"))
})

test_that("bad arguments are refused before any download", {
  asked <- local_obr()
  expect_error(obr_compare_vintages("March 2025", "March 2026", what = "99.99"), "Unknown .*what")
  expect_error(obr_compare_vintages("March 2025", "March 2026", what = 6.5), "single character")
  expect_error(obr_compare_vintages("March 2025", "Banana 2026"), "Unknown EFO vintage")
  expect_error(obr_actual_vs_forecast("CPI"), "should be one of")
  expect_length(asked(), 0L)
})

test_that("a fiscal year starts in April", {
  at <- function(d) fiscal_start(forecast_date_to_index(d))
  expect_equal(at(c("March 2024", "April 2024", "October 2024", "January 2025", "December 2024")),
               c(2023, 2024, 2024, 2024, 2024))
})

test_that("a forecast compared with itself has no revision", {
  local_live()
  for (w in c("fiscal", "inflation", "labour", "output_gap", "6.13")) {
    x <- quiet(obr_compare_vintages("October 2026", "October 2026", what = w))
    expect_gt(nrow(x), 0L)
    expect_true(all(x$revision == 0), info = w)
  }
})

test_that("revisions equal those in the Forecast Revisions Database", {
  local_live()
  x <- quiet(obr_compare_vintages("March 2026", "October 2026"))
  rev <- quiet(get_forecast_revisions())
  rev <- rev[rev$forecast_date == "October 2026" & rev$component == "Total", ]
  nb <- x[x$series == "Net borrowing", ]
  i <- match(nb$period, rev$fiscal_year)
  expect_gte(sum(!is.na(i)), 5L)
  expect_equal(nb$revision, rev$value[i], tolerance = 1e-6)
})

test_that("forecast errors use outturn only, in the forecast's own unit", {
  local_live()
  bank <- as.data.frame(quiet(get_public_finances()))
  last <- max(bank$period[!bank$is_forecast])
  x <- as.data.frame(quiet(obr_actual_vs_forecast("PSNB")))
  expect_true(all(x$period <= last) && all(x$horizon >= 0L))
  expect_equal(x$error, x$value_forecast - x$value_actual)
  y <- x$period == "2020-21" & x$forecast_date == "March 2020"
  expect_equal(x$value_forecast[y], 54.8, tolerance = 1e-3)
  expect_equal(x$horizon[y], 1L)
  expect_equal(x$value_actual[y],
               value_of(bank, series = "Public sector net borrowing", period = "2020-21"))
  # Debt is compared as a share of GDP, not with its GBP billion level
  d <- quiet(obr_actual_vs_forecast("PSND"))
  expect_true(all(d$unit == "pct") && all(d$value_actual < 150))
  expect_equal(obr_provenance(d)$publication, "HFD")
  expect_match(obr_provenance(d)$notes, "Outturn from the")
})
