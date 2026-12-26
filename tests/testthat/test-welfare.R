# The October 2024 Welfare Trends Report.

wtr_address <- "download/welfare-trends-report-october-2024-charts-and-tables/"
years5 <- c("2019-20", "2020-21", "2021-22", "2022-23", "2023-24")
wtr_book <- function(title = "Chart 1.1: Incapacity benefits spending as a share of GDP") {
  workbook(list(
    C1.1 = sheet_of("Back to contents", c(NA, title), c(NA), c(NA, NA, years5),
                    c(NA, "Sickness benefit", 0.1, 0.2, 0.3, 0.4, 0.5),
                    c(NA, "Incapacity benefits (total)", 1, 2, 3, 4, 5)),
    C1.3 = sheet_of("Back to contents", c(NA, "Chart 1.3: Working-age spending"), c(NA),
                    c(NA, NA, years5), c(NA, "Working-age non-incapacity spending", 3:7)),
    C3.1 = sheet_of("Back to contents", c(NA, "Chart 3.1: Combined incapacity benefits caseload"),
                    c(NA), c(NA, NA, years5), c(NA, "Claimants", 2257, 2396, 2544, 2744, 2930),
                    c(NA, "Share of working age population", 5.4, 5.7, 6, 6.4, 6.8))
  ))
}

test_that("each chart is read with its unit", {
  local_obr(stats::setNames(list(wtr_book()), wtr_address))
  s <- quiet(get_incapacity_spending())
  expect_named(s, long_cols)
  expect_true(all(s$unit == "pct" & s$metric_type == "pct" & s$period_type == "fiscal_year"))
  expect_equal(value_of(s, series = "Sickness benefit", period = "2021-22"), 0.3)
  expect_equal(nrow(quiet(get_welfare_spending())), 5L)
  n <- quiet(get_incapacity_caseloads())
  expect_equal(unique(n$unit[n$series == "Claimants"]), "count_k")
  expect_equal(unique(n$unit[n$series != "Claimants"]), "pct")
  expect_equal(obr_provenance(n)$vintage, "October 2024")
  expect_equal(obr_provenance(n)$publication, "WTR")
})

test_that("a sheet with a different chart is refused", {
  local_obr(stats::setNames(list(wtr_book("Chart 1.1: Fraud and error rate")), wtr_address))
  expect_error(quiet(get_incapacity_spending()), "does not hold the expected chart")
})

test_that("the report's own totals hold", {
  local_live()
  s <- as.data.frame(quiet(get_incapacity_spending()))
  total <- grepl("total", s$series)
  parts <- tapply(s$value[!total], s$period[!total], sum)
  expect_equal(unname(c(parts[s$period[total]])), s$value[total], tolerance = 1e-9)
  expect_equal(range(s$period), c("1978-79", "2028-29"))
  w <- quiet(get_welfare_spending())
  expect_equal(value_of(w, series = "Working-age incapacity benefits spending"),
               s$value[total], tolerance = 1e-9)
  expect_equal(value_of(quiet(get_incapacity_caseloads()), series = "Claimants", period = "2023-24"), 2930)
})
