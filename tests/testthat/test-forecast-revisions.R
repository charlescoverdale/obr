# The Forecast Revisions Database.

frd_address <- "download/forecast-revisions-database-october-2026/"
frd_book <- function(policy = c("-1", "-2"), total = "12") {
  years <- c("2019-20", "2020-21", "2021-22", "2022-23", "2023-24")
  body <- sheet_of(
    c("Revisions to headline Public Sector Net Borrowing forecasts"),
    c(NA, years, NA, "Total over last 5 years"),
    c("October 2018", NA, total, "13"),
    c("of which policy", NA, "-3", "-3"),
    c("of which receipts policy", NA, policy[1], "-1"),
    c("of which spending policy", NA, policy[2], "-2"),
    c("of which classification", NA, "5", "6"),
    c("of which underlying", NA, "10", "10"),
    c("of which receipts", NA, "4", "4"),
    c("of which debt interest spending", NA, "5", "5"),
    c("of which non-interest spending", NA, "1", "1"),
    c(NA),
    c("March 2019 restated", 0, 0, 0),
    c("of which:", 0, 0, 0),
    c("Classifications and one-offs"),
    c(NA),
    c("FSR+SEU 2020", NA, "300", "80"),
    c("of which:"),
    c("Policy", NA, "190", "10", "7"),
    c("of which: receipts", NA, "50", "4", "3"),
    c("of which: spending", NA, "140", "6", "4"),
    c("Classifications and one-offs", NA, "0", "0"),
    c("Underlying2", NA, "110", "70"),
    c("of which: receipts", NA, "100", "60"),
    c(NA),
    c("*Note: These revisions reflect changes."))
  workbook(stats::setNames(list(body, body),
                           c("Revisions (\u00a3 billion)", "Revisions (Per cent of GDP)")))
}

test_that("both layouts give the same components, with their parents", {
  local_obr(stats::setNames(list(frd_book()), frd_address), page = frd_address)
  x <- quiet(get_forecast_revisions())
  expect_named(x, c("forecast_date", "component", "parent", "fiscal_year", "value"))
  expect_equal(unique(x$forecast_date), c("October 2018", "July 2020"))
  expect_setequal(x$component, c("Total", "Policy", "Classifications and one-offs", "Underlying",
                                 "of which: receipts", "of which: spending",
                                 "of which: debt interest", "of which: non-interest spending"))
  at <- function(...) value_of(x, fiscal_year = "2020-21", ...)
  expect_equal(at(forecast_date = "October 2018", component = "of which: receipts", parent = "Policy"), -1)
  expect_equal(at(forecast_date = "October 2018", component = "of which: receipts", parent = "Underlying"), 4)
  expect_equal(at(forecast_date = "July 2020", component = "Underlying"), 110)
  expect_equal(anyDuplicated(x[1:4]), 0L)
})

test_that("a total that is not the sum of its components is reported", {
  local_obr(stats::setNames(list(frd_book(total = "20")), frd_address), page = frd_address)
  expect_warning(x <- quiet(get_forecast_revisions("pct_gdp")), "October 2018")
  expect_equal(value_of(x, forecast_date = "October 2018", component = "Total")[1], 20)
})

test_that("parts that were never filled in are left out", {
  book <- frd_book(policy = c("0", "0"))
  local_obr(stats::setNames(list(book), frd_address), page = frd_address)
  x <- quiet(get_forecast_revisions())
  # Only the first year is zero here, so the parts stay
  expect_equal(sum(x$parent %in% "Policy" & x$forecast_date == "October 2018"), 4L)
  y <- as.data.frame(x)
  y$value[y$parent %in% "Policy" & y$forecast_date == "October 2018"] <- 0
  expect_message(z <- check_revisions(y, "gbp_bn"), "October 2018 policy")
  expect_equal(sum(z$parent %in% "Policy" & z$forecast_date == "October 2018"), 0L)
  expect_error(get_forecast_revisions("kgs"), "should be one of")
})

test_that("an unknown row is reported, not filed somewhere", {
  path <- workbook(list("Revisions (Per cent of GDP)" = sheet_of(
    c(NA, paste0(2019:2023, "-", 20:24)), c("March 2030", 1), c("Policy", 1),
    c("Something new", 1))))
  expect_warning(read_revisions(path, "pct_gdp"), "Something new")
})

test_that("a revision is the change between two forecasts", {
  local_live()
  rev <- quiet(get_forecast_revisions())
  psnb <- suppressWarnings(quiet(get_forecasts("PSNB")))
  for (e in list(c("March 2025", "November 2025"), c("November 2023", "March 2024"),
                 c("March 2017", "November 2017"))) {
    before <- psnb[psnb$forecast_date == e[1], ]
    after  <- psnb[psnb$forecast_date == e[2], ]
    total  <- rev[rev$forecast_date == e[2] & rev$component == "Total", ]
    i <- match(total$fiscal_year, before$period)
    j <- match(total$fiscal_year, after$period)
    expect_gte(sum(!is.na(i + j)), 5L)
    expect_equal(total$value, after$value[j] - before$value[i], tolerance = 1e-6, info = e[2])
  }
  # Policy is the sum of its two parts
  pol <- rev[rev$forecast_date == "October 2026" & rev$fiscal_year == "2029-30", ]
  expect_equal(value_of(pol, component = "Policy"), sum(pol$value[pol$parent %in% "Policy"]),
               tolerance = 1e-6)
})
