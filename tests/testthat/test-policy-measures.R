# The Policy Measures Database.

pmd_address <- "download/policy-measures-database/"
pmd_book <- function() {
  head <- c("Event", "Measure description")
  years <- c("2009-10", "2010-11", "2011-12")
  workbook(list(
    "Tax Measures" = sheet_of(
      c(NA, "Tax measures"), c(NA),
      c(NA, head, "Tax head", years),
      c(NA, "Budget 2010", "Raise a (small) duty", "Income tax", "10", "20", "30"),
      c(NA, "Budget 2010", "Raise a (small) duty", "income tax", NA, "1", "2"),
      c(NA, "Budget 2010 #2", "Cut a duty", "Income tax", NA, "-5", "-6"),
      c(NA, "Autumn 2010", "Alcohol duties", "Alcohol duty", NA, NA, "7")),
    "Spending Measures" = sheet_of(
      c(NA, "Spending measures"), c(NA),
      c(NA, head, "Spending head", years[-1]),
      c(NA, "Budget 2010 #2", "Spend more", "PSCE in RDEL", "-100", "-200"),
      c(NA, "A note with no numbers"))
  ))
}

test_that("measures are read and filtered", {
  local_obr(stats::setNames(list(pmd_book()), pmd_address))
  x <- quiet(get_policy_measures())
  expect_named(x, c("type", "event", "measure", "head", "fiscal_year", "value_mn"))
  expect_equal(nrow(x), 10L)
  expect_setequal(x$head, c("Income tax", "Alcohol duty", "PSCE in RDEL"))
  expect_equal(nrow(quiet(get_policy_measures("tax", since = "2011-12"))), 4L)
  expect_equal(quiet(get_policy_measures(search = "ALCOHOL"))$value_mn, 7)
  expect_equal(nrow(quiet(get_policy_measures(search = "\\(small\\)"))), 5L)
  expect_equal(nrow(quiet(get_policy_measures(since = "2040-41"))), 0L)
})

test_that("bad arguments are refused with a clear message", {
  expect_error(get_policy_measures("bananas"), "should be one of")
  expect_error(get_policy_measures(search = c("a", "b")), "single character string")
  expect_error(get_policy_measures(search = "("), "not a valid regular expression")
  expect_error(get_policy_measures(since = "20-21"), "fiscal year such as")
  expect_error(get_policy_measures(since = "2020-22"), "fiscal year such as")
})

test_that("the summary adds up by event, in date order", {
  local_obr(stats::setNames(list(pmd_book()), pmd_address))
  s <- quiet(policy_measures_summary(get_policy_measures()))
  expect_equal(unique(s$event), c("Budget 2010", "Budget 2010 #2", "Autumn 2010"))
  expect_equal(value_of(s, event = "Budget 2010", fiscal_year = "2010-11", column = "value_mn"), 21)
  expect_equal(value_of(s, event = "Budget 2010 #2", type = "spending", column = "value_mn"), c(-100, -200))
  expect_equal(obr_provenance(s)$publication, "PMD")
  none <- quiet(policy_measures_summary(get_policy_measures(since = "2040-41")))
  expect_equal(nrow(none), 0L)
  expect_error(policy_measures_summary(data.frame(x = 1)), "obr_tbl")
})

test_that("events are put in date order", {
  events <- c("Budget 1993", "Budget 1993 #2", "PBR 2000", "Budget 2015", "Budget 2015 #2",
              "Autumn 2015", "Spring Statement 2018", "Budget 2018", "Budget 2020",
              "Spending Review 2020", "Spring Budget 2021", "Autumn Budget 2021",
              "Spring Forecast 2026", "Budget 2026")
  shuffled <- events[c(7, 2, 14, 1, 9, 4, 13, 3, 12, 6, 5, 11, 8, 10)]
  expect_equal(shuffled[order(event_order(shuffled))], events)
})

test_that("sums equal the OBR's own summary sheet", {
  local_live()
  s <- quiet(policy_measures_summary(get_policy_measures()))
  cells <- read_sheet_cells(quiet(measures_source())$path, "Borrowing Summary")
  years <- as_periods(cells[3, ])$period
  rows  <- which(cells[, 3] %in% c("Tax", "Spend", "Spending"))
  cols  <- which(!is.na(years))
  published <- data.frame(
    event = rep(cells[rows, 2], length(cols)),
    type  = rep(ifelse(cells[rows, 3] == "Tax", "tax", "spending"), length(cols)),
    fiscal_year = rep(years[cols], each = length(rows)),
    value = cell_number(as.vector(cells[rows, cols]))
  )
  published <- published[!is.na(published$value) & published$value != 0, ]
  both <- merge(published, as.data.frame(s))
  expect_gt(nrow(both), 900L)
  expect_equal(nrow(both), nrow(published))
  expect_equal(both$value_mn, both$value, tolerance = 1e-9)
  # Sheets are in date order; so is the summary
  tax <- read_sheet_cells(quiet(measures_source())$path, "Tax Measures")
  expect_equal(unique(s$event), unique(stats::na.omit(tax[-(1:3), 2])), ignore_attr = TRUE)
})
