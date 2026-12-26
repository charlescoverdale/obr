# The margin against the stability rule.

test_that("target_year is checked", {
  for (bad in list("2029", 2029, "2029-31", c("2029-30", "2030-31"))) {
    expect_error(obr_headroom(target_year = bad), "fiscal year such as")
  }
})

test_that("a deficit and a surplus both come out as a surplus", {
  one <- function(label, x) workbook(list("6.5" = sheet_of(
    "6.5 Components of net borrowing", c(NA, "\u00a3 billion"),
    c(NA, "2028-29", "2029-30"), c(label, x), c("Net borrowing", 1, 2))))
  at <- function(v) sub("^https://obr.uk/", "", efo_address(v, "aggregates"))
  site <- list(one("Current budget deficit", c(5, -23.6)),
               one("Surplus on current budget", c(-5, 21.7)),
               one("Current account", c(1, 2)))
  local_obr(stats::setNames(site, at(c("March 2026", "November 2025", "March 2025"))))
  h <- quiet(obr_headroom("March 2026", target_year = "2029-30"))
  expect_named(h, c(long_cols, "is_target_year"))
  expect_equal(h$value, c(-5, 23.6))
  expect_equal(h$is_target_year, c(FALSE, TRUE))
  expect_equal(quiet(obr_headroom("November 2025"))$value, c(-5, 21.7))
  expect_error(quiet(obr_headroom("March 2025")), "no current budget balance")
  expect_warning(quiet(obr_headroom("March 2026", "2035-36")), "does not cover 2035-36")
})

test_that("the published headroom comes out in every edition", {
  local_live()
  # Headroom in 2029-30 in the summary of each EFO, GBP billion
  published <- c("October 2024" = 9.9, "March 2025" = 9.9, "November 2025" = 21.7,
                 "March 2026" = 23.6)
  for (e in names(published)) {
    h <- quiet(obr_headroom(e, target_year = "2029-30"))
    expect_equal(round(h$value[h$is_target_year], 1), published[[e]], info = e)
  }
})
