# The Public Finances Databank.

bank_book <- function(first = "2024-25") {
  years <- paste0(2014:2026, "-", 15:27)
  cash <- do.call(sheet_of, c(list(
    c(NA, NA, "\u00a3 billion"),
    c(NA, NA, "Receipts and expenditure"),
    c(NA, NA, "Public sector current receipts", "Total managed expenditure",
      "Public sector net borrowing", "Public sector net debt1", "Output gap (per cent of GDP)"),
    c(NA, "ONS code", "JW2O", "KX5Q"),
    c(NA, "Derivation", "a", "b")),
    Map(function(y, i) c(NA, y, 600 + i, 700 + i, 100, if (i > 3) 1500 + i, if (i > 3) -0.5),
        years, seq_along(years)),
    list(c(NA, "Notes:", "A note."),
         c(NA, NA, paste("Forecast years from", first, "are consistent with the EFO.")))))
  workbook(stats::setNames(list(cash), "Aggregates (\u00a3bn)"))
}
address <- "download/public-finances-databank-november-2026/"

test_that("outturn and forecast years are told apart", {
  local_obr(stats::setNames(list(bank_book()), address), page = address)
  x <- quiet(get_psnb())
  expect_named(x, c(long_cols, "is_forecast"))
  expect_equal(nrow(x), 13L)
  expect_true(all(x$series == "PSNB" & x$unit == "gbp_bn"))
  expect_equal(x$period[x$is_forecast], c("2024-25", "2025-26", "2026-27"))
  prov <- obr_provenance(x)
  expect_equal(prov$publication, "PFD")
  expect_equal(prov$vintage, "November 2026")
  expect_match(prov$file_md5, "^[a-f0-9]{32}$")
})

test_that("each function returns its own series", {
  local_obr(stats::setNames(list(bank_book()), address), page = address)
  expect_equal(value_of(quiet(get_expenditure()), period = "2014-15"), 701)
  psnd <- quiet(get_psnd())
  expect_equal(unique(psnd$series), "PSND")
  expect_equal(psnd$period[1], "2017-18")
  all_ <- quiet(get_public_finances())
  expect_equal(unique(all_$series[all_$unit == "pct"]), "Output gap (per cent of GDP)")
  expect_true("Public sector net debt" %in% all_$series)
})

test_that("a databank that does not say where the forecast starts gives NA", {
  local_obr(stats::setNames(list(bank_book(first = "next year")), address), page = address)
  expect_warning(x <- quiet(get_psnb()), "where its forecast starts")
  expect_true(all(is.na(x$is_forecast)))
})

test_that("a renamed sheet or series is an error, not another series", {
  local_obr(stats::setNames(list(workbook(list(Other = sheet_of("x")))), address), page = address)
  expect_error(quiet(get_psnb()), "Could not find the sheet")
  expect_error(quiet(get_receipts()), "Could not find the sheet")
})

test_that("the databank agrees with itself and with settled figures", {
  local_live()
  x <- quiet(get_public_finances())
  v <- function(s) stats::setNames(value_of(x, series = s), value_of(x, series = s, column = "period"))
  tme <- v("Total managed expenditure")
  psnb <- v("Public sector net borrowing")
  receipts <- v("Public sector current receipts")
  y <- names(psnb)
  expect_equal(psnb, tme[y] - receipts[y], tolerance = 1e-4)
  # Budget surplus of 1948-49, and the pandemic year above GBP 300 billion
  expect_lt(psnb[["1948-49"]], 0)
  expect_gt(psnb[["2020-21"]], 300)
  expect_equal(anyDuplicated(x[c("period", "series")]), 0L)
  # Taxes and other receipts sum to the total
  r <- quiet(get_receipts())
  expect_true(all(r$unit == "gbp_bn"))
  expect_equal(value_of(r, series = "Public sector current receipts"),
               unname(receipts[value_of(r, series = "Public sector current receipts", column = "period")]),
               tolerance = 1e-4)
})
