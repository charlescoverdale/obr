# EFO editions, dates and pins.

test_that("obr_efo_vintages() lists every EFO in order", {
  v <- obr_efo_vintages()
  expect_named(v, c("publication", "vintage", "date", "slug",
                    "fiscal_tables", "economy_tables", "monthly_profiles"))
  expect_true(all(v$publication == "EFO"))
  expect_s3_class(v$date, "Date")
  expect_false(is.unsorted(v$date, strictly = TRUE))
  expect_equal(anyDuplicated(v$vintage), 0L)
  expect_equal(format(v$date, "%B %Y"), v$vintage)
  on <- function(e) format(v$date[v$vintage == e])
  expect_equal(on("June 2010"), "2010-06-22")
  # The Spring forecast came out on 3 March, not the 26th
  expect_equal(on("March 2026"), "2026-03-03")
  expect_equal(on("October 2026"), "2026-10-28")
  expect_equal(v$vintage[v$fiscal_tables][1], "March 2024")
  expect_equal(v$vintage[v$economy_tables][1], "March 2020")
  expect_equal(v$vintage[v$monthly_profiles][1], "November 2020")
})

test_that("obr_as_of() gives the EFO that was current", {
  expect_equal(obr_as_of("2024-10-29"), "March 2024")
  expect_equal(obr_as_of("2024-10-30"), "October 2024")
  expect_equal(obr_as_of(as.Date("2025-01-01")), "October 2024")
  expect_equal(obr_as_of("2026-03-10"), "March 2026")
  expect_error(obr_as_of("2010-05-01"), "No EFO had been published")
})

test_that("obr_as_of() refuses what is not a date", {
  for (bad in list("not-a-date", "15/11/2024", NA, c("2024-01-01", "2025-01-01"))) {
    expect_error(obr_as_of(bad), "single date")
  }
})

test_that("obr_as_of() warns when it may be out of date", {
  last <- max(obr_efo_vintages()$date)
  expect_silent(obr_as_of(last + 60))
  expect_warning(obr_as_of(last + 120), "newest EFO this version")
})

test_that("pins are set, read and cleared", {
  op <- options(obr.efo_vintage = NULL)
  on.exit(options(op))
  expect_null(obr_pinned())
  expect_equal(quiet(obr_pin("October 2024")), "October 2024")
  expect_equal(obr_pinned(), "October 2024")
  expect_equal(quiet(obr_unpin()), "October 2024")
  expect_null(obr_pinned())
  quiet(obr_pin("March 2025"))
  quiet(obr_pin(NULL))
  expect_null(obr_pinned())
})

test_that("an argument beats a pin, and a bad pin is refused", {
  op <- options(obr.efo_vintage = NULL)
  on.exit(options(op))
  expect_null(resolve_efo_vintage(NULL))
  options(obr.efo_vintage = "October 2024")
  expect_equal(resolve_efo_vintage(NULL), "October 2024")
  expect_equal(resolve_efo_vintage("March 2025"), "March 2025")
  options(obr.efo_vintage = "last one")
  expect_error(resolve_efo_vintage(NULL), "obr_pin")
})

test_that("labels are checked", {
  op <- options(obr.efo_vintage = NULL)
  on.exit(options(op))
  expect_error(obr_pin("Banana 2024"), "Unknown EFO vintage")
  expect_error(obr_pin("April 2024"), "There was no EFO in April 2024")
  expect_error(obr_pin(c("March 2025", "March 2026")), "single label")
  # An edition newer than the package can be used on the day it comes out
  expect_warning(quiet(obr_pin("March 2031")), "later than the newest EFO")
  expect_equal(obr_pinned(), "March 2031")
})

test_that("addresses follow the OBR's names, old and new", {
  expect_equal(efo_address("March 2026", "aggregates"),
    "https://obr.uk/download/march-2026-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/")
  expect_equal(efo_address("October 2024", "economy"),
    "https://obr.uk/download/october-2024-economic-and-fiscal-outlook-detailed-forecast-tables-economy/")
  expect_equal(efo_address("November 2022", "economy"),
    "https://obr.uk/download/november-2022-economic-and-fiscal-outlook-supplementary-economy-tables/")
})
