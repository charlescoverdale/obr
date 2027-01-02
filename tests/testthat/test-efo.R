# The detailed forecast tables, on extracts of three editions.

test_that("the borrowing table has the published values and adds up", {
  with_obr({
    x <- get_efo_table("6.5")
    v <- function(s) pick(x, series = s)
    # GBP 73.8bn of borrowing in 2029-30, in the October 2026 EFO
    expect_equal(round(pick(x, series = "Net borrowing", period = "2029-30"), 1), 73.8)
    deficit <- v("Current expenditure") + pick(x, series = "Depreciation") - v("Current receipts")
    expect_equal(v("Net borrowing"), deficit + v("Net investment"), tolerance = 1e-4)
    expect_equal(x$heading[1], "Current budget")
    expect_true(all(x$unit == "gbp_bn"))
  })
})

test_that("headroom is the published figure whichever sign the OBR uses", {
  with_obr({
    now <- obr_headroom(target_year = "2029-30")
    expect_equal(round(now$value[now$is_target_year], 1), 14.5)
    # The November 2025 table shows a surplus, the October 2026 one a deficit
    before <- obr_headroom("November 2025", target_year = "2029-30")
    expect_equal(round(before$value[before$is_target_year], 1), 21.7)
    expect_equal(attr(before, "source")$vintage, "November 2025")
    expect_named(before, c("period", "period_type", "series", "metric_type", "value", "unit", "is_target_year"))
    expect_error(obr_headroom(target_year = "2040-41"), "must be a year in the October 2026 forecast")
    for (bad in list("2029", 2029, "2029-31", c("2029-30", "2030-31"))) {
      expect_error(obr_headroom(target_year = bad), "`target_year` must be one fiscal year")
    }
  })
})

test_that("rows with the same name are told apart, and the parts add up", {
  with_obr({
    spending <- get_efo_table("6.1")
    expect_equal(anyDuplicated(spending[c("period", "series", "heading")]), 0L)
    expect_gt(length(unique(pick(spending, series = "Consumption", column = "heading"))), 1L)

    x <- as.data.frame(get_efo_table("6.4"))
    whole <- x$sub_sector == "Public sector"
    row   <- paste(x$heading, x$series)
    parts <- tapply(x$value[!whole], row[!whole], sum)
    expect_equal(as.vector(parts[row[whole]]), x$value[whole], tolerance = 1e-6)
  })
})

test_that("CPI as a rate agrees with CPI as an index", {
  with_obr({
    x <- get_efo_table("1.7")
    expect_true(all(x$period_type == "quarter"))
    rate  <- x[x$series == "CPI" & x$metric_type == "yoy_pct", ]
    index <- x[x$series == "CPI" & x$metric_type == "index", ]
    # ONS: 10.7 per cent in the last quarter of 2022
    expect_equal(round(pick(rate, period = "2022Q4"), 1), 10.7)
    i <- stats::setNames(index$value, index$period)
    expect_equal(100 * unname(i[5:16] / i[1:12] - 1), rate$value[5:16], tolerance = 5e-3)
    year <- get_efo_table("1.7", period_type = "calendar_year")
    expect_equal(unique(year$period), as.character(2021:2024))
    expect_equal(sort(unique(get_efo_table("1.7", period_type = "all")$period_type)),
                 c("calendar_year", "fiscal_year", "quarter"))
  })
})

test_that("growth in Table 1.15 is labelled by what it is measured on", {
  d <- data.frame(period = c("2025Q2", "2025", "2025Q2"), period_type = c("quarter", "calendar_year", "quarter"),
                  metric_type = c("yoy_pct", "yoy_pct", "level"), value = c(0.43, 1.7, 2700))
  expect_equal(fix_stated_units(d, "1.15", "March 2024")$metric_type, c("qoq_pct", "yoy_pct", "level"))
  expect_equal(fix_stated_units(d, "1.15", "October 2024"), d)
  expect_equal(fix_stated_units(d, "1.7", "March 2024"), d)
})

test_that("a table is found by its title when the OBR has renumbered it", {
  with_obr({
    # Table 1.20 is 1.21 in October 2024, and 1.20 there is food inflation.
    # The sheet is headed pence but holds pounds.
    x <- get_efo_table("1.20", vintage = "October 2024")
    expect_equal(pick(x, period = "2024Q4"), 83.6)
    expect_equal(unique(x$unit), "gbp_per_mwh")
    expect_error(get_efo_table("1.6", vintage = "October 2024"), "does not have table 1.6")
  })
})

test_that("a mistyped year is corrected, a gap is not, and a pointer is an error", {
  with_obr(expect_equal(unique(get_efo_table("1.18")$period), paste0(2025:2031, "-", 26:32)))
  expect_message(p <- read_periods(c("2024", "2025", "2026", "2027", "2029", "2028")), "2029")
  expect_equal(p$period, as.character(2024:2029))
  gap <- c("2020", "2021", "2022", "2023", "2030")
  expect_equal(read_periods(gap)$period, gap)
  with_obr(expect_error(get_efo_table("6.11"), "has no numbers in the October 2026 edition"))
})

test_that("footnote marks go and real digits stay", {
  expect_equal(strip_footnotes(c("Gross investment1", "borrowers1,2", "borrowers3, 4", "BoE3 (b)", "Income tax 2")),
               c("Gross investment", "borrowers", "borrowers", "BoE (b)", "Income tax"))
  same <- c("2008Q1", "2024", "Jan 1987=100", "Employment (16+)", "CO2")
  expect_equal(strip_footnotes(same), same)
  expect_equal(as_periods(c("2024 Q1", "Q1 2024", "2024/25", "1999-00", "2028-292", "2028-30", NA))$period,
               c("2024Q1", "2024Q1", "2024-25", "1999-00", "2028-29", NA, NA))
})

test_that("a unit that nothing states stays unknown", {
  meta <- list(table_id = "x", default_metric_type = NA_character_, default_unit = NA_character_)
  expect_equal(series_unit(meta, "CPI", "Year-on-year growth"), c("yoy_pct", "pct"))
  expect_equal(series_unit(meta, "CPI", "Index (2015=100)"), c("index", "index"))
  expect_equal(series_unit(meta, "Employment (16+, millions)"), c("level", "count_mn"))
  expect_true(all(is.na(series_unit(meta, "Mystery series"))))
})

test_that("rows that cannot be told apart raise a warning", {
  d <- obr_long(c("2025-26", "2025-26"), "fiscal_year", "A", c(1, 2), c("level", "gbp_bn"))
  expect_warning(warn_repeated_rows(d, "table X"), "more than one row")
})

test_that("bad arguments stop with a clear message, before any download", {
  with_obr({
    for (bad in list("99.99", 6.5, NULL, c("6.5", "1.7"), NA_character_)) {
      expect_error(get_efo_table(bad), "`table_id` must be")
    }
    for (bad in list("2024", "october 2024", "Banana 2024", c("March 2025", "March 2026"), 2024, NA)) {
      expect_error(get_efo_table("6.5", vintage = bad), "`vintage` must be the month and year")
      expect_error(obr_headroom(bad), "`vintage` must be the month and year")
    }
    expect_error(get_efo_table("6.5", vintage = "November 2023"), "\"March 2024\" or later")
    expect_error(get_efo_table("1.7", vintage = "March 2019"), "\"March 2020\" or later")
    expect_error(get_efo_table("6.5", period_type = "month"), "`period_type` must be one of")
    expect_error(get_efo_table("6.5", refresh = "yes"), "`refresh` must be")
    expect_length(asked$for_, 0L)
    expect_error(get_efo_table("6.5", period_type = "quarter"), "has no \"quarter\" rows")
  })
  expect_equal(anyDuplicated(obr_efo_catalogue()$table_id), 0L)
})

test_that("figures without a period are left out with a warning", {
  meta <- efo_catalogue_table()
  meta <- meta[meta$table_id == "1.12", ]
  title <- "1.12 Household disposable income (GBP billion)"
  down <- rbind(c(title, NA, NA), c(NA, "Wages", "Total"),
                c("2023", "10", "20"), c("2024", "11", "21"), c(NA, "12", "22"), c(NA, NA, NA),
                c("2023-24", "10", "20"), c("2024-25", "11", "21"), c("Source: ONS", NA, NA))
  # As in the OBR's table of November 2020, whose last calendar year has no label
  expect_warning(x <- read_periods_down(down, meta, title), "row of figures with no period.*\"2024\"")
  expect_equal(unique(x$period), c("2023", "2024", "2023-24", "2024-25"))
  down[5, 1] <- "2025"
  expect_no_warning(x <- read_periods_down(down, meta, title))
  expect_equal(x$value[x$period == "2025"], c(12, 22))

  across <- rbind(c(title, NA, NA, NA), c(NA, "2023-24", "2024-25", NA),
                  c("Wages", "10", "11", "12"), c("Total", "20", "21", "22"))
  expect_warning(x <- read_periods_across(across, meta, title), "column of figures with no period.*\"2024-25\"")
  expect_equal(x$value, c(10, 11, 20, 21))
  across[2, 4] <- "Change"
  expect_no_warning(read_periods_across(across, meta, title))
})
