# The EFO's monthly profiles.

mp_address <- "download/october-2026-economic-and-fiscal-outlook-monthly-profiles/"
mp_book <- function(cgncr = TRUE) {
  row <- function(label, total, months = rep(total / 12, 12)) c(NA, label, total, NA, months)
  sheets <- list(
    Notes = sheet_of("Notes"),
    "Monthly Profiles" = sheet_of(
      c(NA, "October 2026 EFO forecast: Receipts and spending"),
      c(NA, NA, "\u00a3 billion in 2026-27", NA, "\u00a3 billion"),
      c(NA, NA, "Oct 26 EFO Forecast", NA, "Monthly profile"),
      c(NA, NA, NA, NA, MONTHS),
      row("HMRC cash receipts", 1200),
      c(NA, "of which:"),
      row("PAYE income tax", 360, 24:35 * 360 / 354),
      row("VAT3", 240),
      row("Public sector net borrowing", 120)),
    "CGNCR Breakdown" = sheet_of(
      c(NA, "October 2026 EFO forecast: CGNCR"),
      c(NA, NA, "\u00a3 billion in 2026-27"),
      c(NA, NA, "Oct 26 EFO Forecast"),
      c(NA, NA, NA, NA, MONTHS),
      row("CGNCR", 60)))
  workbook(if (cgncr) sheets else sheets[1:2])
}

test_that("months run from April to March of the right years", {
  expect_equal(month_periods(c("Apr", "Dec", "Jan", "Mar"), 2026L),
               c("2026-04", "2026-12", "2027-01", "2027-03"))
})

test_that("a profile has twelve months and the full year", {
  local_obr(stats::setNames(list(mp_book()), mp_address))
  x <- quiet(get_monthly_profiles(vintage = "October 2026"))
  expect_named(x, heading_cols)
  paye <- x[x$series == "PAYE income tax", ]
  expect_equal(paye$period, c(month_periods(MONTHS, 2026L), "2026-27"))
  expect_equal(paye$period_type, rep(c("month", "fiscal_year"), c(12L, 1L)))
  expect_equal(unique(paye$heading), "HMRC cash receipts")
  expect_equal(sum(paye$value[1:12]), paye$value[13])
  expect_equal(unique(x$heading[x$series == "Public sector net borrowing"]), "")
  expect_true("VAT" %in% x$series)
  expect_equal(unique(quiet(get_monthly_profiles("cgncr", "October 2026"))$series), "CGNCR")
  expect_error(get_monthly_profiles("nonsense"), "arg")
})

test_that("an edition without the CGNCR sheet says so", {
  local_obr(stats::setNames(list(mp_book(cgncr = FALSE)), mp_address))
  expect_error(quiet(get_monthly_profiles("cgncr", "October 2026")), "no breakdown of the CGNCR")
})

test_that("months sum to the year and parts to their totals", {
  local_live()
  for (e in c("November 2020", "March 2023", "October 2026")) {
    x <- as.data.frame(quiet(get_monthly_profiles(vintage = e)))
    expect_equal(anyDuplicated(x[c("period", "series", "heading")]), 0L, info = e)
    one <- x[x$series == "HMRC cash receipts", ]
    expect_equal(sum(one$value[one$period_type == "month"]),
                 one$value[one$period_type == "fiscal_year"], tolerance = 1e-6, info = e)
    parts <- x[x$heading == "HMRC cash receipts" & x$period_type == "fiscal_year", ]
    expect_equal(sum(parts$value), one$value[one$period_type == "fiscal_year"],
                 tolerance = 1e-6, info = e)
  }
  # The full-year profile is the borrowing forecast in the fiscal tables
  psnb <- value_of(x, period = "2026-27", series = "Public sector net borrowing")
  if (length(psnb)) {
    efo <- quiet(get_efo_fiscal(vintage = "October 2026"))
    expect_equal(psnb, value_of(efo, period = "2026-27", series = "Net borrowing"), tolerance = 1e-3)
  }
})
