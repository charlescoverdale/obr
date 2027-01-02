# The Historical Official Forecasts Database, on the borrowing sheet of the
# October 2026 edition.

test_that("forecasts are the published ones", {
  with_obr({
    expect_warning(x <- get_forecasts("PSNB"), "2025-26 the same value as 2024-25")
    # The forecasts of Budget 2020, of March 2026 and of October 2026
    expect_equal(round(pick(x, forecast_date = "March 2020", period = "2020-21"), 1), 54.8)
    expect_equal(round(pick(x, forecast_date = "March 2026", period = "2029-30"), 1), 63.4)
    expect_equal(round(pick(x, forecast_date = "October 2026", period = "2029-30"), 1), 73.8)
    # The July 1997 Budget has the wrong year in the file, some rows have
    # footnotes, and memo rows are not forecasts
    dates <- unique(x$forecast_date)
    expect_equal(dates[45:47], c("November 1996", "July 1997", "November 1997"))
    expect_true(all(c("October 2018", "December 2012") %in% dates))
    expect_length(dates, 106L)
    expect_equal(anyDuplicated(x[c("forecast_date", "period")]), 0L)
    expect_equal(attr(x, "source")$vintage, "October 2026")

    # The way the help gives to put the years in columns
    p <- stats::reshape(as.data.frame(x)[c("forecast_date", "period", "value")], idvar = "forecast_date",
                        timevar = "period", direction = "wide")
    names(p) <- sub("^value[.]", "", names(p))
    expect_equal(p$forecast_date, dates)
    expect_equal(sum(!is.na(p[-1])), nrow(x))
    expect_equal(p[["2029-30"]][p$forecast_date == "March 2026"],
                 pick(x, forecast_date = "March 2026", period = "2029-30"))
  })
})

test_that("shares of GDP taken from an earlier forecast are missing, with a warning", {
  file <- data.frame(forecast_date = c("March 2008", "November 2008", "November 2008", "November 2000"),
                     period = c("2009-10", "2009-10", "2010-11", "2000-01"), value = c(2.5, 2.9, 6.8, -1.2))
  expect_warning(x <- blank_misplaced_shares(file), "2 years in the forecasts of November 2000 and November 2008")
  expect_equal(x$value, c(2.5, NA, 6.8, NA))
  # Once the OBR has put its file right, the figures stay
  file$value <- c(2.5, 8, 6.8, -0.9)
  expect_no_warning(x <- blank_misplaced_shares(file))
  expect_equal(x, file)
})

test_that("a changed file and bad arguments stop with a clear message", {
  wrong <- stats::setNames(list(workbook("databank.xlsx")), at$forecast)
  with_obr(site = wrong, expect_error(get_forecasts("PSNB"), "no sheet called"))
  expect_null(read_forecast_sheet(matrix(c("Moved", NA, "to", "a page"), 2)))
  for (bad in list("psnb", NULL, 1, c("PSNB", "CPI"), NA_character_, "")) {
    expect_error(get_forecasts(bad), "`series` must be one of")
  }
  expect_true(all(c("PSNB", "GDP", "CPI") %in% list_forecast_series()$series))
})
